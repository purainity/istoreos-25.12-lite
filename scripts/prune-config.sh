#!/usr/bin/env bash
set -euo pipefail

# 用法: ./scripts/prune-config.sh <输入config.seed> <输出.config>
INPUT_CFG="${1:-config.seed}"
OUTPUT_CFG="${2:-.config}"

if [[ ! -f "$INPUT_CFG" ]]; then
  echo "ERROR: $INPUT_CFG not found" >&2
  exit 1
fi

cp "$INPUT_CFG" "$OUTPUT_CFG"

# 禁用一个软件包（移除已有的 =y/=m 并显式写入 is not set）
disable_pkg() {
  local pkg="$1"
  sed -i "/^CONFIG_PACKAGE_${pkg}=/d; /^# CONFIG_PACKAGE_${pkg} is not set$/d" "$OUTPUT_CFG"
  echo "# CONFIG_PACKAGE_${pkg} is not set" >> "$OUTPUT_CFG"
}

# 禁用一个非 PACKAGE 的通用内核/功能开关
disable_opt() {
  local opt="$1"
  sed -i "/^${opt}=/d; /^# ${opt} is not set$/d" "$OUTPUT_CFG"
  echo "# ${opt} is not set" >> "$OUTPUT_CFG"
}

# 启用一个软件包
enable_pkg() {
  local pkg="$1"
  sed -i "/^CONFIG_PACKAGE_${pkg}=/d; /^# CONFIG_PACKAGE_${pkg} is not set$/d" "$OUTPUT_CFG"
  echo "CONFIG_PACKAGE_${pkg}=y" >> "$OUTPUT_CFG"
}

# 启用一个通用开关
enable_opt() {
  local opt="$1"
  sed -i "/^${opt}=/d; /^# ${opt} is not set$/d" "$OUTPUT_CFG"
  echo "${opt}=y" >> "$OUTPUT_CFG"
}

echo "==> 1. 开启全量 kmod (=m 不打入固件，用于发布配套签名 kmods 源)，关闭无关构建选项"
enable_opt CONFIG_ALL_KMODS
disable_opt CONFIG_IB
disable_opt CONFIG_IB_STANDALONE
disable_opt CONFIG_SDK
disable_opt CONFIG_CCACHE

# 官方开 ALL_KMODS=y 时会以 =m 编译 kmod-drm-xe，顺带触发内核 select CONFIG_HMM_MIRROR=y，
# 供 i915-sriov-dkms (DRM_GPUSVM) 编译使用；关闭 ALL_KMODS 后需显式保留 kmod-drm-xe=m（不打入固件，不与 kmod-drm-xe-sriov=y 冲突）
sed -i '/^CONFIG_PACKAGE_kmod-drm-xe=/d; /^# CONFIG_PACKAGE_kmod-drm-xe is not set$/d' "$OUTPUT_CFG"
echo "CONFIG_PACKAGE_kmod-drm-xe=m" >> "$OUTPUT_CFG"

# 确保同时生成 EFI 与 BIOS 镜像，且分区尺寸与官方 x86_64_efi 严格一致（128M boot + 256M rootfs）
enable_opt CONFIG_GRUB_IMAGES
enable_opt CONFIG_GRUB_EFI_IMAGES
sed -i '/^CONFIG_TARGET_KERNEL_PARTSIZE=/d; /^CONFIG_TARGET_ROOTFS_PARTSIZE=/d' "$OUTPUT_CFG"
echo "CONFIG_TARGET_KERNEL_PARTSIZE=128" >> "$OUTPUT_CFG"
echo "CONFIG_TARGET_ROOTFS_PARTSIZE=256" >> "$OUTPUT_CFG"

# 清理因禁用 modemmanager/libqmi/rpcbind/perl 留下的子选项
for opt in \
  CONFIG_LIBQMI_COLLECTION_BASIC \
  CONFIG_LIBQMI_WITH_MBIM_QMUX \
  CONFIG_LIBQMI_WITH_QRTR_GLIB \
  CONFIG_MODEMMANAGER_WITH_MBIM \
  CONFIG_MODEMMANAGER_WITH_NETIFD \
  CONFIG_MODEMMANAGER_WITH_QMI \
  CONFIG_MODEMMANAGER_WITH_QRTR \
  CONFIG_RPCBIND_LIBWRAP \
  CONFIG_RPCBIND_RMTCALLS \
  CONFIG_PERL_NOCOMMENT \
  CONFIG_PERL_THREADS
do
  disable_opt "$opt"
done

