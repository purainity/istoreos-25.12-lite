#!/usr/bin/env bash
set -euo pipefail

# 将固件编译产出的全量 kmods/*.apk 统一用仓库 EC 私钥签名、构建 packages.adb、
# 验签门禁并生成 GitHub Pages 静态站点目录。
# 用法: ./scripts/sign-kmods-pages.sh <openwrt目录> <站点输出目录> <EC私钥PEM路径>

OWRT_DIR="$(realpath "${1:-openwrt}")"
SITE_DIR="$(realpath -m "${2:-kmods-site}")"
KEY_FILE="$(realpath "${3:-feed.pem}")"

APK_BIN="$OWRT_DIR/staging_dir/host/bin/apk"
KMODS_ROOT="$OWRT_DIR/bin/targets/x86/64/kmods"

if [[ ! -x "$APK_BIN" ]]; then
  echo "ERROR: host apk binary not found at $APK_BIN" >&2
  exit 1
fi

if [[ ! -d "$KMODS_ROOT" ]]; then
  echo "ERROR: kmods output directory not found at $KMODS_ROOT" >&2
  exit 1
fi

openssl ec -in "$KEY_FILE" -check -noout >/dev/null 2>&1 || {
  echo "ERROR: signing key must be an EC (prime256v1 SEC1) private key PEM!" >&2
  exit 1
}

VERMAGIC_DIR="$(find "$KMODS_ROOT" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
if [[ -z "$VERMAGIC_DIR" ]]; then
  echo "ERROR: No vermagic directory found under $KMODS_ROOT" >&2
  exit 1
fi
VERMAGIC="$(basename "$VERMAGIC_DIR")"
echo "==> 检测到当前构建内核 vermagic: $VERMAGIC"

rm -rf "$SITE_DIR"
mkdir -p "$SITE_DIR/keys" "$SITE_DIR/kmods/$VERMAGIC"

PUB_KEY="$SITE_DIR/keys/feed.pub.pem"
openssl ec -in "$KEY_FILE" -pubout -out "$PUB_KEY" 2>/dev/null
PUB_SHA256="$(sha256sum "$PUB_KEY" | awk '{print $1}')"

shopt -s nullglob
KMOD_FILES=("$VERMAGIC_DIR"/*.apk)
if [[ "${#KMOD_FILES[@]}" -eq 0 ]]; then
  echo "ERROR: No .apk files found in $VERMAGIC_DIR" >&2
  exit 1
fi

echo "==> 1. 收集并规范化 ${#KMOD_FILES[@]} 个 kmod .apk 文件"
DST_DIR="$SITE_DIR/kmods/$VERMAGIC"
for f in "${KMOD_FILES[@]}"; do
  meta="$("$APK_BIN" adbdump "$f" 2>/dev/null | head -n 40)"
  pkg_name="$(printf '%s\n' "$meta" | sed -nE 's/^[[:space:]]*name:[[:space:]]*//p' | head -n 1)"
  pkg_ver="$(printf '%s\n' "$meta" | sed -nE 's/^[[:space:]]*version:[[:space:]]*//p' | head -n 1)"
  if [[ -z "$pkg_name" || -z "$pkg_ver" ]]; then
    echo "ERROR: Failed to parse metadata from $f" >&2
    exit 1
  fi
  cp -f "$f" "$DST_DIR/${pkg_name}-${pkg_ver}.apk"
done

echo "==> 2. 逐个使用 EC 私钥签名 kmod APK"
for f in "$DST_DIR"/*.apk; do
  "$APK_BIN" adbsign --allow-untrusted --reset-signatures --sign-key "$KEY_FILE" "$f"
done

echo "==> 3. 生成签名索引 packages.adb 与校验和"
(
  cd "$DST_DIR"
  "$APK_BIN" mkndx \
    --allow-untrusted \
    --sign-key "$KEY_FILE" \
    --output packages.adb \
    ./*.apk
  sha256sum *.apk packages.adb > sha256sums.txt
)

echo "==> 4. 端到端公钥验签门禁"
TRUST_TMP="$(mktemp -d)"
trap 'rm -rf "$TRUST_TMP"' EXIT
cp "$PUB_KEY" "$TRUST_TMP/custom-25.12-feed.pem"
"$APK_BIN" --keys-dir "$TRUST_TMP" --no-network verify "$DST_DIR"/*.apk
KMOD_COUNT="$("$APK_BIN" --keys-dir "$TRUST_TMP" --no-network --repositories-file /dev/null --repository "$DST_DIR/packages.adb" search | grep -c . || true)"
echo "==> 验签通过！共签名索引 $KMOD_COUNT 个 kmod 内核模块"

# 记录当前 vermagic 供后续查询
printf '%s\n' "$VERMAGIC" > "$SITE_DIR/kmods/latest.txt"

BUILD_DATE="$(date -u '+%Y-%m-%d %H:%M UTC')"
REPO_SLUG="${GITHUB_REPOSITORY:-<owner>/<repo>}"
OWNER="${REPO_SLUG%%/*}"
REPO_NAME="${REPO_SLUG#*/}"
PAGES_BASE="https://${OWNER}.github.io/${REPO_NAME}"

cat > "$SITE_DIR/index.html" <<EOF
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>iStoreOS 25.12 Lite - Signed kmods Repository</title>
<style>
  body { font-family: system-ui, -apple-system, sans-serif; max-width: 880px; margin: 2rem auto; padding: 0 1rem; line-height: 1.6; color: #1f2328; }
  pre { background: #f6f8fa; padding: 1rem; border-radius: 8px; overflow-x: auto; }
  code { background: #f6f8fa; padding: 0.15rem 0.35rem; border-radius: 4px; }
</style>
</head>
<body>
<h1>iStoreOS 25.12 Lite 配套签名 kmods 内核模块源 (x86_64)</h1>
<p>最后构建：<code>${BUILD_DATE}</code> · 当前 vermagic：<code>${VERMAGIC}</code> · 内核模块数：<strong>${KMOD_COUNT}</strong></p>
<p>公钥 SHA-256：<code>${PUB_SHA256}</code>（已预置进固件 <code>/etc/apk/keys/custom-25.12-feed.pem</code>）</p>
<h2>索引地址</h2>
<pre>${PAGES_BASE}/kmods/${VERMAGIC}/packages.adb</pre>
<p>本源已在固件编译时自动预配置至 <code>/etc/apk/repositories.d/distfeeds.list</code>，开箱即可在 LuCI「系统 → 软件包」或 <code>apk add kmod-*</code> 在线安装全量内核模块。</p>
</body>
</html>
EOF
touch "$SITE_DIR/.nojekyll"
echo "==> kmods Pages 站点生成完成: $SITE_DIR"
