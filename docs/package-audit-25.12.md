# 原版 iStoreOS 25.12 (`x86_64_efi`) 对比 OpenWrt 25.12.6 上游完整增量包审计与基底推荐

**数据基准**：官方最新 `https://fw.koolcenter.com/iStoreOS/x86_64_efi/config.seed`（881 个显式 `=y` 包 + 2 个隐式默认包 `istoreos-files` / `luci-theme-argon`）对比 OpenWrt `25.12.6` 上游官方软件源（7 个 feed 共 10,020 个包）。

**阅读说明**：
- 同属一个功能套件的 **本体 + `luci-app-*` + `luci-i18n-*-zh-cn` + 专属子包** 已合并为单行，并在“包含软件包”列完整列出。
- 第四张表列出全部 **490 个**上游 `kmod-*` 名称，零省略。
- **核心选型原则**：基底只打入底座、硬件驱动、系统运维与现代纯 JS 工具；**不打包闭源商业组件、不打包旧 Lua 或已有现代替代的插件**；高频迭代的业务服务（代理/去广告/网盘/穿透等）全部解耦，开机后走签名 `apk` 源或 Docker 安装。

---

## 一、iStoreOS 独有 / 自研 / 第三方套件（OpenWrt 25.12 官方源不存在）

| 套件名称 | 包含软件包（本体 / LuCI / 翻译 / 专属依赖） | 功能说明 | 入口位置 | 来源仓库 | 开源状态 | 推荐策略 | 推荐理由 |
|---|---|---|---|---|---|---|---|
| **iStoreOS 底座补丁** | `istoreos-files` | 独立 `/overlay`、Sandbox 沙箱、`isos_upgrade`、首启配网、`rescan_nic`、Docker/fw4 NAT 优化 | CLI: `sandbox`, `rescan_nic`, `firstboot` | `istoreos/istoreos` | ✅ 开源 (CC0) | **✅ 必留** | 使用 iStoreOS 底座的核心价值 |
| **QuickStart 首页与向导** | `quickstart`, `luci-app-quickstart`, `luci-i18n-quickstart-zh-cn` | 首页状态仪表盘、网络向导、沙箱/存储/Docker 快捷入口 | LuCI: 顶栏 `首页`；CLI: `quickstart` | `istoreos/quickstart` + `linkease/nas-packages(-luci)` | ✅ 开源 (MIT，编译拉预编译包) | **✅ 推荐打包** | 直观好用的首页与终端配网向导 |
| **iStore 商店与系统备份** | `luci-app-store`, `taskd`, `luci-lib-taskd`, `luci-lib-xterm` | iStore 应用商店、**系统完整备份/还原（含配置+软件+沙箱）**、任务终端弹窗 | LuCI: `iStore`；CLI: `is-opkg` | `linkease/istore` | ✅ 开源 (Apache-2.0 / MIT) | **✅ 推荐打包** | 系统级备份还原与任务弹窗不可替代 |
| **系统杂项设置 (Tuning)** | `luci-app-cpufreq`, `luci-i18n-cpufreq-zh-cn` | CPU 调频、Samba 优化、开机等待挂载、驱动切换、**Sandbox 沙箱管理页**、GRUB 参数 | LuCI: `系统 → 杂项设置` | `jjm2473/openwrt-apps` | ✅ 开源 | **✅ 推荐打包** | 集成沙箱/驱动/GRUB 全部核心网页入口 |
| **GRUB / IOMMU 配置** | `grub-conf`, `iommu-conf` | 网页管理 GRUB 内核启动参数与一键开关 `intel_iommu` 直通 | `系统 → 杂项设置 → 内核启动参数` | `istoreos/istoreos` (`package/diy/grub-conf`) | ✅ 开源 | **✅ 推荐打包** | x86 物理机改启动参数与虚拟化直通很方便 |
| **内核驱动切换器** | `dkml` | 按需启用/切换 `/etc/modules-pending.d` 中的外挂驱动（i915-sriov/r8125 等） | `系统 → 杂项设置 → 驱动` | `istoreos/istoreos` (`package/diy/dkml`) | ✅ 开源 | **✅ 推荐打包** | 配合外挂核显/网卡驱动切换使用 |
| **主板风扇温控** | `luci-app-fan`, `luci-i18n-fan-zh-cn` | 按温度调节主板 PWM 风扇（无硬件传感器时自动隐藏菜单） | LuCI: `系统 → 风扇控制` | `jjm2473/openwrt-apps` | ✅ 开源 | **✅ 推荐打包** | 极轻，兼容带温控风扇的 x86 主机 |
| **DiskMan 磁盘管理** | `luci-app-diskman`, `luci-i18n-diskman-zh-cn` | 磁盘分区、格式化、挂载、SMART 健康、软 RAID 管理面板 | LuCI: `系统 → 磁盘管理` | `jjm2473/luci-app-diskman` | ✅ 开源 (AGPL-3.0) | **✅ 推荐打包** | OpenWrt 生态最好用的磁盘管理界面 |
| **Argon 主题与配置** | `luci-theme-argon`, `luci-app-argon-config`, `luci-i18n-argon-config-zh-cn`, `luci-i18n-argon-zh-cn` | 现代响应式 Argon 主题及配色/壁纸/登录页设置 | LuCI: `系统 → Argon 主题设置` | `jjm2473/openwrt-third` | ✅ 开源 (Apache-2.0) | **✅ 必留** | `istoreos-files` 硬依赖 `luci-theme-argon` |
| **MergerFS 多盘合并** | `mergerfs`, `luci-app-mergerfs`, `luci-i18n-mergerfs-zh-cn` | 将多个磁盘目录合并为单一逻辑挂载点 | LuCI: `服务 → 合并挂载`；CLI: `mergerfs` | `jjm2473/openwrt-apps` | ✅ 开源 (ISC) | **✅ 推荐打包** | 体积极小、不启用零开销，多盘轻存储实用 |
| **NTFS3 自动挂载套件** | `ntfs3-mount`, `ntfsprogs` | 配合内核 `ntfs3` 驱动实现插 U 盘/NTFS 移动硬盘自动读写挂载与修复 | 自动挂载脚本 / CLI: `ntfsfix` | `istoreos/istoreos` (`package/diy/`) | ✅ 开源 (GPLv2) | **✅ 推荐打包** | 通用 x86 插移动硬盘刚需 |
| **MAC 厂商识别库** | `luci-lib-mac-vendor` | 在线终端列表根据 MAC 前缀显示设备品牌 | 首页/状态页内部调用 | `jjm2473/openwrt-apps` | ✅ 开源 | **✅ 推荐打包** | 实用小体验优化 |
| **GPU 占用监控 (nvtop)** | `nvtop` | 类似 `htop` 的 Intel/AMD 核显实时解码与 3D 占用命令行监控 | 纯 CLI: `nvtop` | `jjm2473/openwrt-apps` | ✅ 开源 (GPLv3+) | **✅ 推荐打包** | x86 核显转码排障利器，无常驻开销 |
| **额外硬件固件** | `iwlwifi-firmware-ax211`, `xe-firmware`, `qed-firmware` | Intel AX211 Wi-Fi 6E、Intel Xe 核显/独显、QLogic 万兆网卡微码 | `/lib/firmware` | `istoreos/istoreos` (`linux-firmware`) | 可再分发固件 | **✅ 推荐打包** | 保障新硬件（Wi-Fi 6E / 新 Intel 核显 / 万兆网卡）通用兼容性 |
| **在线 OTA 更新** | `luci-app-ota`, `luci-i18n-ota-zh-cn` | 检查并在线下载官方完整版 iStoreOS 固件 | LuCI: `系统 → 固件更新` | `istoreos/istoreos` (`package/diy/luci-app-ota`) | ✅ 开源 | **❌ 推荐剔除** | 自编译精简版点官方 OTA 会误刷回官方臃肿版 |
| **旧版文件传输** | `luci-app-filetransfer`, `luci-i18n-filetransfer-zh-cn`, `luci-lib-fs` | 老旧 Lua 版单文件上传/安装器 | LuCI: `系统 → 文件传输` | `jjm2473/openwrt-third` | ✅ 开源 | **❌ 推荐剔除** | 旧 Lua 插件，由官方纯 JS `luci-app-filemanager` 全面替代 |
| **易有云 LinkEase** | `linkease`, `linkease-common-bin`, `luci-app-linkease`, `luci-i18n-linkease-zh-cn`, `luci-lib-linkeasefile` | 易有云私有云穿透、相册同步、QuickStart 文件管理后端 | LuCI: `服务 → 易有云`；端口 `8897` | `linkease/nas-packages(-luci)` | ❌ **闭源二进制** | **❌ 推荐剔除** | 商业闭源套件，占空间且非路由核心 |
| **DDNSTO 穿透** | `ddnsto`, `luci-app-ddnsto`, `luci-i18n-ddnsto-zh-cn` | 易有云收费内网穿透客户端 | LuCI: `服务 → DDNSTO` | `linkease/nas-packages(-luci)` | ❌ **闭源二进制** | **❌ 推荐剔除** | 商业闭源，现代场景用 Tailscale / Cloudflared / FRP |
| **Unishare 统一共享** | `unishare`, `luci-app-unishare`, `luci-i18n-unishare-zh-cn`, `webdav2` | 易有云封装的 Samba + WebDAV 统一共享面板与闭源 WebDAV 服务端 | LuCI: `服务 → 文件共享` | `linkease/nas-packages(-luci)` | ❌ **闭源二进制** | **❌ 推荐剔除** | 闭源黑盒，不如直接用原生 Samba4 |
| **OpenAppFilter (OAF)** | `appfilter`, `kmod-oaf`, `luci-app-oaf`, `luci-i18n-oaf-zh-cn` | 应用层识别与家长控制/App 屏蔽（附带数百张 App 图标） | LuCI: `服务 → 应用过滤` | `jjm2473/OpenAppFilter` | ✅ 开源 (GPL) | **❌ 推荐剔除** | 非刚需、占空间大，且内核升级时极易炸编译 |
| **CIFS 客户端挂载 UI** | `luci-app-cifs-mount`, `luci-i18n-cifs-mount-zh-cn` | 挂载局域网其他 SMB 共享到本机的旧版 Lua 页面 | LuCI: `服务 → 挂载 SMB` | `linkease/istore-packages` | ✅ 开源 | **❌ 推荐剔除** | 旧 Lua 插件，极少需要让路由器反向挂别的 SMB 盘 |
| **NFS 管理 UI** | `luci-app-nfs`, `luci-i18n-nfs-zh-cn` | 配置 NFS 导出的旧版 Lua 页面 | LuCI: `服务 → NFS 管理` | `linkease/istore-packages` | ✅ 开源 | **❌ 推荐剔除** | 旧 Lua 插件，家庭局域网通用 SMB 足够 |
| **阿里云 DDNS 脚本** | `ddns-scripts_aliyun` | 阿里云 DDNS 扩展脚本 | `服务 → 动态 DNS` | `linkease/istore-packages` | ✅ 开源 | **❌ 推荐剔除** | DDNS 属于业务层，现代场景用 `ddns-go` / Lucky 替代 |

