# OpenWrt / iStoreOS 25.12 (`apk`) 生态优秀软件梳理与安装方案

**说明**：基于 OpenWrt `25.12.6` 官方软件源实测版本号，梳理软路由与轻存储场景下较有代表性的开源软件。所有软件均拆分为 **核心程序 (Core)** 与 **管理界面 (LuCI / WebUI)** 两个维度，按官方源支持现状扁平分组，并在文末补充原生 `apk` / Docker 选型与 `apk` 源维护建议。

---

## 一、官方源核心与纯 JS LuCI 均完善（直接 `apk add` 即可）

| 软件 | 核心包（25.12.6 官方实测版本） | LuCI 界面包 | 界面形态 | 备注 |
|---|---|---|---|---|
| **Tailscale** | `tailscale` (`1.106.4-r1`) | `luci-app-tailscale-community` | 纯 JS + ucode | 官方 25.12 分支持续同步上游安全更新（仅落后几天）；除非闪存吃紧需 UPX 压缩版（`GuNanOvO/openwrt-tailscale`），否则直接用官方源即可 |
| **Transmission** | `transmission-daemon` (`4.1.3-r1`) | `luci-app-transmission` + `transmission-web` | 纯 JS + 独立 WebUI | 原生 C 守护进程，内存极轻、直写硬盘，体验优于 Docker |
| **FRP** | `frpc` / `frps` (`0.66.0-r1`) | `luci-app-frpc` / `luci-app-frps` | 纯 JS | 完整支持新版 TOML 配置 |
| **SQM 流控** | `sqm-scripts` (`1.7.2-r1`) | `luci-app-sqm` | 纯 JS | 配合内核 CAKE 队列防缓冲膨胀 |
| **Watchcat** | `watchcat` (`1-r25`) | `luci-app-watchcat` | 纯 JS | 断网自动重连 WAN 或重启设备 |
| **banIP** | `banip` (`1.9.2-r6`) | `luci-app-banip` | 纯 JS | 原生对接 fw4/nftables 拦截恶意 IP |
| **mwan3** | `mwan3` (`2.12.0-r3`) | `luci-app-mwan3` | 纯 JS | 多宽带负载均衡与故障转移 |
| **PBR** | `pbr` (`1.2.2-r20`) | `luci-app-pbr` | 纯 JS | 按源 IP / 域名 / 接口策略路由 |
| **NUT (UPS)** | `nut` (`2.8.4-r1`) | `luci-app-nut` | 纯 JS | 接 USB UPS 实现断电自动安全关机 |
| **文件管理器 / uHTTPd** | 系统内置 | `luci-app-filemanager` / `luci-app-uhttpd` | 纯 JS | 已打进精简基底 |

---

## 二、官方源核心活跃，但官方 LuCI 简陋或滞后

| 软件 | 核心包（25.12.6 官方实测版本） | 官方 LuCI 现状 | 推荐替代界面 / 方案 |
|---|---|---|---|
| **AdGuard Home** | `adguardhome` (`1.0.1-r1`) | `luci-app-adguardhome` 功能较基础，缺灵活 DNS 接管与防爆盘机制 | **`terrytyc/luci-app-adguardhome`**（带签名 25.12 `apk` 源，纯 JS + ucode）：支持 3 种 DNS 模式、YAML 高亮编辑、**`data` 放内存运行并定时无重启回写** |
| **Cloudflared** | `cloudflared` (`2026.12.0-r1`) | `luci-app-cloudflared` (`1.2-r1`) 较简陋，仅能填单 Token，无状态/日志/协议与本地 YAML 编辑 | 核心直接用官方源；配套自定义源提供零冲突纯 JS 重写版 `luci-app-cloudflared@custom`（不覆盖官方 `/etc/config/cloudflared` 和 `/etc/init.d/cloudflared`，补齐实时状态、版本、全参数、在线 YAML 编辑器与实时日志） |
| **SmartDNS** | `smartdns` (`48.5-r1`) | `luci-app-smartdns` (`1.2023.42-r1`) 界面多年未跟进新版本参数 | 核心很新；如需完整新特性建议直接编辑配置文件或关注上游 `pymumu/luci-app-smartdns` 25.12 适配 |

---

## 三、官方源全套都有，但核心版本滞后

