#!/usr/bin/env bash
set -euo pipefail

# 将固件编译产出的全量 kmods/*.apk 统一用仓库 EC 私钥签名、构建 packages.adb、
# 按容量预算合并保留历史多个内核 vermagic（避免旧版固件 apk 404）、验签门禁并生成 GitHub Pages 静态站点目录。
# 用法: ./scripts/sign-kmods-pages.sh <openwrt目录> <站点输出目录> <EC私钥PEM路径> [archive输出目录]

OWRT_DIR="$(realpath "${1:-openwrt}")"
SITE_DIR="$(realpath -m "${2:-kmods-site}")"
KEY_FILE="$(realpath "${3:-feed.pem}")"
ARCHIVE_OUT_DIR="${4:-}"
MAX_PAGES_MB="${MAX_PAGES_MB:-700}"

APK_BIN="$OWRT_DIR/staging_dir/host/bin/apk"
TARGET_BIN="$OWRT_DIR/bin/targets/x86/64"
KMODS_ROOT="$TARGET_BIN/kmods"
PKGS_ROOT="$TARGET_BIN/packages"

if [[ ! -x "$APK_BIN" ]]; then
  echo "ERROR: host apk binary not found at $APK_BIN" >&2
  exit 1
fi

openssl ec -in "$KEY_FILE" -check -noout >/dev/null 2>&1 || {
  echo "ERROR: signing key must be an EC (prime256v1 SEC1) private key PEM!" >&2
  exit 1
}

# 1) 优先从 bin/targets/x86/64/kmods/<vermagic> 获取；否则从固件 rootfs 的 distfeeds.list 精确解析 vermagic
VERMAGIC=""
SRC_DIR=""
if [[ -d "$KMODS_ROOT" ]]; then
  VERMAGIC_DIR="$(find "$KMODS_ROOT" -mindepth 1 -maxdepth 1 -type d | head -n 1 || true)"
  if [[ -n "$VERMAGIC_DIR" ]]; then
    VERMAGIC="$(basename "$VERMAGIC_DIR")"
    SRC_DIR="$VERMAGIC_DIR"
  fi
fi

if [[ -z "$VERMAGIC" ]]; then
  DIST_ROOTFS="$(find "$OWRT_DIR/build_dir" -path '*/root-x86/etc/apk/repositories.d/distfeeds.list' 2>/dev/null | head -n 1 || true)"
  if [[ -n "$DIST_ROOTFS" && -f "$DIST_ROOTFS" ]]; then
    VERMAGIC="$(sed -nE 's|.*/targets/x86/64/kmods/([^/]+)/packages\.adb.*|\1|p' "$DIST_ROOTFS" | head -n 1 || true)"
  fi
fi

if [[ -z "$VERMAGIC" && -d "$PKGS_ROOT" ]]; then
  KERN_APK="$(find "$PKGS_ROOT" -maxdepth 1 -name 'kernel-*.apk' | head -n 1 || true)"
  if [[ -n "$KERN_APK" ]]; then
    kver="$("$APK_BIN" adbdump "$KERN_APK" 2>/dev/null | sed -nE 's/^[[:space:]]*version:[[:space:]]*//p' | head -n 1)"
    if [[ "$kver" =~ ^([0-9]+\.[0-9]+\.[0-9]+)~([0-9a-f]+)-r([0-9]+)$ ]]; then
      VERMAGIC="${BASH_REMATCH[1]}-${BASH_REMATCH[3]}-${BASH_REMATCH[2]}"
    fi
  fi
fi

if [[ -z "$VERMAGIC" ]]; then
  echo "ERROR: Failed to detect kernel vermagic from kmods dir, rootfs distfeeds.list, or kernel APK!" >&2
  exit 1
fi

echo "==> 检测到当前构建内核 vermagic: $VERMAGIC"

rm -rf "$SITE_DIR"
mkdir -p "$SITE_DIR/keys" "$SITE_DIR/kmods/$VERMAGIC"

PUB_KEY="$SITE_DIR/keys/feed.pub.pem"
openssl ec -in "$KEY_FILE" -pubout -out "$PUB_KEY" 2>/dev/null
PUB_SHA256="$(sha256sum "$PUB_KEY" | awk '{print $1}')"

shopt -s nullglob
KMOD_FILES=()
if [[ -n "$SRC_DIR" && -d "$SRC_DIR" ]]; then
  KMOD_FILES=("$SRC_DIR"/*.apk)
fi
if [[ "${#KMOD_FILES[@]}" -eq 0 && -d "$PKGS_ROOT" ]]; then
  echo "==> kmods 目录未单独拆出，直接从 $PKGS_ROOT 收集 kmod-*.apk 与 kernel-*.apk"
  KMOD_FILES=("$PKGS_ROOT"/kmod-*.apk "$PKGS_ROOT"/kernel-*.apk)
fi

if [[ "${#KMOD_FILES[@]}" -eq 0 ]]; then
  echo "ERROR: No kmod .apk files found in $KMODS_ROOT or $PKGS_ROOT" >&2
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

# 生成单文件 kmods-<vermagic>.tar 附在 GitHub Release，供后续构建按容量预算自动合并保留历史 vermagic
if [[ -n "$ARCHIVE_OUT_DIR" ]]; then
  mkdir -p "$ARCHIVE_OUT_DIR"
  tar -C "$SITE_DIR/kmods" -cf "$ARCHIVE_OUT_DIR/kmods-${VERMAGIC}.tar" "$VERMAGIC"
  echo "==> 已生成归档包: $ARCHIVE_OUT_DIR/kmods-${VERMAGIC}.tar"
fi

REPO_SLUG="${GITHUB_REPOSITORY:-}"
OWNER="${REPO_SLUG%%/*}"
REPO_NAME="${REPO_SLUG#*/}"
PAGES_BASE="https://${OWNER:-<owner>}.github.io/${REPO_NAME:-<repo>}"