---

## 二、iStoreOS 独有外挂内核驱动（OpenWrt 25.12 官方源不存在）

| 套件名称 | 包含软件包 | 功能说明 | 入口位置 | 来源仓库 | 开源状态 | 推荐策略 | 推荐理由 |
|---|---|---|---|---|---|---|---|
| **Intel 核显 SR-IOV** | `kmod-drm-i915-coex`, `kmod-drm-xe-sriov`, `kmod-intel-sriov-compat` | Intel 11~14代及新一代 Xe 核显 SR-IOV 虚拟化切分驱动 | `系统 → 杂项设置 → 驱动` | `strongtz/i915-sriov-dkms` | ✅ 开源 (GPLv2) | **✅ 推荐打包** | x86 核显虚拟化重要特性，不启用不冲突 |
| **Realtek 外挂网卡驱动** | `kmod-r8168`, `kmod-r8125`, `kmod-r8126`, `kmod-r8127` | Realtek 1G / 2.5G / 5G / 10G 官方外挂源码驱动（替代内核 `r8169`） | `系统 → 杂项设置 → 驱动` | `istoreos/istoreos` (`package/kernel/`) | ✅ 开源 (GPLv2) | **✅ 必留** | 解决大量 x86 软路由 Realtek 网卡断流问题 |

*(注：`kmod-oaf` 已合并至表一的 OpenAppFilter 条目中，推荐剔除。)*

---

## 三、OpenWrt 25.12 上游源已有的用户态套件（iStoreOS 打包进 `/rom`）

以下全部来自 **OpenWrt 25.12 官方开源源**（`openwrt/openwrt`、`openwrt/packages`、`openwrt/luci`）。

