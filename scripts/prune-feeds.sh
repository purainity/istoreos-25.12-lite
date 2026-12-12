#!/usr/bin/env bash
set -euo pipefail

# 用法: ./scripts/prune-feeds.sh <feeds.conf路径>
FEEDS_FILE="${1:-feeds.conf}"

if [[ ! -f "$FEEDS_FILE" ]]; then
  echo "ERROR: $FEEDS_FILE not found" >&2
  exit 1
fi

echo "==> 清理 feeds.conf 中不需要的源 (oaf)"
# 移除 OpenAppFilter (oaf) 源，既符合精简需求，也能避免内核小版本更新导致 oaf 编译失败
# 不额外添加任何第三方源，保持纯官方源基底
sed -i '/^src-git[[:space:]]\+oaf[[:space:]]\+/d' "$FEEDS_FILE"

echo "==> 最终 feeds.conf:"
cat "$FEEDS_FILE"