# 5) 从历史 GitHub Releases 按新到旧合并去重保留历史 vermagic，直至接近 MAX_PAGES_MB 容量上限（覆盖整个 25.12 周期）
KEPT_VERMAGICS=("$VERMAGIC")

has_vermagic() {
  local target="$1"
  local v
  for v in "${KEPT_VERMAGICS[@]}"; do
    [[ "$v" == "$target" ]] && return 0
  done
  return 1
}

if [[ -n "$REPO_SLUG" && "$MAX_PAGES_MB" -gt 0 ]]; then
  echo "==> 5. 从历史 GitHub Releases 按容量预算 (${MAX_PAGES_MB} MiB) 合并保留历史内核 vermagic"
  AUTH_HEADER=()
  [[ -n "${GITHUB_TOKEN:-}" ]] && AUTH_HEADER=(-H "Authorization: Bearer ${GITHUB_TOKEN}")

  HIST_TARS="$(curl -fsSL --retry 2 --max-time 20 "${AUTH_HEADER[@]}" \
    -H "Accept: application/vnd.github+json" \
    "https://api.github.com/repos/${REPO_SLUG}/releases?per_page=50" 2>/dev/null \
    | python3 -c '
import sys, json
for rel in json.load(sys.stdin):
    for a in rel.get("assets", []):
        n = a.get("name", "")
        if n.startswith("kmods-") and n.endswith(".tar"):
            vm = n[len("kmods-"):-len(".tar")]
            print(vm, a["browser_download_url"], a.get("size", 0))
' 2>/dev/null || true)"

  while read -r old_vm tar_url tar_bytes; do
    [[ -z "$old_vm" || -z "$tar_url" ]] && continue
    has_vermagic "$old_vm" && continue
    cur_mb="$(du -sm "$SITE_DIR/kmods" | awk '{print $1}')"
    add_mb=$(( (${tar_bytes:-0} + 1048575) / 1048576 ))
    if (( cur_mb + add_mb > MAX_PAGES_MB )); then
      echo "  [STOP] 当前已占 ${cur_mb} MiB，继续加入 $old_vm (+${add_mb} MiB) 将超出 ${MAX_PAGES_MB} MiB 预算，停止回溯"
      break
    fi
    echo "  ---> 恢复历史 vermagic: $old_vm (~${add_mb} MiB, 当前累计 ${cur_mb} MiB)"
    if curl -fsSL --retry 3 --max-time 120 "$tar_url" | tar -C "$SITE_DIR/kmods" -xf - 2>/dev/null; then
      if [[ -f "$SITE_DIR/kmods/$old_vm/packages.adb" ]]; then
        KEPT_VERMAGICS+=("$old_vm")
      else
        rm -rf "$SITE_DIR/kmods/$old_vm"
      fi
    else
      echo "  [WARN] 恢复 $old_vm 失败，跳过" >&2
      rm -rf "$SITE_DIR/kmods/$old_vm"
    fi
  done <<< "$HIST_TARS"
fi

printf '%s\n' "$VERMAGIC" > "$SITE_DIR/kmods/latest.txt"
printf '%s\n' "${KEPT_VERMAGICS[@]}" > "$SITE_DIR/kmods/versions.txt"

TOTAL_MB="$(du -sm "$SITE_DIR/kmods" | awk '{print $1}')"
BUILD_DATE="$(date -u '+%Y-%m-%d %H:%M UTC')"
LIST_HTML=""
for vm in "${KEPT_VERMAGICS[@]}"; do
  cnt="$(find "$SITE_DIR/kmods/$vm" -maxdepth 1 -name '*.apk' | wc -l | tr -d ' ')"
  badge=""
  [[ "$vm" == "$VERMAGIC" ]] && badge=" <strong>(最新)</strong>"
  LIST_HTML="${LIST_HTML}<li><code>${vm}</code>${badge} — ${cnt} 个包 — <a href=\"kmods/${vm}/packages.adb\">packages.adb</a></li>\n"
done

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
<p>最后构建：<code>${BUILD_DATE}</code> · 当前最新 vermagic：<code>${VERMAGIC}</code> · 内核模块数：<strong>${KMOD_COUNT}</strong> · 在线保留内核版本数：<strong>${#KEPT_VERMAGICS[@]}</strong>（合计 ${TOTAL_MB} / ${MAX_PAGES_MB} MiB）</p>
<p>公钥 SHA-256：<code>${PUB_SHA256}</code>（已预置进固件 <code>/etc/apk/keys/custom-25.12-feed.pem</code>）</p>
<h2>当前最新索引地址</h2>
<pre>${PAGES_BASE}/kmods/${VERMAGIC}/packages.adb</pre>
<h2>在线保留的全部内核版本（按 ${MAX_PAGES_MB} MiB 容量预算自动去重保留历史版本）</h2>
<ul>
$(printf '%b' "$LIST_HTML")
</ul>
<p>本源已在固件编译时自动预配置至 <code>/etc/apk/repositories.d/distfeeds.list</code>，开箱即可在 LuCI「系统 → 软件包」或 <code>apk add kmod-*</code> 在线安装全量内核模块。</p>
</body>
</html>
EOF
touch "$SITE_DIR/.nojekyll"
echo "==> kmods Pages 站点生成完成: $SITE_DIR（共保留 ${#KEPT_VERMAGICS[@]} 个内核版本，总计 ${TOTAL_MB} MiB）"
