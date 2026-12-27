# OpenWrt / iStoreOS 25.12 (`apk`) 生态优秀软件梳理与安装方案

**说明**：基于 OpenWrt `25.12.6` 官方软件源实测版本号，梳理软路由与轻存储场景下较有代表性的开源软件。所有软件均拆分为 **核心程序 (Core)** 与 **管理界面 (LuCI / WebUI)** 两个维度，按官方源支持现状扁平分组，并在文末补充原生 `apk` / Docker 选型与配套统一签名 `apk` 软件源方案。

---

## 一、官方源核心与纯 JS LuCI 均完善（直接 `apk add` 即可）

| 软件 | 核心包（25.12.6 官方实测版本） | LuCI 界面包 | 界面形态 | 备注 |
|---|---|---|---|---|
| **Transmission** | `transmission-daemon` (`4.1.3-r1`) | `luci-app-transmission` + `transmission-web` | 纯 JS + 独立 WebUI | 原生 C 守护进程，内存极轻、直写硬盘，体验优于 Docker |
| **FRP** | `frpc` / `frps` (`0.66.0-r2`) | `luci-app-frpc` / `luci-app-frps` | 纯 JS | 完整支持新版 TOML 配置（注：官方核心略落后于上游 `0.72.x`，日常够用且与官方 LuCI 对齐） |
| **SQM 流控** | `sqm-scripts` (`1.7.2-r1`) | `luci-app-sqm` | 纯 JS | 配合内核 CAKE 队列防缓冲膨胀 |
| **Watchcat** | `watchcat` (`1-r25`) | `luci-app-watchcat` | 纯 JS | 断网自动重连 WAN 或重启设备 |
| **banIP** | `banip` (`1.9.2-r6`) | `luci-app-banip` | 纯 JS | 原生对接 fw4/nftables 拦截恶意 IP |
| **mwan3** | `mwan3` (`2.12.0-r3`) | `luci-app-mwan3` | 纯 JS | 多宽带负载均衡与故障转移 |
| **PBR** | `pbr` (`1.2.4-r4`) | `luci-app-pbr` | 纯 JS | 按源 IP / 域名 / 接口策略路由 |
| **NUT (UPS)** | `nut` (`2.8.4-r1`) | `luci-app-nut` | 纯 JS | 接 USB UPS 实现断电自动安全关机 |
| **ACME / NATMap / LibreSpeed / ksmbd** | `acme-acmesh` / `natmap` / `librespeed-go` / `ksmbd-server` | `luci-app-acme` / `luci-app-natmap` / `luci-app-librespeed` / `luci-app-ksmbd` | 纯 JS | OpenWrt 25.12 官方源新增或完善的一批纯 JS 实用件，按需直接 `apk add` |
| **文件管理器 / uHTTPd** | 系统内置 | `luci-app-filemanager` / `luci-app-uhttpd` | 纯 JS | 已打进精简基底 |

---

## 二、官方源核心活跃，但官方 LuCI 简陋或滞后

部分软件的官方 25.12 核心紧跟上游，但 `openwrt/luci` 中的界面包长期停留在早期快照（仅随主库翻译提交递增 `26.xxx` CalVer 版本号）或功能较基础：