| 套件名称 | 包含软件包（合并） | 功能说明 | 入口位置 | 开源状态 | 推荐策略 | 推荐理由 |
|---|---|---|---|---|---|---|
| **完整版 DNS/DHCP** | `dnsmasq-full` | 完整版 dnsmasq（含 nftset/ipset/DNSSEC/DHCPv6/TFTP，替代精简 `dnsmasq`） | LuCI: `网络 → DHCP/DNS` | ✅ 开源 (GPLv2) | **✅ 必留** | 代理分流与高级 DNS 硬需求 |
| **LuCI Web 后台核心** | `luci`, `luci-light`, `luci-ssl`, `luci-compat`, `luci-mod-admin-full`, `luci-mod-network`, `luci-mod-status`, `luci-mod-system`, `luci-app-firewall`, `luci-i18n-firewall-zh-cn`, `luci-app-package-manager`, `luci-i18n-package-manager-zh-cn`, `luci-theme-bootstrap`, `uhttpd`, `uhttpd-mod-ubus`, `px5g-mbedtls`, `rpcd-mod-rrdns` | 完整 Web 管理后台、防火墙、原生 APK 软件管理、HTTPS 支持及兼容层 | Web: `http(s)://<IP>` | ✅ 开源 (Apache-2.0) | **✅ 必留** | 系统核心管理界面（注：`luci-compat` 为 DiskMan/杂项设置等底层依赖） |
| **基础网络协议** | `luci-proto-ipv6`, `luci-proto-ppp`, `proto-bonding`, `ds-lite`, `map`, `gre`, `luci-proto-gre`, `ipip`, `luci-proto-ipip`, `luci-proto-autoip`, `luci-proto-external`, `external-protocol` | PPPoE、IPv6、多网口链路聚合 (LACP)、常见隧道协议 | LuCI: `网络 → 接口` | ✅ 开源 | **✅ 推荐打包** | 通用路由基础协议，体积极小 |
| **WireGuard VPN** | `wireguard-tools`, `luci-proto-wireguard` | 现代内核级高性能 VPN | LuCI: `网络 → 接口`；CLI: `wg` | ✅ 开源 (GPLv2) | **✅ 推荐打包** | 轻快标准，居家异地组网基础 |
| **Relayd 中继 / Unet 组网** | `relayd`, `luci-proto-relay`, `unetd`, `unet-cli`, `luci-proto-unet` | 伪桥接中继、OpenWrt 原生网状组网 | LuCI: `网络 → 接口` | ✅ 开源 | **✅ 推荐打包** | 体积极小，不启用零开销，兼容更多拓扑 |
| **UPnP 自动端口映射** | `miniupnpd-nftables`, `luci-app-upnp`, `luci-i18n-upnp-zh-cn` | 局域网游戏机/BT/P2P 自动映射端口 | LuCI: `服务 → UPnP` | ✅ 开源 (BSD) | **✅ 推荐打包** | 家用路由高频刚需，极轻 |
| **网络唤醒 (WOL)** | `etherwake`, `luci-app-wol`, `luci-i18n-wol-zh-cn` | 网页一键远程唤醒局域网电脑/NAS | LuCI: `服务 → 网络唤醒` | ✅ 开源 | **✅ 推荐打包** | 仅几 KB，实用性极高 |
| **网页终端 (ttyd)** | `ttyd`, `luci-app-ttyd`, `luci-i18n-ttyd-zh-cn` | 浏览器直接进路由器 SSH 命令行 | LuCI: `系统 → 终端` (端口 7681) | ✅ 开源 (MIT) | **✅ 推荐打包** | 应急排障神器 |
| **SFTP 服务端** | `openssh-sftp-server` | 支持 WinSCP / FileZilla / VSCode Remote 传文件 | SSH SFTP 子系统 | ✅ 开源 (BSD) | **✅ 推荐打包** | 运维必备 |
| **iptables-nft 兼容层** | `iptables-nft`, `ip6tables-nft`, `xtables-nft`, `iptables-mod-extra`, `iptables-mod-conntrack-extra`, `ipset` | 将旧脚本的 `iptables`/`ipset` 调用透明转译到 nftables | CLI: `iptables`, `ipset` | ✅ 开源 (GPLv2) | **✅ 推荐打包** | Docker 及部分第三方软件仍需兼容层 |
| **Docker 容器平台** | `docker`, `dockerd`, `docker-compose`, `containerd`, `runc`, `tini`, `luci-app-dockerman`, `luci-i18n-dockerman-zh-cn` | 完整 Docker 引擎、Compose 编排与 25.12 新版 JS 管理界面 | LuCI: `服务 → Docker`；CLI: `docker` | ✅ 开源 (Apache-2.0) | **✅ 推荐打包** | x86 小主机跑自托管服务核心底座 |
| **Samba4 文件共享与发现** | `samba4-server`, `samba4-libs`, `luci-app-samba4`, `luci-i18n-samba4-zh-cn`, `wsdd2`, `avahi-dbus-daemon`, `avahi-autoipd`, `avahi-utils`, `dbus` | SMB 文件共享 + Windows 网上邻居发现 + macOS/Bonjour `.local` 发现 | LuCI: `服务 → 网络共享` | ✅ 开源 (GPLv3/LGPL) | **✅ 推荐打包** | 局域网最通用的文件共享方案 |
| **硬盘休眠 (hd-idle)** | `hd-idle`, `luci-app-hd-idle`, `luci-i18n-hd-idle-zh-cn` | 机械硬盘空闲自动停转休眠 | LuCI: `服务 → 硬盘休眠` | ✅ 开源 (GPLv2) | **✅ 推荐打包** | 挂机械盘必备，极轻 |
| **磁盘/文件系统/RAID 工具** | `smartmontools`, `smartmontools-drivedb`, `smartd`, `mdadm`, `parted`, `fdisk`, `lsblk`, `losetup`, `btrfs-progs`, `badblocks`, `swap-utils`, `zram-swap` | SMART 检测、RAID、分区、Btrfs、回环挂载、zRAM 内存压缩交换 | CLI + `quickstart`/`diskman` 调用 | ✅ 开源 (GPLv2) | **✅ 必留** | 多数为 `quickstart`/`diskman` 硬依赖 |
| **Wi-Fi 无线基础与固件** | `hostapd-common`, `hostapd-openssl`, `wpa-supplicant-openssl`, `wpa-cli`, `iw`, `wifi-scripts`, `wireless-regdb`, `rpcd-mod-iwinfo`, `iwlwifi-firmware-ax101`, `iwlwifi-firmware-ax200`, `iwlwifi-firmware-ax201`, `iwlwifi-firmware-ax210`, `iwlwifi-firmware-ax411`, `iwlwifi-firmware-be200`, `iwlwifi-firmware-iwl8265`, `mwifiex-pcie-firmware`, `rtl8192cu-firmware`, `rtl8192de-firmware`, `rtl8192se-firmware`, `rtl8723de-firmware`, `rtl8812a-firmware`, `rtl8821a-firmware`, `rtl8821ae-firmware`, `rtl8821ce-firmware`, `rtl8822be-firmware`, `rtl8822ce-firmware`, `rtl8851be-firmware`, `rtl8852ae-firmware`, `rtl8852be-firmware`, `rtl8852ce-firmware`, `rtl8922ae-firmware` | PCIe/USB Wi-Fi 网卡 AP/客户端功能及微码固件 | LuCI: `网络 → 无线` | 工具开源 / 固件可再分发 | **✅ 推荐打包** | 兼顾通用 x86 主机及外接无线网卡兼容性 |
| **核心命令行与排障工具** | `bash`, `coreutils`, `coreutils-stat`, `coreutils-stty`, `ip-full`, `ethtool`, `iperf3`, `tcpdump`, `htop`, `procps-ng`, `procps-ng-vmstat`, `sysstat`, `sysfsutils`, `lm-sensors`, `pciutils`, `pciids`, `usbutils`, `usbids`, `lscpu`, `tar`, `unzip`, `bzip2`, `xz`, `xz-utils`, `wget-ssl`, `ca-certificates`, `openssl-util`, `grub2-editenv`, `resolveip`, `script-utils` | 日常 SSH 排障、网速测试、抓包、硬件查看、解压、证书与脚本依赖 | CLI | ✅ 开源 | **✅ 推荐打包** | x86 空间充裕，自带全套排障工具极大提升运维效率 |
| **Linux 完整账号工具 (34 个)** | `shadow`, `shadow-chage`, `shadow-chfn`, `shadow-chgpasswd`, `shadow-chpasswd`, `shadow-chsh`, `shadow-common`, `shadow-expiry`, `shadow-faillog`, `shadow-gpasswd`, `shadow-groupadd`, `shadow-groupdel`, `shadow-groupmems`, `shadow-groupmod`, `shadow-grpck`, `shadow-grpconv`, `shadow-grpunconv`, `shadow-login`, `shadow-logoutd`, `shadow-newgidmap`, `shadow-newgrp`, `shadow-newuidmap`, `shadow-newusers`, `shadow-nologin`, `shadow-passwd`, `shadow-pwck`, `shadow-pwconv`, `shadow-pwunconv`, `shadow-su`, `shadow-useradd`, `shadow-userdel`, `shadow-usermod`, `shadow-utils`, `shadow-vipw` | 完整 Linux 用户/组管理工具集 | CLI (`/usr/sbin`) | ✅ 开源 (BSD-3-Clause) | **✅ 必留** | `quickstart` 硬依赖 `shadow-utils`/`shadow-useradd` |
| **有线/核显/NPU 硬件微码** | `amdgpu-firmware`, `radeon-firmware`, `ivpu-firmware`, `bnx2x-firmware`, `e100-firmware`, `edgeport-firmware`, `r8152-firmware` | 核显、NPU、万兆/USB 有线网卡硬件微码 | `/lib/firmware` | 可再分发固件 | **✅ 推荐打包** | 保障各类 x86 硬件通用兼容性 |
| **底层共享动态库与辅助库 (77 个)** | `glib2`, `libacl`, `libatomic`, `libavahi-client`, `libavahi-dbus-support`, `libbpf`, `libbz2`, `libcap`, `libcap-ng`, `libdaemon`, `libdbus`, `libdrm`, `libelf`, `libevdev`, `libevent2`, `libexpat`, `libfdisk`, `libffi`, `libfuse`, `libgcrypt`, `libgdbm`, `libgmp`, `libgnutls`, `libgpg-error`, `libiperf3`, `libipset`, `libiptext`, `libiptext-nft`, `libiptext6`, `libiwinfo`, `libiwinfo-data`, `libkmod`, `liblzma`, `liblzo`, `libnatpmp`, `libncurses`, `libnetfilter-conntrack`, `libnettle`, `libnfnetlink`, `libnl`, `libnl-cli`, `libnl-core`, `libnl-genl`, `libnl-nf`, `libnl-route`, `libopenssl`, `libopenssl-conf`, `libopenssl-legacy`, `libparted`, `libpcap`, `libpci`, `libpcre2`, `libpopt`, `libreadline`, `libseccomp`, `libsensors`, `libsqlite3`, `libstdcpp`, `libsysfs`, `libtasn1`, `libuci-lua`, `libudev-zero`, `liburing`, `libusb-1.0`, `libuv`, `libwebsockets-full`, `libxml2`, `libxtables`, `libzstd`, `lsqlite3`, `luci-lib-ipkg`, `luci-lib-uqr`, `terminfo`, `ucode-mod-digest`, `ucode-mod-nl80211`, `ucode-mod-rtnl`, `ucode-mod-socket` | 上述保留软件的自动共享库与运行库依赖 | `/usr/lib` | ✅ 开源 | **✅ 自动管理** | 随主包裁剪自动增减 |
| **SSTP VPN** | `sstp-client`, `luci-proto-sstp` | 老旧微软 SSTP VPN 客户端 | LuCI: `网络 → 接口` | ✅ 开源 (GPLv2) | **❌ 推荐剔除** | 过时协议，现代用 WireGuard / Tailscale 替代 |
| **NFS 共享套件** | `nfs-kernel-server`, `nfs-kernel-server-utils`, `nfs-utils`, `rpcbind`, `libtirpc`, `libwrap` | Linux NFS 服务端与客户端 | 服务: `nfsd`, `rpcbind` | ✅ 开源 (GPLv2) | **❌ 推荐剔除** | 非通用家庭必需，需要时可后装 |
| **CIFS 客户端挂载** | `cifsmount` | 命令行挂载外部 SMB 共享 (`mount.cifs`) | CLI: `mount.cifs` | ✅ 开源 (GPLv3) | **❌ 推荐剔除** | 路由器通常做服务端而非客户端 |
| **WebDAV 客户端挂载** | `davfs2`, `libneon` | 将远程 WebDAV 挂成本地目录 | CLI: `mount.davfs` | ✅ 开源 (GPLv3) | **❌ 推荐剔除** | 现代场景用 OpenList 替代，无需内核挂载 |
| **动态域名 DDNS** | `ddns-scripts`, `ddns-scripts-services`, `ddns-scripts-cloudflare`, `ddns-scripts-dnspod`, `luci-app-ddns`, `luci-i18n-ddns-zh-cn` | OpenWrt 传统 DDNS 脚本套件 | LuCI: `服务 → 动态 DNS` | ✅ 开源 (GPLv2) | **❌ 推荐剔除** | 属于业务层且较老旧，现代用 `ddns-go` / Lucky 替代 |
| **4G/5G 蜂窝与 ADB 拨号** | `modemmanager`, `luci-proto-modemmanager`, `luci-proto-3g`, `luci-proto-qmi`, `luci-proto-mbim`, `luci-proto-ncm`, `uqmi`, `qmi-utils`, `umbim`, `wwan`, `comgt`, `comgt-directip`, `comgt-ncm`, `chat`, `usb-modeswitch`, `adb`, `adb-enablemodem`, `libqmi`, `libmbim`, `libqrtr-glib` | 4G/5G 模组、USB 上网卡及安卓手机 ADB 共享蜂窝网络全家桶 | LuCI: `网络 → 接口` / 后台服务 | ✅ 开源 | **❌ 推荐剔除** | 绝大多数有线 x86 软路由用不到，体量大、进程多 |
| **开发级调用追踪** | `strace` | 追踪进程 Linux 系统调用 | CLI: `strace` | ✅ 开源 (LGPL) | **❌ 推荐剔除** | 纯开发调试工具，日常路由运维极少用 |
| **Perl 与 `sensors-detect` (28 个)** | `perl`, `perlbase-base`, `perlbase-bytes`, `perlbase-class`, `perlbase-config`, `perlbase-cwd`, `perlbase-errno`, `perlbase-essential`, `perlbase-fcntl`, `perlbase-file`, `perlbase-filehandle`, `perlbase-i18n`, `perlbase-integer`, `perlbase-io`, `perlbase-list`, `perlbase-locale`, `perlbase-params`, `perlbase-posix`, `perlbase-re`, `perlbase-scalar`, `perlbase-selectsaver`, `perlbase-socket`, `perlbase-symbol`, `perlbase-tie`, `perlbase-unicore`, `perlbase-utf8`, `perlbase-xsloader`, `lm-sensors-detect` | Perl 解释器（主要仅为了跑 `sensors-detect` 硬件探测脚本） | CLI: `perl`, `sensors-detect` | ✅ 开源 (Artistic/GPL) | **❌ 推荐剔除** | 体积较大（十余 MB）；日常看温度的 `sensors` 是 C 程序，不依赖 Perl |