| 软件 | 官方源版本 (25.12.6) | 现状说明 | 推荐方案 |
|---|---|---|---|
| **OpenList** | `openlist` (`4.2.7-r1`) + `luci-app-openlist`（纯 JS） | 上游迭代快（已 `v4.2.10+`），官方源核心常滞后数个小版本；官方 LuCI 仅做基础启停与端口配置（主要配置在 OpenList 自带 WebUI `:5244`） | 日常够用可直接官方源 `apk add`；如需追上游最新版，可用 **`sbwml/luci-app-openlist2`**（提供 25.12 `.apk`）或自建 `apk` 源直拉 `OpenListTeam/OpenList` 官方 `linux-amd64` 二进制 |

---

## 四、官方源仅有核心，无官方 LuCI（附现成第三方纯 JS LuCI 调研）

即使软件自带独立 WebUI，在路由器上也最好有一个轻量纯 JS LuCI 用来控制**开机自启、监听地址/端口、数据目录与一键跳转链接**，做到在网页装完直接可用、无需 SSH 改配置。

| 软件 | 官方核心版本 (25.12.6) | 自带 WebUI | 现成第三方 LuCI 调研结果 | 推荐方案 |
|---|---|---|---|---|
| **ZeroTier** | `zerotier` (`1.16.2-r2`) | 无 | ✅ 有纯 JS 版：**`rabbitrogi/luci-app-zerotier`**（明确适配 OpenWrt 24.10 / 25.12） | 官方源核心 + `rabbitrogi/luci-app-zerotier`（新部署更推荐官方全套的 **Tailscale**） |
| **Socat** | `socat` (`1.8.1.3-r1`) | 无 | ✅ 有纯 JS 版：**`sbwml/openwrt_pkgs` (`luci-app-socat`)** / `Lienol/openwrt-package`（2026 年 3 月已用纯 JS + procd 重写并支持 25.12） | 简单端口转发用官方 `socat` + `sbwml` 纯 JS LuCI；如需转发 + 反代 + DDNS + SSL 一站式管理直接用 **`Lucky`** |
| **CrowdSec** | `crowdsec` (`1.6.2-r1`) | 无（有官方云控制台） | ⚠️ `gkerma/luci-app-crowdsec-dashboard` 硬依赖第三方 `luci-app-secubox` 框架，暂无通用独立纯 JS LuCI | 适合直接使用官方 `crowdsec` + `crowdsec-firewall-bouncer` 配合官方云控制台 |
| **Syncthing** | `syncthing` (`2.1.7-r1`) | ✅ 自带现代 WebUI (`:8384`) | ❌ 暂无活跃第三方纯 JS 版（`Potat0000/luci-app-syncthing` 为 2020 年旧 Lua） | 原生运行优于 Docker（无挂载权限问题）；配套自定义源已提供自维护纯 JS `luci-app-syncthing@custom`，对接官方核心实现开机自启、监听地址/目录配置与一键打开 WebUI |
| **Rclone** | `rclone` (`1.75.2-r1`) + `rclone-webui-react` (`2.0.5`) | ✅ `rclone rcd` 可启 WebUI | ❌ 暂无活跃第三方纯 JS 版（`elonh/Rclone-OpenWrt` 为旧 Lua） | 原生直连 `/dev/fuse` 远优于 Docker；配套自定义源已提供自维护纯 JS `luci-app-rclone@custom`，对接官方 `rclone-config` 实现 `rcd` 启停、监听/账密配置与一键打开 WebUI |
| **Nginx** | `nginx-ssl` (`1.30.7-r1`) | 无 | ❌ 无推荐 LuCI | 不建议用 Nginx 替换路由器后台 uHTTPd（跨大版本升级易失联）；反代交给 **`Lucky`** 或 Docker 里的 OpenResty/Caddy |
| **Xray / sing-box** | `xray-core` (`26.11.9-r1`), `sing-box` (`1.13.21-r1`) | 无 | 由各代理插件项目单独提供（如 PassWall2 / HomeProxy / Nikki） | 核心直接用官方源即可，避免重复打包 |

---

## 五、官方源核心与 LuCI 均缺失的社区现代原生软件