| 软件 | 核心包（25.12.6 官方实测版本） | 官方 LuCI 现状 | 推荐替代界面 / 方案 |
|---|---|---|---|
| **AdGuard Home** | `adguardhome` (`1.0.3-r1`) | `luci-app-adguardhome` 功能较基础，缺灵活 DNS 接管、YAML 校验与防爆盘机制 | 核心用官方源；配套自定义源提供自研零冲突纯 JS 版 **`luci-app-adguardhome2`**（`2` 后缀避开官方 `26.xxx` 重名覆盖；支持 4 种 fw4/IPv6 DNS 接管且统一以 `5553` 作为备用/上游端口、RAM 内存防爆盘与无重启回写、`rsync` 可选降级、查询日志空间保护、计划任务截短、全量 CLI、Go 调优与 procd 沙箱、带 `--check-config` 校验的 YAML 编辑器与双日志） |
| **Cloudflared** | `cloudflared` (`2026.12.2-r1`) | `luci-app-cloudflared` (`1.2-r1`) 较简陋，仅能填单 Token，无状态/日志/协议与本地 YAML 编辑 | 核心直接用官方源；配套自定义源提供自研零冲突纯 JS 版 **`luci-app-cloudflared2`**（`2` 后缀避重名，完整覆盖 `cloudflared tunnel` 全部 CLI 参数、在线 YAML 编辑器与实时日志） |
| **Tailscale** | `tailscale` (`1.106.4-r2`) | `luci-app-tailscale-community` 在 `openwrt-25.12` 中代码停留在早期快照（仅翻译滚动更新 `26.xxx`），缺失上游 `v4.x` 的 `tailscale-settings` 开机重放、`dns_mode` 及 Exit Node 防火墙修复（`openwrt/luci#9529`） | 核心直接用官方源（安全更新持续同步；仅极小闪存才需 UPX 版 `GuNanOvO/openwrt-tailscale`）；界面推荐配套自定义源基于 `Tokisaki-Galaxy` 上游最新 `v4.x` 构建的 **`luci-app-tailscale`**（去掉 `-community` 后缀即天然避开官方滞后的 `luci-app-tailscale-community` 覆盖） |
| **SmartDNS** | `smartdns` (`48.5-r1`) | `luci-app-smartdns` (`1.2023.42-r1`) 界面多年停留在 2023 年快照，且官方源未打包 `smartdns-ui` 插件 | 核心直接用官方源；界面推荐配套自定义源基于 `pymumu/luci-app-smartdns` 上游最新纯 JS `48.5` 构建的 **`luci-app-smartdns2`**，并可按需搭配本源提取的 **`smartdns-ui`** 解锁独立现代 Web 面板 |

---

## 三、官方源全套都有，但核心版本滞后

| 软件 | 官方源版本 (25.12.6) | 现状说明 | 推荐方案 |
|---|---|---|---|
| **OpenList** | `openlist` (`4.2.7-r2`) + `luci-app-openlist`（纯 JS） | 上游迭代快（已 `v4.2.10+`），官方源核心常滞后数个小版本；自带多网盘 WebDAV 服务（`/dav`）与现代 WebUI (`:5244`) | 日常够用可直接官方源 `apk add`；如需追上游最新版，推荐配套自定义源收录的 **`sbwml/luci-app-openlist2`**（`openlist2` 避开与官方重名，提供 25.12 原生 `.apk`） |

---

## 四、官方源仅有核心，无官方 LuCI（附第三方纯 JS LuCI 与自研方案）

即使软件自带独立 WebUI，在路由器上也最好有一个轻量纯 JS LuCI 用来控制**开机自启、监听地址/端口、全部 CLI 参数与一键跳转链接**，做到在网页装完直接可用、无需 SSH 改配置。