---

## 四、OpenWrt 25.12 上游源已有、iStoreOS 额外预装的全部 490 个内核驱动 (`kmod-*`)

全部来自 `openwrt/openwrt` 6.12 内核（开源 GPLv2），按 13 个硬件与功能家族完整展开（零省略）：

| 驱动家族 | 数量 | 全部包含软件包（零省略） | 推荐策略 | 理由 |
|---|---|---|---|---|
| **网络/防火墙/隧道/Docker/流控** | 90 | `kmod-atm`, `kmod-bonding`, `kmod-br-netfilter`, `kmod-dnsresolver`, `kmod-dummy`, `kmod-gre`, `kmod-gre6`, `kmod-hfcmulti`, `kmod-hfcpci`, `kmod-ifb`, `kmod-inet-diag`, `kmod-ip6-tunnel`, `kmod-ip6tables`, `kmod-ipip`, `kmod-ipsec`, `kmod-ipsec4`, `kmod-ipsec6`, `kmod-ipt-conntrack`, `kmod-ipt-conntrack-extra`, `kmod-ipt-core`, `kmod-ipt-extra`, `kmod-ipt-ipopt`, `kmod-ipt-ipset`, `kmod-ipt-nat`, `kmod-ipt-nat6`, `kmod-ipt-physdev`, `kmod-iptunnel`, `kmod-iptunnel4`, `kmod-iptunnel6`, `kmod-ipvlan`, `kmod-l2tp`, `kmod-l2tp-eth`, `kmod-l2tp-ip`, `kmod-macsec`, `kmod-macvlan`, `kmod-misdn`, `kmod-mppe`, `kmod-nat46`, `kmod-net-selftests`, `kmod-netlink-diag`, `kmod-nf-conncount`, `kmod-nf-conntrack-netlink`, `kmod-nf-ipt`, `kmod-nf-ipt6`, `kmod-nf-ipvs`, `kmod-nf-nat6`, `kmod-nf-nathelper`, `kmod-nf-nathelper-amanda`, `kmod-nf-nathelper-broadcast`, `kmod-nf-nathelper-extra`, `kmod-nf-nathelper-h323`, `kmod-nf-nathelper-irc`, `kmod-nf-nathelper-netbios`, `kmod-nf-nathelper-pptp`, `kmod-nf-nathelper-sane`, `kmod-nf-nathelper-sip`, `kmod-nf-nathelper-snmp`, `kmod-nf-nathelper-tftp`, `kmod-nf-socket`, `kmod-nf-tproxy`, `kmod-nft-bridge`, `kmod-nft-compat`, `kmod-nft-netdev`, `kmod-nft-socket`, `kmod-nft-tproxy`, `kmod-pppol2tp`, `kmod-pptp`, `kmod-sched`, `kmod-sched-bpf`, `kmod-sched-cake`, `kmod-sched-connmark`, `kmod-sched-core`, `kmod-sched-ctinfo`, `kmod-sched-flower`, `kmod-sched-ipset`, `kmod-sched-mqprio`, `kmod-sched-mqprio-common`, `kmod-sctp`, `kmod-siit`, `kmod-sit`, `kmod-solos-pci`, `kmod-tls`, `kmod-trelay`, `kmod-tun`, `kmod-udptunnel4`, `kmod-udptunnel6`, `kmod-veth`, `kmod-vxlan`, `kmod-wireguard`, `kmod-xdp-sockets-diag` | **✅ 必留** | 软路由转发、透明代理、CAKE 流控、Docker 网络与 VPN 核心能力（自编译内核无法从官方源补装 `kmod-*`，必须一次打全） |
| **有线网卡与交换机驱动** | 60 | `kmod-3c59x`, `kmod-8139cp`, `kmod-8139too`, `kmod-alx`, `kmod-atl1`, `kmod-atl1c`, `kmod-atl1e`, `kmod-atl2`, `kmod-atlantic`, `kmod-b44`, `kmod-be2net`, `kmod-bnx2x`, `kmod-dm9000`, `kmod-e100`, `kmod-et131x`, `kmod-ethoc`, `kmod-fixed-phy`, `kmod-i40e`, `kmod-iavf`, `kmod-igbvf`, `kmod-ixgbevf`, `kmod-libeth`, `kmod-libie`, `kmod-mdio-gpio`, `kmod-mlx4-core`, `kmod-mlx5-core`, `kmod-mlxfw`, `kmod-natsemi`, `kmod-ne2k-pci`, `kmod-niu`, `kmod-pcnet32`, `kmod-phy-ax88796b`, `kmod-phy-bcm84881`, `kmod-phy-broadcom`, `kmod-phy-microchip`, `kmod-phy-smsc`, `kmod-phylib-broadcom`, `kmod-qed`, `kmod-qede`, `kmod-qedf`, `kmod-qlcnic`, `kmod-r6040`, `kmod-sfc`, `kmod-sfc-falcon`, `kmod-sfp`, `kmod-sis190`, `kmod-sis900`, `kmod-skge`, `kmod-sky2`, `kmod-swconfig`, `kmod-switch-ip17xx`, `kmod-switch-rtl8306`, `kmod-switch-rtl8366-smi`, `kmod-switch-rtl8366rb`, `kmod-switch-rtl8366s`, `kmod-switch-rtl8367b`, `kmod-tulip`, `kmod-via-rhine`, `kmod-via-velocity`, `kmod-vmxnet3` | **✅ 推荐保留** | 保证各类 x86 物理机（Intel/Realtek/Mellanox/Broadcom/Aquantia）及 PVE/ESXi/QEMU 网卡即插即用 |
| **USB 网卡驱动** | 20 | `kmod-usb-net`, `kmod-usb-net-aqc111`, `kmod-usb-net-asix`, `kmod-usb-net-asix-ax88179`, `kmod-usb-net-cdc-eem`, `kmod-usb-net-cdc-ether`, `kmod-usb-net-cdc-subset`, `kmod-usb-net-dm9601-ether`, `kmod-usb-net-ipheth`, `kmod-usb-net-kaweth`, `kmod-usb-net-lan78xx`, `kmod-usb-net-mcs7830`, `kmod-usb-net-pegasus`, `kmod-usb-net-pl`, `kmod-usb-net-rndis`, `kmod-usb-net-rtl8150`, `kmod-usb-net-rtl8152`, `kmod-usb-net-smsc75xx`, `kmod-usb-net-smsc95xx`, `kmod-usb-net-sr9700` | **✅ 推荐保留** | 外接 USB 有线网卡及手机 USB 共享网络应急必备 |
| **USB 总线、存储、串口与外设驱动** | 45 | `kmod-usb-atm`, `kmod-usb-audio`, `kmod-usb-cm109`, `kmod-usb-common`, `kmod-usb-core`, `kmod-usb-dwc2`, `kmod-usb-dwc3`, `kmod-usb-ehci`, `kmod-usb-hid`, `kmod-usb-hid-cp2112`, `kmod-usb-ledtrig-usbport`, `kmod-usb-ohci`, `kmod-usb-ohci-pci`, `kmod-usb-printer`, `kmod-usb-roles`, `kmod-usb-serial`, `kmod-usb-serial-ark3116`, `kmod-usb-serial-belkin`, `kmod-usb-serial-ch341`, `kmod-usb-serial-cp210x`, `kmod-usb-serial-cypress-m8`, `kmod-usb-serial-dmx_usb_module`, `kmod-usb-serial-edgeport`, `kmod-usb-serial-ftdi`, `kmod-usb-serial-garmin`, `kmod-usb-serial-keyspan`, `kmod-usb-serial-mct`, `kmod-usb-serial-mos7720`, `kmod-usb-serial-mos7840`, `kmod-usb-serial-oti6858`, `kmod-usb-serial-pl2303`, `kmod-usb-serial-simple`, `kmod-usb-serial-ti-usb`, `kmod-usb-serial-visor`, `kmod-usb-storage`, `kmod-usb-storage-extras`, `kmod-usb-storage-uas`, `kmod-usb-uhci`, `kmod-usb-xhci-hcd`, `kmod-usb2`, `kmod-usb2-pci`, `kmod-usb3`, `kmod-usbip`, `kmod-usbip-client`, `kmod-usbip-server` | **✅ 推荐保留** | U 盘/移动硬盘、串口调试线、键盘/打印机/USBIP 通用支持 |
| **虚拟化与硬件直通驱动** | 11 | `kmod-9pnet`, `kmod-9pvirtio`, `kmod-fs-9p`, `kmod-irqbypass`, `kmod-kvm-amd`, `kmod-kvm-intel`, `kmod-kvm-x86`, `kmod-vfio`, `kmod-vfio-pci`, `kmod-vhost`, `kmod-vhost-net` | **✅ 推荐保留** | 运行 Docker QEMU / KVM 虚拟机与 PCIe 设备直通必备 |
| **文件系统与块设备驱动** | 31 | `kmod-aoe`, `kmod-block2mtd`, `kmod-dax`, `kmod-fs-autofs4`, `kmod-fs-binfmt-misc`, `kmod-fs-btrfs`, `kmod-fs-configfs`, `kmod-fs-cramfs`, `kmod-fs-efivarfs`, `kmod-fs-exfat`, `kmod-fs-ext4`, `kmod-fs-f2fs`, `kmod-fs-hfs`, `kmod-fs-hfsplus`, `kmod-fs-isofs`, `kmod-fs-jfs`, `kmod-fs-ksmbd`, `kmod-fs-minix`, `kmod-fs-msdos`, `kmod-fs-netfs`, `kmod-fs-ntfs3`, `kmod-fs-reiserfs`, `kmod-fs-smbfs-common`, `kmod-fs-squashfs`, `kmod-fs-udf`, `kmod-fs-xfs`, `kmod-fuse`, `kmod-loop`, `kmod-nbd`, `kmod-nls-cp936`, `kmod-nls-ucs2-utils` | **✅ 推荐保留** | ext4/btrfs/xfs/exfat/ntfs3/f2fs/ksmbd/fuse/loop/nbd 等全文件系统支持 |
| **磁盘控制器与软 RAID 驱动** | 31 | `kmod-ata-ahci`, `kmod-ata-artop`, `kmod-ata-core`, `kmod-ata-nvidia-sata`, `kmod-ata-pdc202xx-old`, `kmod-ata-piix`, `kmod-ata-sil`, `kmod-ata-sil24`, `kmod-ata-via-sata`, `kmod-cdrom`, `kmod-dm`, `kmod-dm-raid`, `kmod-iscsi-initiator`, `kmod-libfc`, `kmod-libfcoe`, `kmod-libsas`, `kmod-md-linear`, `kmod-md-mod`, `kmod-md-raid0`, `kmod-md-raid1`, `kmod-md-raid10`, `kmod-md-raid456`, `kmod-mmc`, `kmod-mmc-spi`, `kmod-mpt3sas`, `kmod-mvsas`, `kmod-scsi-cdrom`, `kmod-scsi-core`, `kmod-scsi-generic`, `kmod-scsi-raid`, `kmod-scsi-tape` | **✅ 推荐保留** | 通用 x86 主板 SATA/AHCI/SCSI/SAS/RAID/SD/eMMC 硬盘识别必备 |
| **核显与音视频驱动** | 13 | `kmod-drm-amdgpu`, `kmod-drm-gpuvm`, `kmod-drm-ivpu`, `kmod-drm-radeon`, `kmod-drm-sched`, `kmod-fb-io-fops`, `kmod-media-controller`, `kmod-sound-core`, `kmod-sound-midi2`, `kmod-sound-midi2-usb`, `kmod-video-core`, `kmod-video-uvc`, `kmod-video-videobuf2` | **✅ 推荐保留** | Intel/AMD 核显硬解、通用摄像头与音频外设支持 |
| **加密、压缩与安全内核库** | 60 | `kmod-asn1-decoder`, `kmod-crypto-acompress`, `kmod-crypto-aead`, `kmod-crypto-arc4`, `kmod-crypto-authenc`, `kmod-crypto-blake2b`, `kmod-crypto-cbc`, `kmod-crypto-ccm`, `kmod-crypto-cmac`, `kmod-crypto-crc32`, `kmod-crypto-ctr`, `kmod-crypto-cts`, `kmod-crypto-deflate`, `kmod-crypto-des`, `kmod-crypto-ecb`, `kmod-crypto-echainiv`, `kmod-crypto-fcrypt`, `kmod-crypto-gcm`, `kmod-crypto-geniv`, `kmod-crypto-gf128`, `kmod-crypto-ghash`, `kmod-crypto-hmac`, `kmod-crypto-hw-ccp`, `kmod-crypto-kpp`, `kmod-crypto-lib-chacha20`, `kmod-crypto-lib-chacha20poly1305`, `kmod-crypto-lib-curve25519`, `kmod-crypto-lib-poly1305`, `kmod-crypto-manager`, `kmod-crypto-md5`, `kmod-crypto-michael-mic`, `kmod-crypto-null`, `kmod-crypto-pcbc`, `kmod-crypto-rng`, `kmod-crypto-rsa`, `kmod-crypto-seqiv`, `kmod-crypto-sha1`, `kmod-crypto-sha256`, `kmod-crypto-sha3`, `kmod-crypto-sha512`, `kmod-crypto-user`, `kmod-crypto-xxhash`, `kmod-keys-encrypted`, `kmod-keys-trusted`, `kmod-lib-crc-itu-t`, `kmod-lib-crc16`, `kmod-lib-crc7`, `kmod-lib-crc8`, `kmod-lib-lzo`, `kmod-lib-raid6`, `kmod-lib-textsearch`, `kmod-lib-xor`, `kmod-lib-xxhash`, `kmod-lib-zlib-deflate`, `kmod-lib-zlib-inflate`, `kmod-lib-zstd`, `kmod-oid-registry`, `kmod-random-core`, `kmod-tpm`, `kmod-zram` | **✅ 必留** | WireGuard/TLS/Btrfs/zRAM/TPM 等内核底层依赖 |
| **主板传感器、热控与外设** | 10 | `kmod-chaoskey`, `kmod-hid`, `kmod-hid-generic`, `kmod-hwmon-drivetemp`, `kmod-hwmon-it87`, `kmod-hwmon-vid`, `kmod-input-evdev`, `kmod-ledtrig-activity`, `kmod-ppdev`, `kmod-thermal` | **✅ 推荐保留** | 主板温度/风扇传感 (it87/drivetemp)、LED、输入设备支持 |
| **Wi-Fi 无线驱动（全系）** | 86 | `kmod-ath`, `kmod-ath10k`, `kmod-ath11k`, `kmod-ath11k-pci`, `kmod-ath12k`, `kmod-cfg80211`, `kmod-iwlwifi`, `kmod-mac80211`, `kmod-mt76-connac`, `kmod-mt76-core`, `kmod-mt76-usb`, `kmod-mt7615-common`, `kmod-mt7615-firmware`, `kmod-mt7615e`, `kmod-mt7622-firmware`, `kmod-mt7663-firmware-ap`, `kmod-mt7663-usb-sdio`, `kmod-mt7663u`, `kmod-mt76x0-common`, `kmod-mt76x02-common`, `kmod-mt76x02-usb`, `kmod-mt76x0u`, `kmod-mt76x2-common`, `kmod-mt76x2u`, `kmod-mt7915-firmware`, `kmod-mt7915e`, `kmod-mt7916-firmware`, `kmod-mt7921-common`, `kmod-mt7921-firmware`, `kmod-mt7921e`, `kmod-mt7921u`, `kmod-mt7922-firmware`, `kmod-mt7925-common`, `kmod-mt7925-firmware`, `kmod-mt7925e`, `kmod-mt7925u`, `kmod-mt792x-common`, `kmod-mt792x-usb`, `kmod-mt7992-23-firmware`, `kmod-mt7992-firmware`, `kmod-mt7996-233-firmware`, `kmod-mt7996-firmware`, `kmod-mt7996-firmware-common`, `kmod-mt7996e`, `kmod-mwifiex-pcie`, `kmod-rtl8192c-common`, `kmod-rtl8192cu`, `kmod-rtl8192d-common`, `kmod-rtl8192de`, `kmod-rtl8192se`, `kmod-rtl8821ae`, `kmod-rtl8xxxu`, `kmod-rtlwifi`, `kmod-rtlwifi-btcoexist`, `kmod-rtlwifi-pci`, `kmod-rtlwifi-usb`, `kmod-rtw88`, `kmod-rtw88-8723d`, `kmod-rtw88-8723de`, `kmod-rtw88-8723du`, `kmod-rtw88-8723x`, `kmod-rtw88-8812a`, `kmod-rtw88-8812au`, `kmod-rtw88-8821a`, `kmod-rtw88-8821au`, `kmod-rtw88-8821c`, `kmod-rtw88-8821ce`, `kmod-rtw88-8821cu`, `kmod-rtw88-8822b`, `kmod-rtw88-8822be`, `kmod-rtw88-8822bu`, `kmod-rtw88-8822c`, `kmod-rtw88-8822ce`, `kmod-rtw88-8822cu`, `kmod-rtw88-88xxa`, `kmod-rtw88-pci`, `kmod-rtw88-usb`, `kmod-rtw89`, `kmod-rtw89-8851be`, `kmod-rtw89-8852ae`, `kmod-rtw89-8852b-common`, `kmod-rtw89-8852be`, `kmod-rtw89-8852ce`, `kmod-rtw89-8922ae`, `kmod-rtw89-pci`, `kmod-ssb` | **✅ 推荐保留** | 兼顾通用 x86 主机及外接无线网卡兼容性 |
| **4G/5G 蜂窝 Modem 驱动** | 25 | `kmod-mhi-bus`, `kmod-mhi-net`, `kmod-mhi-pci-generic`, `kmod-mhi-wwan-ctrl`, `kmod-mhi-wwan-mbim`, `kmod-mtk-t7xx`, `kmod-qcom-qmi-helpers`, `kmod-qrtr`, `kmod-qrtr-mhi`, `kmod-qrtr-tun`, `kmod-usb-acm`, `kmod-usb-net-cdc-mbim`, `kmod-usb-net-cdc-ncm`, `kmod-usb-net-hso`, `kmod-usb-net-huawei-cdc-ncm`, `kmod-usb-net-kalmia`, `kmod-usb-net-qmi-wwan`, `kmod-usb-net-sierrawireless`, `kmod-usb-serial-ipw`, `kmod-usb-serial-option`, `kmod-usb-serial-qualcomm`, `kmod-usb-serial-sierrawireless`, `kmod-usb-serial-wwan`, `kmod-usb-wdm`, `kmod-wwan` | **❌ 推荐剔除** | 4G/5G 蜂窝模组专用，随 modemmanager 整组剔除 |
| **NFS / CIFS 文件系统驱动** | 8 | `kmod-fs-cifs`, `kmod-fs-exportfs`, `kmod-fs-nfs`, `kmod-fs-nfs-common`, `kmod-fs-nfs-common-rpcsec`, `kmod-fs-nfs-v3`, `kmod-fs-nfs-v4`, `kmod-fs-nfsd` | **❌ 推荐剔除** | 随 NFS 与 CIFS 客户端套件整组剔除 |