| 软件 | 定位与特点 | 界面形态 | 源码仓库 |
|---|---|---|---|
| **Bandix** | 基于 eBPF 的低开销局域网终端实时网速、历史曲线、单机限速与配额（替代 `rtbwmon`/`eqos`/`nlbwmon`） | ✅ 纯 JS | `timsaya/openwrt-bandix` + `timsaya/luci-app-bandix` |
| **Lucky** | 全能 Go 单文件网络工具：DDNS + 反向代理 + 自动 ACME 证书 + IPv6→IPv4 转发 + STUN + WOL | 独立现代 WebUI + LuCI 启停壳 | `gdy666/lucky` |
| **DDNS-GO** | 专注、轻量的现代 Go 动态域名客户端（支持 IPv6 及国内外主流 DNS 商） | ✅ 纯 JS + 独立现代 WebUI | `jeessy2/ddns-go` |
| **rtp2httpd** | 高性能 C 语言 IPTV 组播 / RTSP / FCC / 快切转 HTTP（替代 `udpxy`/`msd_lite`） | ✅ 纯 JS | `stackia/rtp2httpd` |
| **PoweroffDevice** | 在 LuCI“系统”菜单补齐安全关机按钮（替代 2020 年旧 Lua `luci-app-poweroff`） | ✅ 纯 JS + ubus | `sirpdboy/luci-app-poweroffdevice` |
| **EasyTier** | Rust 编写的去中心化 P2P 异地组网，国内直连打洞表现优秀 | 社区 LuCI + 自带控制台 | `EasyTier/luci-app-easytier`（Release 的 `SNAPSHOT` 包即 25.12 `.apk`） |
| **MosDNS** | 现代可编程插件式 DNS 转发引擎 | 社区 LuCI | `sbwml/luci-app-mosdns`（Release 提供原生 `openwrt-25.12` `.apk`） |
| **Mihomo (Nikki)** | 现代规则代理核心与 LuCI | 社区纯 JS LuCI | 项目独立 25.12 签名 `apk` 源 |

---

## 六、原生 `apk` 与 Docker (Compose) 的部署选型建议

- **优先原生二进制 + LuCI/WebUI（不建议 Docker）**：
  - **强依赖宿主机网络/内核的**：`AdGuard Home`、`Tailscale`、`ZeroTier`、`EasyTier`、`Cloudflared`、`frpc`、`Lucky`、`DDNS-GO`、`Bandix`、`SmartDNS`、`SQM`、`Watchcat`、`banIP`、`rtp2httpd`、`NUT`（既减少虚拟网桥开销，也能在 Docker 异常时保住路由器网络与远程救命入口）。
  - **单二进制极轻且直连本地磁盘/FUSE 的**：`OpenList`、`Transmission`、`Rclone`、`Syncthing`（空载内存仅数 MB~数十 MB，省去 Docker 卷映射、UID 权限与 FUSE 挂载传播的麻烦）。
- **优先 Docker (Compose)（不建议装进 OpenWrt 系统）**：
  - **重型依赖/多服务/数据库类**：`Jellyfin`、`Immich`、`PhotoPrism`、`Home Assistant`、`Nextcloud`、`Vaultwarden`、`UptimeKuma`、`Navidrome`、`Cloudreve`。
  - **官方源缺失或版本老旧、与路由网络栈无关的独立应用**：`Gopeed`、`qBittorrent 5.x`、`Sun-Panel`、`HomeBox`、`1Panel`、`OpenResty`、`Debian` 开发容器与各类 AI CLI。

---

## 七、配套统一签名 `apk` 软件源（一站式安装）

为避免在路由器里配置七八个零散第三方源或手动去 GitHub Releases 下载上传 `.apk`，已将上述「官方源缺失 / 滞后 / LuCI 简陋」的现代纯 JS 套件与最新预编译核心整合为一个**统一 EC 公钥签名的 OpenWrt 25.12 (`x86_64`) `apk` 软件源**：