| 软件 | 官方核心版本 (25.12.6) | 自带 WebUI | 第三方 / 自研纯 JS LuCI 现状 | 推荐方案 |
|---|---|---|---|---|
| **ZeroTier** | `zerotier` (`1.16.2-r2`) | 无 | ✅ 纯 JS：`rabbitrogi/luci-app-zerotier`（适配 24.10 / 25.12） | 官方源核心 + 配套源 `luci-app-zerotier`（新部署更推荐官方 `tailscale` 核心 + 配套源 **`luci-app-tailscale`**） |
| **Socat** | `socat` (`1.8.1.3-r1`) | 无 | ✅ 纯 JS + procd：`sbwml/openwrt_pkgs` (`luci-app-socat`) | 简单端口转发用官方 `socat` + 配套源 `luci-app-socat`；一站式转发/反代/DDNS/SSL 用 **`Lucky`** |
| **CrowdSec** | `crowdsec` (`1.6.2-r2`) | 无（有官方云控制台） | ✅ 官方 25.12 已提供纯 JS **`luci-app-crowdsec-firewall-bouncer`**（管理 Bouncer） | 直接使用官方 `crowdsec` + `crowdsec-firewall-bouncer` + `luci-app-crowdsec-firewall-bouncer` 配合官方云控制台 |
| **Syncthing** | `syncthing` (`2.2.0-r1`) | ✅ 自带现代 WebUI (`:8384`) | ✅ 配套源已提供自研纯 JS **`luci-app-syncthing`** | 原生运行优于 Docker；完整覆盖 `syncthing serve` 全部 CLI 参数、Go 调优、实时日志与一键打开 WebUI |
| **Rclone** | `rclone` (`1.75.2-r2`) | ✅ 官方新内嵌现代中文前端 `rclone-web`（`rclone gui`） | ✅ 配套源已提供自研纯 JS **`luci-app-rclone`** | 原生直连 `/dev/fuse` 远优于 Docker；默认直接调用官方 `rclone` 内置中文 `rclone-web` 前端（零额外 WebUI 包），同时支持切换 `rclone rcd`、完整 CLI 参数、在线编辑 `rclone.conf` 与双日志 |
| **Nginx** | `nginx-ssl` (`1.30.7-r1`) | 无 | ❌ 不建议装在 uHTTPd 固件上 | uHTTPd 固件强装系统 Nginx 易与 80/443 端口冲突（如依赖系统 Nginx 的 `luci-app-webdav` 会启动失败）；反代交给 **`Lucky`** 或 Docker 里的 OpenResty/Caddy，WebDAV 交给 **`OpenList2`** |
| **Xray / sing-box** | `xray-core` (`26.11.9-r2`), `sing-box` (`1.13.21-r2`) | 无 | 由各代理插件项目单独提供 | 核心直接用官方源即可，避免重复打包 |

---

## 五、官方源核心与 LuCI 均缺失的社区现代原生软件（同作者归类）