---

## 五、反向补充建议与现代替代方案（严格不打包旧 Lua / 已有现代替代的插件）

### 5.1 确认打包进基底的现代纯 JS 补充套件（已全部实测零旧 Lua 依赖）

| 套件名称 | 包含软件包（合并） | 功能说明 | 入口位置 | 来源仓库 | 开源状态 | 决策 | 理由 |
|---|---|---|---|---|---|---|---|
| **官方纯 JS 文件管理器** | `luci-app-filemanager`, `luci-i18n-filemanager-zh-cn` | OpenWrt 25.12 官方原生纯 JS 文件管理器（~22 KB），支持浏览、在线编辑配置、上传、下载、改权限 | LuCI: `系统 → 文件管理器` | `openwrt/luci` (25.12) | ✅ 开源 (Apache-2.0) | **✅ 已打包** | 补齐删 `linkease` 后的网页文件管理空缺，替代老旧 Lua 版 `filetransfer` |
| **Watchcat 断网自愈** | `watchcat`, `luci-app-watchcat`, `luci-i18n-watchcat-zh-cn` | 定时 Ping 检测外网，断网超时自动重启 WAN 接口或整机重启 | LuCI: `服务 → Watchcat` | `openwrt/packages` + `luci` | ✅ 开源 (GPLv2) | **❌ 不打包（可选手动安装）** | 默认不预装；需要时从官方源 `apk add` 即可 |
| **uHTTPd Web 配置页** | `luci-app-uhttpd`, `luci-i18n-uhttpd-zh-cn` | 网页端修改管理后台端口、HTTPS 跳转、证书与并发 | LuCI: `服务 → uHTTPd` | `openwrt/luci` (25.12) | ✅ 开源 (Apache-2.0) | **✅ 已打包** | 纯 JS 界面，仅几 KB，改管理端口/证书非常方便 |
| **Bandix eBPF 流量监控** | `bandix`, `luci-app-bandix`, `luci-i18n-bandix-zh-cn` | 基于 eBPF 的零开销实时网速/历史流量统计与单机限速，现代纯 JS 界面 | LuCI: `网络 → 流量监控 (Bandix)` | `timsaya/openwrt-bandix` + `timsaya/luci-app-bandix` | ✅ 开源 (Apache-2.0) | **❌ 暂不打包（留给后续自建源）** | 基底不引入第三方源；后续通过自建签名 `apk` 源一键安装与追新 |
| **纯 JS 网页关机按钮** | `luci-app-poweroffdevice`, `luci-i18n-poweroffdevice-zh-cn` | 纯 JS + ubus 网页关机按钮（无旧 Lua，原版 LuCI 只有“重启”） | LuCI: `系统 → 关机` | `sirpdboy/luci-app-poweroffdevice` | ✅ 开源 (GPLv3) | **❌ 暂不打包（留给后续自建源）** | 基底不引入第三方源；后续通过自建签名 `apk` 源一键安装 |
| **SQM 智能流控** | `sqm-scripts`, `luci-app-sqm`, `luci-i18n-sqm-zh-cn` | 基于 CAKE/fq_codel 的防缓冲膨胀流控 | LuCI: `网络 → SQM QoS` | `openwrt/packages` + `luci` | ✅ 开源 (GPLv2) | **❌ 不打包** | 按决定不打包（需要时官方源随时 `apk add`） |
| **nlbwmon 带宽监控** | `nlbwmon`, `luci-app-nlbwmon`, `luci-i18n-nlbwmon-zh-cn` | OpenWrt 官方轻量局域网终端流量统计 | LuCI: `服务 → 带宽监控` | `openwrt/packages` + `luci` | ✅ 开源 (ISC/Apache-2.0) | **❌ 不打包** | 已被更现代的 `Bandix` 替代 |
| **多线负载均衡 / 策略路由** | `mwan3`+`luci-app-mwan3` / `pbr`+`luci-app-pbr` | 双宽带叠加故障转移 / 按源 IP 或域名走不同出口 | LuCI: `网络/服务` | `openwrt/packages` + `luci` | ✅ 开源 (GPLv2) | **❌ 不打包（按需后装）** | 单宽带用户不需要，需要时直接官方源 `apk add` |
| **IP 黑名单防火墙 (banIP)** | `banip`, `luci-app-banip`, `luci-i18n-banip-zh-cn` | 自动拉取恶意 IP 黑名单写入 nftables 拦截 | LuCI: `服务 → banIP` | `openwrt/packages` + `luci` | ✅ 开源 (GPLv3) | **❌ 不打包（按需后装）** | 属于安全增强业务，按需 `apk add` |
| **IPTV 组播转单播 (udpxy)** | `udpxy`, `luci-app-udpxy`, `luci-i18n-udpxy-zh-cn` | 将运营商 IPTV 组播流转为 HTTP 单播 | LuCI: `服务 → udpxy` | `openwrt/packages` + `luci` | ✅ 开源 (GPLv3) | **❌ 不打包（按需后装）** | 现代替代：**`rtp2httpd`**（支持组播/RTSP/FCC/快切），按需后装 |

