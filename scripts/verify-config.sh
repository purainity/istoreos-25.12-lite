#!/usr/bin/env bash
set -euo pipefail

# 在 make defconfig 之后调用，校验精简项确实未复活、保留与新增项确实生效
CFG="${1:-.config}"

if [[ ! -f "$CFG" ]]; then
  echo "ERROR: $CFG not found" >&2
  exit 1
fi

FAIL=0

MUST_BE_ABSENT=(
  linkease
  luci-app-linkease
  ddnsto
  luci-app-ddnsto
  unishare
  luci-app-unishare
  webdav2
  davfs2
  cifsmount
  luci-app-cifs-mount
  appfilter
  luci-app-oaf
  kmod-oaf
  ddns-scripts
  luci-app-ddns
  nfs-kernel-server
  luci-app-nfs
  rpcbind
  modemmanager
  luci-proto-modemmanager
  adb-enablemodem
  uqmi
  umbim
  luci-app-ota
  luci-app-filetransfer
  luci-lib-fs
  sstp-client
  luci-proto-sstp
  strace
  perl
  lm-sensors-detect
  luci-app-sqm
  luci-app-nlbwmon
  luci-app-watchcat
)

MUST_BE_PRESENT=(
  istoreos-files
  quickstart
  luci-app-quickstart
  luci-app-store
  samba4-server
  luci-app-samba4
  wsdd2
  mergerfs
  luci-app-mergerfs
  luci-app-upnp
  miniupnpd-nftables
  relayd
  luci-proto-relay
  dockerd
  docker-compose
  luci-app-dockerman
  luci-app-diskman
  luci-app-hd-idle
  luci-app-ttyd
  dnsmasq-full
  kmod-nft-tproxy
  kmod-nft-socket
  # 新增官方纯 JS 基底补充套件（零第三方源）
  luci-app-filemanager
  luci-app-uhttpd
)

echo "==> 检查已剔除的软件包是否被依赖拉回固件镜像 (=y)..."
for p in "${MUST_BE_ABSENT[@]}"; do
  if [[ "$p" == kmod-* ]]; then
    # 开启 CONFIG_ALL_KMODS=y 时 kmod-* 会以 =m 编译到外部 kmods 源，只需确保未以 =y 打进固件
    if grep -Eq "^CONFIG_PACKAGE_${p}=y$" "$CFG"; then
      echo "  [FAIL] 不应打进固件的 kmod 被设为 =y: $p"
      FAIL=1
    fi
  else
    if grep -Eq "^CONFIG_PACKAGE_${p}=(y|m)$" "$CFG"; then
      echo "  [FAIL] 不应存在的包被重新启用了: $p"
      FAIL=1
    fi
  fi
done

echo "==> 检查核心保留与新增项是否存在..."
for p in "${MUST_BE_PRESENT[@]}"; do
  if ! grep -Eq "^CONFIG_PACKAGE_${p}=y$" "$CFG"; then
    echo "  [FAIL] 必须保留/新增的包丢失了: $p"
    FAIL=1
  fi
done

echo "==> 检查关键架构与分区参数..."
for opt in \
  "CONFIG_ALL_KMODS=y" \
  "CONFIG_TARGET_x86_64=y" \
  "CONFIG_GRUB_EFI_IMAGES=y" \
  "CONFIG_TARGET_KERNEL_PARTSIZE=128" \
  "CONFIG_TARGET_ROOTFS_PARTSIZE=256" \
  "CONFIG_PACKAGE_kmod-drm-xe=m" \
  "CONFIG_PACKAGE_kmod-drm-xe-sriov=y"
do
  if ! grep -Fqx "$opt" "$CFG"; then
    echo "  [FAIL] 关键构建选项不匹配: $opt"
    FAIL=1
  fi
done

if [[ "$FAIL" -ne 0 ]]; then
  echo "==> 配置断言校验失败，终止编译以避免浪费时间！" >&2
  exit 1
fi

echo "==> 所有配置断言校验通过！"