- **源仓库**：[`https://github.com/purainity/openwrt-25.12-feed`](https://github.com/purainity/openwrt-25.12-feed)
- **GitHub Pages 源首页**：[`https://purainity.github.io/openwrt-25.12-feed/`](https://purainity.github.io/openwrt-25.12-feed/)
- **索引地址**：`https://purainity.github.io/openwrt-25.12-feed/x86_64/packages.adb`
- **验签公钥**：`https://purainity.github.io/openwrt-25.12-feed/keys/feed.pub.pem`

### 收录内容（全部重新统一签名，支持标准 `apk` 验签与 `@custom` 锁定）

1. **上游同步的 25.12 原生预编译 `.apk`**：
   - `luci-app-adguardhome`（`terrytyc` 纯 JS + ucode + 内存防爆盘）
   - `bandix` + `luci-app-bandix`（eBPF 实时网速与限速）
   - `openlist2` + `luci-app-openlist2`（紧跟上游最新版）
   - `mosdns` + `luci-app-mosdns`（含 `geo2txt` / `v2ray-geoip` / `v2ray-geosite`）
   - `easytier` + `luci-app-easytier`
   - `rtp2httpd` + `luci-app-rtp2httpd`
2. **基于 OpenWrt 25.12 SDK 自动构建的纯 JS LuCI 与最新官方二进制封装**：
   - **自维护零冲突纯 JS LuCI**（100% 对接官方源核心，不覆盖官方配置与 init 脚本）：`luci-app-cloudflared`、`luci-app-syncthing`、`luci-app-rclone`（均附完整简体中文包）
   - **社区现代纯 JS LuCI**：`luci-app-poweroffdevice`、`luci-app-zerotier`、`luci-app-socat`
   - **最新核心 + 纯 JS LuCI**：`lucky`（v3）+ `luci-app-lucky`、`ddns-go`（官方最新预编译二进制封装）+ `luci-app-ddns-go`

### 在 OpenWrt / iStoreOS 25.12 (`x86_64`) 上启用

```sh
# 1. 下载并安装签名公钥（严格验签，无需 --allow-untrusted）
wget -O /etc/apk/keys/custom-25.12-feed.pem \
  https://purainity.github.io/openwrt-25.12-feed/keys/feed.pub.pem

# 2. 添加 @custom 软件源（与官方源同名时可通过 @custom 显式锁定）
cat >/etc/apk/repositories.d/customfeeds.list <<'EOF'
@custom https://purainity.github.io/openwrt-25.12-feed/x86_64/packages.adb
EOF

# 3. 更新索引
apk update
```

### 按需安装示例

```sh
# 官方核心 + 配套自定义源纯 JS 界面（同名包加 @custom 锁定，避免被官方旧/简陋版覆盖）
apk add adguardhome luci-app-adguardhome@custom luci-i18n-adguardhome-zh-cn@custom
apk add cloudflared luci-app-cloudflared@custom luci-i18n-cloudflared-zh-cn@custom
apk add syncthing luci-app-syncthing@custom luci-i18n-syncthing-zh-cn@custom
apk add rclone rclone-config rclone-webui-react luci-app-rclone@custom luci-i18n-rclone-zh-cn@custom
apk add zerotier luci-app-zerotier@custom luci-i18n-zerotier-zh-cn@custom
apk add socat luci-app-socat@custom luci-i18n-socat-zh-cn@custom

# 配套自定义源完整套件（核心 + 纯 JS LuCI + 中文）
apk add luci-app-poweroffdevice@custom luci-i18n-poweroffdevice-zh-cn@custom
apk add bandix@custom luci-app-bandix@custom luci-i18n-bandix-zh-cn@custom
apk add openlist2@custom luci-app-openlist2@custom luci-i18n-openlist2-zh-cn@custom
apk add lucky@custom luci-app-lucky@custom luci-i18n-lucky-zh-cn@custom
apk add ddns-go@custom luci-app-ddns-go@custom luci-i18n-ddns-go-zh-cn@custom
apk add mosdns@custom luci-app-mosdns@custom luci-i18n-mosdns-zh-cn@custom
apk add easytier@custom luci-app-easytier@custom luci-i18n-easytier-zh-cn@custom
apk add rtp2httpd@custom luci-app-rtp2httpd@custom luci-i18n-rtp2httpd-zh-cn@custom
```

**维护方式说明**：该源通过 GitHub Actions 定时运行 OpenWrt `25.12.x` x86_64 SDK（无需编内核，1~2 分钟出包）与上游 Release 同步脚本，所有 `.apk` 与 `packages.adb` 均在 CI 中以统一 EC 私钥签名并校验通过后自动发布到 GitHub Pages。路由端只需保留这一行配置，即可在 LuCI“系统 → 软件包”或命令行里像官方包一样直接搜索、安装与更新。