### 5.2 iStore 商店常见“路由器基础小工具”：为何不打进基底 & 现代替代方案

以下插件普遍为**老旧 Lua CBI 实现**、**与原生 LuCI 功能重叠**，或属于**高频迭代的业务工具**，均不打包进固件基底；遇到对应需求时推荐直接采用右侧的**现代替代方案**：

| iStore 常见旧/第三方插件 | 原功能说明 | 不打包进基底原因 | 推荐现代替代方案 |
|---|---|---|---|
| `luci-app-poweroff` | 网页“关机”按钮 | 2020 年旧 Lua 插件 | SSH / 网页终端执行 `poweroff`；网页按钮后续通过自建源装纯 JS 版 **`luci-app-poweroffdevice`** |
| `luci-app-arpbind` | 静态 ARP IP/MAC 绑定 | Lean 老旧 Lua CBI 插件 | 原生 `网络 → DHCP/DNS → 静态地址分配` 满足 95% 场景；真需静态 ARP 可直接 `/etc/rc.local` 写 `ip neigh replace` |
| `luci-app-eqos` | 按单 IP 上下行限速 | 老旧 Lua + 传统 `tc` | 配套自定义源装 **`Bandix`** / **`Bandix Plus`**（eBPF + 纯 JS 现代限速）；或官方源按需装 **SQM (CAKE)** |
| `luci-app-rtbwmon` | 局域网实时流量监控 | 界面老旧、机制偏传统 | 配套自定义源装 **`Bandix`** / **`Bandix Plus`**（eBPF 零开销 + 现代 JS 实时曲线与历史统计） |
| `luci-app-socat` | IPv6→IPv4 / TCP/UDP 端口转发 | 社区多为旧 Lua 版 | 配套自定义源装纯 JS 版 **`luci-app-socat`**，或一站式 **`Lucky`**（STUN/端口转发/反代/DDNS/SSL） |
| `luci-app-ddns` / `ddns-go` | 动态域名更新 | 传统 DDNS 过时；`ddns-go` 更新频繁属业务层 | 配套自定义源装 **`ddns-go`** + **`luci-app-ddns-go`** 或 **`Lucky`** |
| `luci-app-autotimeset` | 可视化定时重启/开关网络 | 老旧 Lua 封装 | 配套自定义源装纯 JS 版 **`luci-app-taskplan`**（开机+定时任务中心），或原生 LuCI `计划任务 (crontab)` |
| `luci-app-wan-mac` | 修改 WAN 口 MAC 克隆 | 功能完全重复 | 原生 LuCI **`网络 → 接口 → 设备 → 配置 → MAC 地址`** 已内置 |
| `luci-app-ap-modem` | 访问桥接模式光猫后台 | 25.12 偶发失效且功能重复 | 原生 LuCI 在 WAN 物理口新建一个同网段静态 IP 别名接口（如 `192.168.1.2/24`）加入 WAN 防火墙区即可 |
| `luci-app-filetransfer` / `linkease` 文件管理 | 网页传文件/浏览目录 | 旧 Lua / 闭源后端 | 基底已内置官方纯 JS **`luci-app-filemanager`**，配套自定义源另提供增强纯 JS **`luci-app-footstrap-files`** 与 **OpenList2** |
| `luci-app-aria2` | HTTP / BT 离线下载 | 上游停更近 3 年，无 HTTP/2/3 | 轻量 HTTP 直链用 **OpenList2 内置 SimpleHttp**；多线程断点续传用 Docker 部署 **`Gopeed`** |
| 旧版 `luci-app-adguardhome` (Lua) | AdGuardHome 网页配置 | 2019 年老 Lua 架构 | 配套自定义源装官方 `adguardhome` + 自研纯 JS **`luci-app-adguardhome2`**（4 种 DNS 模式、内存防爆盘与全量 CLI 支持） |