| 软件 | 定位与特点 | 界面形态 | 源码仓库 |
|---|---|---|---|
| **Bandix** | 基于 eBPF 的单网口局域网终端实时网速、历史曲线、单机限速与配额（替代 `rtbwmon`/`eqos`/`nlbwmon`） | ✅ 纯 JS | `timsaya/openwrt-bandix` + `timsaya/luci-app-bandix` |
| **Bandix Plus** | 基于 eBPF 的多网口/VLAN/PPPoE/隧道流量监控、IPv4/IPv6 区分与定时限速（作者多网口主力演进版） | ✅ 纯 JS | `timsaya/openwrt-bandix-plus` + `timsaya/luci-app-bandix-plus` |
| **OpenList2** | 紧跟上游最新版的多网盘聚合挂载 + 内置 WebDAV | ✅ 纯 JS + 独立 WebUI | `sbwml/luci-app-openlist2` |
| **MosDNS** | 现代可编程插件式 DNS 转发引擎（GeoIP/GeoSite 复用官方 25.12 源） | ✅ 现代 LuCI | `sbwml/luci-app-mosdns` |
| **AirConnect** | 将局域网 UPnP/DLNA/Chromecast 音箱桥接为 Apple AirPlay 音箱 | ✅ 纯 JS | `sbwml/luci-app-airconnect` |
| **AutoReboot / vlmcsd / NetSpeedTest** | 轻量定时重启、局域网 KMS 服务端、内/外网测速 (`iperf3` + Ookla Speedtest) | ✅ 纯 JS | `sbwml/openwrt_pkgs` |
| **DDNS-GO** | 专注、轻量的现代 Go 动态域名客户端（支持 IPv6 及国内外主流 DNS 商） | ✅ 纯 JS + 独立 WebUI | `jeessy2/ddns-go` + `sirpdboy/luci-app-ddns-go` |
| **PoweroffDevice** | 在 LuCI“系统”菜单补齐安全关机按钮（替代 2020 年旧 Lua `luci-app-poweroff`） | ✅ 纯 JS + ubus | `sirpdboy/luci-app-poweroffdevice` |
| **TimeControl** | 基于 nftables (fw4) 的按设备定时上网管控 | ✅ 纯 JS | `sirpdboy/luci-app-timecontrol` |
| **TaskPlan** | 开机任务 + 定时任务管理中心（定时重启、断网重连、自定义脚本与执行日志，替代老旧 `autotimeset`） | ✅ 纯 JS | `sirpdboy/luci-app-taskplan` |
| **Watchdog** | 轻量路由安全登录看门狗（监控 LuCI / SSH 密码爆破并联动 fw4 自动拉黑 IP） | ✅ 纯 JS | `sirpdboy/luci-app-watchdog` |
| **Lucky v3** | 全能 Go 单文件网络工具：DDNS + 反向代理 + 自动 ACME 证书 + IPv6→IPv4 转发 + STUN + WOL | 独立现代 WebUI + LuCI 壳 | `gdy666/lucky` + `gdy666/luci-app-lucky` |
| **rtp2httpd** | 高性能 C 语言 IPTV 组播 / RTSP / FCC / 快切转 HTTP（替代 `udpxy`/`msd_lite`） | ✅ 纯 JS | `stackia/rtp2httpd` |
| **EasyTier** | Rust 编写的去中心化 P2P 异地组网，国内直连打洞表现优秀 | 社区 LuCI + 控制台 | `EasyTier/luci-app-easytier` |
| **Footstrap Files** | 现代化网页文件管理器（拖拽上传、代码高亮查找替换、十六进制编辑，仅依赖 `cgi-io`） | ✅ 纯 JS | `VizzleTF/luci-app-footstrap-files` |
| **现代 ucode 主题集** | `Aurora`（Tailwind v4 + `Ctrl+K` 面板）、`Shadcn`（`shadcn/ui` 极简风）、`Outline`（ChatGPT 风格）、`Vantage`（现代仪表盘）、`Proton2025`（现代双色）、`Material3`（Material Design 3）、`Fluent`（微软 Fluent 2）、`UniWrt`（UniFi OS 风）、`Graphite`（工业灰 6 色盘）、`Aether`（动态侧栏）；官方源已原生收录 `luci-theme-footstrap` / `luci-theme-material` | ✅ ucode + 纯 JS | `eamonxg` / `tickcount` / `anothaDev` / `ChesterGoodiny` / `michioxd` / `LazuliKao` / `ox1d3x3` / `Zakkaus` / `mindwolf80` |

---

## 六、原生 `apk` 与 Docker (Compose) 的部署选型建议

- **优先原生二进制 + LuCI/WebUI（不建议 Docker）**：
  - **强依赖宿主机网络/内核的**：`AdGuard Home`、`Tailscale`、`ZeroTier`、`EasyTier`、`Cloudflared`、`frpc`、`Lucky`、`DDNS-GO`、`Bandix`/`Bandix Plus`、`SmartDNS`、`SQM`、`Watchcat`、`banIP`、`rtp2httpd`、`NUT`、`TimeControl`、`Watchdog`（既减少虚拟网桥开销，也能在 Docker 异常时保住路由器网络与远程救命入口）。
  - **单二进制极轻且直连本地磁盘/FUSE 的**：`OpenList2`、`Transmission`、`Rclone`、`Syncthing`（空载内存仅数 MB~数十 MB，省去 Docker 卷映射、UID 权限与 FUSE 挂载传播的麻烦）。
- **优先 Docker (Compose)（不建议装进 OpenWrt 系统）**：
  - **重型依赖/多服务/数据库类**：`Jellyfin`、`Immich`、`PhotoPrism`、`Home Assistant`、`Nextcloud`、`Vaultwarden`、`UptimeKuma`、`Navidrome`、`Cloudreve`。
  - **官方源缺失或版本老旧、与路由网络栈无关的独立应用**：`Gopeed`、`qBittorrent 5.x`、`Sun-Panel`、`HomeBox`、`1Panel`、`OpenResty`、`Debian` 开发容器与各类 AI CLI。

---

## 七、配套统一签名 `apk` 软件源（已预置进精简基底，开箱即用）