echo "==> 2. 剔除不需要的闭源/过时/旧 Lua/冗余软件包"
REMOVE_PKGS=(
  # --- 1. linkease (闭源) ---
  linkease
  linkease-common-bin
  luci-app-linkease
  luci-i18n-linkease-zh-cn
  luci-lib-linkeasefile

  # --- 2. ddnsto (闭源) ---
  ddnsto
  luci-app-ddnsto
  luci-i18n-ddnsto-zh-cn

  # --- 3. unishare & webdav2 & davfs ---
  unishare
  luci-app-unishare
  luci-i18n-unishare-zh-cn
  webdav2
  davfs2
  libneon

  # --- 4. cifs 客户端挂载（保留 samba4 服务端与 ksmbd） ---
  cifsmount
  luci-app-cifs-mount
  luci-i18n-cifs-mount-zh-cn
  kmod-fs-cifs

  # --- 5. appfilter / oaf ---
  appfilter
  kmod-oaf
  luci-app-oaf
  luci-i18n-oaf-zh-cn

  # --- 6. ddns ---
  ddns-scripts
  ddns-scripts-services
  ddns-scripts-cloudflare
  ddns-scripts-dnspod
  ddns-scripts_aliyun
  luci-app-ddns
  luci-i18n-ddns-zh-cn

  # --- 7. nfs ---
  luci-app-nfs
  luci-i18n-nfs-zh-cn
  nfs-kernel-server
  nfs-kernel-server-utils
  nfs-utils
  rpcbind
  libtirpc
  libwrap
  kmod-fs-nfs
  kmod-fs-nfs-common
  kmod-fs-nfs-common-rpcsec
  kmod-fs-nfs-v3
  kmod-fs-nfs-v4
  kmod-fs-nfsd
  kmod-fs-exportfs

  # --- 8. modem / 4G / 5G / ADB 拨号相关 ---
  adb
  adb-enablemodem
  modemmanager
  luci-proto-modemmanager
  luci-proto-3g
  luci-proto-qmi
  luci-proto-mbim
  luci-proto-ncm
  uqmi
  qmi-utils
  umbim
  wwan
  comgt
  comgt-directip
  comgt-ncm
  chat
  usb-modeswitch
  libqmi
  libmbim
  libqrtr-glib
  kmod-wwan
  kmod-mtk-t7xx
  kmod-mhi-bus
  kmod-mhi-net
  kmod-mhi-pci-generic
  kmod-mhi-wwan-ctrl
  kmod-mhi-wwan-mbim
  kmod-qcom-qmi-helpers
  kmod-qrtr
  kmod-qrtr-mhi
  kmod-qrtr-tun
  kmod-usb-wdm
  kmod-usb-acm
  kmod-usb-net-qmi-wwan
  kmod-usb-net-cdc-mbim
  kmod-usb-net-cdc-ncm
  kmod-usb-net-huawei-cdc-ncm
  kmod-usb-net-hso
  kmod-usb-net-kalmia
  kmod-usb-net-sierrawireless
  kmod-usb-serial-option
  kmod-usb-serial-wwan
  kmod-usb-serial-qualcomm
  kmod-usb-serial-sierrawireless
  kmod-usb-serial-ipw

  # --- 9. 过时/被替代/开发调试与冗余运行时 ---
  luci-app-ota
  luci-i18n-ota-zh-cn
  luci-app-filetransfer
  luci-i18n-filetransfer-zh-cn
  luci-lib-fs
  sstp-client
  luci-proto-sstp
  strace
  lm-sensors-detect
  perl
  perlbase-base
  perlbase-bytes
  perlbase-class
  perlbase-config
  perlbase-cwd
  perlbase-errno
  perlbase-essential
  perlbase-fcntl
  perlbase-file
  perlbase-filehandle
  perlbase-i18n
  perlbase-integer
  perlbase-io
  perlbase-list
  perlbase-locale
  perlbase-params
  perlbase-posix
  perlbase-re
  perlbase-scalar
  perlbase-selectsaver
  perlbase-socket
  perlbase-symbol
  perlbase-tie
  perlbase-unicore
  perlbase-utf8
  perlbase-xsloader
)

for p in "${REMOVE_PKGS[@]}"; do
  disable_pkg "$p"
done

echo "==> 3. 显式确保核心保留项与新增现代纯 JS 基底套件开启"
KEEP_AND_ADD_PKGS=(
  # iStoreOS 核心与共享/存储/容器
  quickstart
  luci-app-quickstart
  luci-i18n-quickstart-zh-cn
  luci-app-store
  samba4-server
  samba4-libs
  luci-app-samba4
  luci-i18n-samba4-zh-cn
  wsdd2
  mergerfs
  luci-app-mergerfs
  luci-i18n-mergerfs-zh-cn
  luci-app-upnp
  luci-i18n-upnp-zh-cn
  miniupnpd-nftables
  relayd
  luci-proto-relay
  dockerd
  docker-compose
  luci-app-dockerman
  luci-i18n-dockerman-zh-cn
  luci-app-diskman
  luci-app-hd-idle
  luci-app-ttyd

  # 新增官方纯 JS 基底补充套件（零旧 Lua、零第三方源）
  luci-app-filemanager
  luci-i18n-filemanager-zh-cn
  luci-app-uhttpd
  luci-i18n-uhttpd-zh-cn
)

for p in "${KEEP_AND_ADD_PKGS[@]}"; do
  enable_pkg "$p"
done

echo "==> 精简基底 v2 配置已生成: $OUTPUT_CFG"