---

## 六、最终打包镜像默认内置的 APK 软件源（实测自 `/etc/apk/`）

编译产出的精简镜像默认内置以下软件源配置、验签公钥与 `sysupgrade` 保留清单：

1. **`/etc/apk/repositories.d/distfeeds.list`**（OpenWrt 25.12.6 国内 CERNET 镜像 7 条 + 本仓库自签 `kmods` 源 1 条，共 8 条全部可用、零 404）：
   - `https://mirrors.cernet.edu.cn/openwrt/releases/25.12.6/targets/x86/64/packages/packages.adb`（目标核心包）
   - `https://mirrors.cernet.edu.cn/openwrt/releases/25.12.6/packages/x86_64/base/packages.adb`（基础组件）
   - `https://<owner>.github.io/istoreos-25.12-lite/kmods/6.12.112-1-<自编译vermagic>/packages.adb`（由本仓库 `CONFIG_ALL_KMODS=y` 编出并统一 EC 签名发布的配套全量内核模块源，首次开机由 `uci-defaults` 自动重写替换原 404 上游地址，网页端「系统 → 软件包」可直接在线安装任意冷门 `kmod-*`）
   - `https://mirrors.cernet.edu.cn/openwrt/releases/25.12.6/packages/x86_64/luci/packages.adb`（官方 LuCI 插件）
   - `https://mirrors.cernet.edu.cn/openwrt/releases/25.12.6/packages/x86_64/packages/packages.adb`（官方软件仓库）
   - `https://mirrors.cernet.edu.cn/openwrt/releases/25.12.6/packages/x86_64/routing/packages.adb`（路由协议包）
   - `https://mirrors.cernet.edu.cn/openwrt/releases/25.12.6/packages/x86_64/telephony/packages.adb`（通信包）
   - `https://mirrors.cernet.edu.cn/openwrt/releases/25.12.6/packages/x86_64/video/packages.adb`（多媒体包）
2. **`/etc/apk/repositories.d/compat.list`**（iStoreOS 兼容源，1 条）：
   - `https://istore.istoreos.com/repo-apk/all/compat/packages.adb`
3. **`/etc/apk/repositories.d/customfeeds.list`**（开箱预置配套统一签名源，1 条）：
   - `https://<owner>.github.io/openwrt-25.12-feed/x86_64/packages.adb`（已做 `2` 后缀零重名避让，无需 `@tag` 即可在网页与命令行直接搜索、安装与更新）
4. **内置验签公钥 (`/etc/apk/keys/`)**：`openwrt-25.12.pem`、`istore.pem`、`public-key.pem`、`custom-25.12-feed.pem`（同时验签本仓库 `kmods` 源与配套 `openwrt-25.12-feed` 自定义源，并已写入 `/lib/upgrade/keep.d/istoreos-25.12-lite` 在 `sysupgrade` 时自动保留）。
5. **iStore 商店独立源（仅在 `is-opkg` 运行时临时加载，不写入系统 `/etc/apk/repositories.d/`）**：`https://istore.istoreos.com/repo-apk/{x86_64/nas, all/nas_luci, all/store, all/meta}/packages.adb`。