为避免在路由器里配置零散第三方源或手动去 GitHub Releases 下载上传 `.apk`，已将上述「官方源缺失 / 滞后 / LuCI 简陋」的现代纯 JS 套件与最新预编译核心整合为一个**统一 EC 公钥签名的 OpenWrt 25.12 (`x86_64`) `apk` 软件源**，并在 `istoreos-25.12-lite` 固件编译时连同配套 `kmods` 签名源一并开箱预置：

- **源仓库**：[`https://github.com/purainity/openwrt-25.12-feed`](https://github.com/purainity/openwrt-25.12-feed)
- **GitHub Pages 源首页**：[`https://purainity.github.io/openwrt-25.12-feed/`](https://purainity.github.io/openwrt-25.12-feed/)
- **索引地址**：`https://purainity.github.io/openwrt-25.12-feed/x86_64/packages.adb`
- **验签公钥**：`https://purainity.github.io/openwrt-25.12-feed/keys/feed.pub.pem`

### 零重名与全量 CLI 设计

- 与 OpenWrt 25.12 官方源重名的增强或上游追新包统一采用 **`2` 后缀**（`luci-app-adguardhome2`、`luci-app-cloudflared2`、`luci-app-smartdns2`、`openlist2`；`luci-app-tailscale` 因官方源仅含 `luci-app-tailscale-community`，去掉 `-community` 即天然零冲突），并剔除官方源已自带的 `v2ray-geoip` / `v2ray-geosite`；全源零重名冲突，无需 `@tag` 即可在 LuCI「系统 → 软件包」直接搜索、安装与更新。
- 自研维护的 4 个核心 LuCI（`luci-app-adguardhome2`、`luci-app-cloudflared2`、`luci-app-syncthing`、`luci-app-rclone`）统一采用 OpenWrt 原生顶置状态卡片与主题自适应样式，完整暴露 CLI 参数与 `extra_args`。

### 在其他 OpenWrt / iStoreOS 25.12 (`x86_64`) 固件上手动启用

```sh
# 1. 下载并安装签名公钥（严格验签，无需 --allow-untrusted）
mkdir -p /etc/apk/keys /etc/apk/repositories.d
wget -O /etc/apk/keys/custom-25.12-feed.pem \
  https://purainity.github.io/openwrt-25.12-feed/keys/feed.pub.pem

# 2. 添加软件源（零重名冲突，无需 @tag）
cat >/etc/apk/repositories.d/customfeeds.list <<'EOF'
https://purainity.github.io/openwrt-25.12-feed/x86_64/packages.adb
EOF

# 3. 更新索引并按需安装
apk update
apk add luci-app-adguardhome2 luci-i18n-adguardhome2-zh-cn
apk add luci-app-cloudflared2 luci-i18n-cloudflared2-zh-cn
apk add luci-app-syncthing luci-i18n-syncthing-zh-cn
apk add luci-app-rclone luci-i18n-rclone-zh-cn
apk add luci-app-tailscale luci-i18n-tailscale-zh-cn
apk add smartdns-ui luci-app-smartdns2 luci-i18n-smartdns2-zh-cn
apk add bandix luci-app-bandix luci-i18n-bandix-zh-cn
apk add bandix-plus luci-app-bandix-plus luci-i18n-bandix-plus-zh-cn
apk add openlist2 luci-app-openlist2 luci-i18n-openlist2-zh-cn
apk add lucky luci-app-lucky luci-i18n-lucky-zh-cn
apk add ddns-go luci-app-ddns-go luci-i18n-ddns-go-zh-cn
```

**维护方式说明**：该源通过 GitHub Actions 定时运行 OpenWrt `25.12.x` x86_64 SDK（无需编内核，1~2 分钟出包）与上游 Release 同步脚本，所有 `.apk` 与 `packages.adb` 均在 CI 中以统一 EC 私钥签名并校验通过后自动发布到 GitHub Pages。配套 `istoreos-25.12-lite` 固件同时将编译产出的全量 `kmod-*` 签名发布至独立 GitHub Pages，开箱即可在网页「系统 → 软件包」无障碍安装任意应用与内核模块。
