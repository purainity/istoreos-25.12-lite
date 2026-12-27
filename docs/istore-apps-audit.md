# iStore 25.12 应用商店全量软件审计（共 142 款）

**数据来源**：`linkease/openwrt-app-meta` 全量 142 款应用 `Makefile` 元数据 + OpenWrt `25.12.6` 官方软件源（10,020 包）精确比对 + 实装前端架构检测（旧 Lua vs 现代纯 JS）。

**分类统计**：
- **一、OpenWrt 25.12 官方源原生类**：`12` 款（主程序与 LuCI 均在官方源，无需通过 iStore 额外套 `app-meta-*`）
- **二、Docker 容器套壳类**：`50` 款（依赖 `docker-deps`，本质为拉取容器的 Lua 外壳，推荐直接用 Docker Compose 部署官方镜像）
- **三、iStore 私有源 / 第三方源类**：`80` 款（由 `istore.istoreos.com/repo-apk/` 分发，约 80% 为老旧 Lua 界面或商业闭源组件）

**推荐策略图例**：
- `✅ 已打进基底`：已在 `istoreos-25.12-lite` 精简基底中预装，无需重复安装
- `📦 按需手动 apk add 安装`：直接通过 OpenWrt 官方源或对应第三方 `apk` 安装
- `🐳 按需手动 Docker (Compose) 装`：直接用上游官方镜像 + Docker Compose / 1Panel 部署，免装 iStore 外壳
- `🔄 有更好替代品`：存在更现代、更安全或更轻量的替代方案（见右侧说明）
- `❌ 不推荐`：闭源商业绑定、停服失效、PCDN 封号风险或无必要装在路由器上

---

## 一、OpenWrt 25.12 官方源原生类（12 款）

| iStore 名称 | `app-meta` ID | 商店版本 | 对应官方源包名 | 前端架构 | 状态 / 是否过时 | 推荐策略 | 说明 / 替代方案 |
|---|---|---|---|---|---|---|---|
| **Aria2下载器** | `aria2` | `1.0.0-r7` | `aria2`, `ariang`, `luci-app-aria2`, `luci-i18n-aria2-zh-cn` | 纯 JS | ⚠️ 上游停更 3 年 | **🔄 有更好替代品** | 上游停更且不支持 HTTP/2/3；轻量 HTTP 用 **OpenList 内置 SimpleHttp**，多线程断点续传用 Docker **`Gopeed`**，BT 用 **`Transmission`** / Docker **`qBittorrent`** |
| **frpc** | `frpc` | `1.0.0-r2` | `frpc`, `luci-i18n-frpc-zh-cn`, `luci-app-frpc` | 纯 JS | ✅ 活跃 | **📦 按需手动 apk add 安装** | 官方纯 JS，直接 `apk add frpc luci-app-frpc luci-i18n-frpc-zh-cn` |
| **frps** | `frps` | `1.0.0-r2` | `frps`, `luci-i18n-frps-zh-cn`, `luci-app-frps` | 纯 JS | ✅ 活跃 | **📦 按需手动 apk add 安装** | 官方纯 JS，有公网服务端需求时直接 `apk add` |
| **硬盘休眠** | `hd-idle` | `1.05-r2` | `hd-idle`, `luci-i18n-hd-idle-zh-cn`, `luci-app-hd-idle` | 纯 JS | ✅ 稳定 | **✅ 已打进基底** | 固件基底已内置 `hd-idle` + `luci-app-hd-idle` |
| **主机流量统计** | `nlbwmon` | `1.0.0-r2` | `nlbwmon`, `luci-i18n-nlbwmon-zh-cn`, `luci-app-nlbwmon` | 纯 JS | ✅ 稳定 | **🔄 有更好替代品** | 现代替代：配套源 **`bandix`**（单网口）或 **`bandix-plus`**（多网口/VLAN），eBPF 零开销 + 纯 JS 实时曲线与限速 |
| **Nut** | `nut` | `1.0.0-r1` | `luci-app-nut`, `luci-i18n-nut-zh-cn`, `nut`, `nut-server`, `nut-upsc`, `nut-upscmd`, `nut-upslog`, `nut-upsmon`, `nut-upsrw`, `nut-upssched`, `nut-web-cgi`, `nut-driver-usbhid-ups`, `nut-driver-dummy-ups`, `collectd-mod-nut` | 纯 JS | ✅ 活跃 | **📦 按需手动 apk add 安装** | 官方纯 JS，接 USB UPS 时直接 `apk add` 对应驱动与 `luci-app-nut` |
| **OpenList网盘** | `openlist` | `4.1.0-r1` | `luci-i18n-openlist-zh-cn`, `openlist`, `luci-app-openlist` | 纯 JS | ⚠️ 官方源略滞后 | **📦 按需手动 apk add 安装** | 可直接官方源 `apk add`；若需紧跟上游最新 Release，推荐使用配套源收录的 **`openlist2`** + **`luci-app-openlist2`**（`2` 后缀零冲突） |
| **SFTP服务** | `sftp` | `20210426-r1` | `openssh-sftp-server` | 纯服务 | ✅ 稳定 | **✅ 已打进基底** | 即 `openssh-sftp-server`，固件基底已内置 |
| **smartdns** | `smartdns` | `1.0.0-r1` | `smartdns`, `luci-i18n-smartdns-zh-cn`, `luci-app-smartdns` | 纯 JS | ⚠️ 官方 LuCI 滞后 (`1.2023.42`) | **📦 按需手动 apk add 安装** | 官方核心 `smartdns 48.5` 很新；界面推荐配套源最新纯 JS **`luci-app-smartdns2`** + 可选 **`smartdns-ui`**（与 `48.5` 对齐，避让官方旧界面） |
| **Tailscale（社区版）** | `tailscale-community` | `1.104.1-r1` | `tailscale`, `luci-app-tailscale-community`, `luci-i18n-tailscale-community-zh-cn` | 纯 JS | ⚠️ 官方 LuCI 滞后于上游 `v4.x` | **📦 按需手动 apk add 安装** | 官方 25.12 核心 `tailscale` 持续跟进上游安全更新，直接官方源安装即可；界面推荐配套源基于 `Tokisaki-Galaxy` 最新 `v4.x` 构建的 **`luci-app-tailscale`**（修复官方旧快照的 Exit Node 路由问题，去 `-community` 天然零冲突） |
| **udpxy** | `udpxy` | `1.0.25.0-r2` | `luci-app-udpxy`, `luci-i18n-udpxy-zh-cn`, `udpxy` | 纯 JS | ⚠️ 较老但可用 | **🔄 有更好替代品** | 现代替代：**`rtp2httpd`**（原生支持组播/RTSP/FCC/快切 + 纯 JS 界面） |
| **uHTTPd** | `uhttpd` | `20210426-r1` | `luci-app-uhttpd`, `luci-i18n-uhttpd-zh-cn` | 纯 JS | ✅ 活跃 | **✅ 已打进基底** | 纯 JS Web 后台配置，固件基底已内置 |

---

## 二、Docker 容器套壳类（50 款）

以下应用全部以 Docker 容器运行，iStore 仅提供安装向导与 Lua 启停壳子。除个别明确标为“有更好替代品 / 不推荐”的项目外，有使用需求时均建议**直接使用上游官方镜像 + Docker Compose** 部署。

| iStore 名称 | `app-meta` ID | 商店壳版本 | 功能说明 | 状态 / 是否过时 | 推荐策略 | 说明 / 替代方案 |
|---|---|---|---|---|---|---|
| **Agent2API** | `agent2api` | `0.0.1-r20261118` | AI 路由网关与 Agent 客户端接管：统一模型接口、账号路由、网关密钥与请求报表。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **Arcadia 一站式代码自动化运维平台** | `arcadia` | `1.1.0-r1` | 写脚本、跑定时任务、服务托管、消息聚合、AI Agent 运行基座，一个面板搞定全流程 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **ChineseSubFinder中文字幕** | `chinesesubfinder` | `1.0.3-r20240113` | ChineseSubFinder是一个中文字幕平台。 | ⚠️ 上游归档/半停更 | **🔄 有更好替代品** | 推荐 Docker Compose 部署 **`Bazarr`**（搭配 Jellyfin/Sonarr/Radarr） |
| **CloudDrive2** | `clouddrive2` | `1.0.1-r20250116` | CloudDrive 是一个强大的多云盘管理工具，为用户提供包含云盘本地挂载的一站式的多云盘解… | ❌ 闭源且曾破坏升级 | **🔄 有更好替代品** | 闭源且其 `mount --make-shared /` 曾导致 OpenWrt `sysupgrade` 失败；开源替代：**`OpenList`** |
| **CodeServer** | `codeserver` | `1.0.2-r2025102` | 一个在线版本的VSCode，可以在线开发。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **容器魔王** | `demon` | `1.2.0-r20250714` | 【魔王现世】为 iStoreOS 特制，收益更高。每月至高可赚「千元」，现在上线秒领「30天2… | ⚠️ 商业套壳 | **❌ 不推荐** | 已有官方 `Dockerman JS` 与标准 Docker Compose |
| **DPanel 可视化面板** | `dpanel` | `1.0.0-r20251010` | 轻量化 docker 可视化管理面板。 | ✅ 维护中 | **🐳 按需手动 Docker (Compose) 装** | 已有 `Dockerman JS` 或 `1Panel` 时无需重复装；需要时直接 Compose 部署 |
| **DrawIO绘图** | `drawio` | `1.0.0-r20221212` | DrawIO是运行在浏览器中的在线绘图工具。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **DSH** | `dsh` | `1.0.0-r5` | DeepSeek Harness Web 工作台，提供模型、会话、工具、审批和插件能力，并在受… | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **Emby影院** | `emby` | `1.0.3-r20250325` | Emby是一个多媒体串流平台，可以让您方便地管理和串流您的媒体。 | ✅ 活跃(商业闭源) | **🔄 有更好替代品** | 若偏好完全开源免费媒体服，推荐 Docker 部署 **`Jellyfin`**；确需 Emby 也建议直接 Compose 部署 |
| **Excalidraw画板** | `excalidraw` | `1.0.0-r20221212` | Excalidraw是支持多人协同的私有化在线画板工具。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **飞鼠p2p组网** | `feishunet` | `2.2-r3` | 飞鼠P2P组网工具，通过NAT穿透技术实现两端无公网IP设备之间的直接通信 | ❌ 闭源商业 | **🔄 有更好替代品** | 现代组网替代：**`Tailscale`** / **`WireGuard`** / **`EasyTier`** |
| **Gogs服务** | `gogs` | `1.0.3-r20240304` | 一款极易搭建的自助Git服务。 | ⚠️ 偏老 | **🔄 有更好替代品** | 现代轻量 Git 托管推荐 Docker Compose 部署 **`Forgejo`** 或 **`Gitea`** |
| **Heimdall** | `heimdall` | `1.1.2-r20240105` | Heimdall 应用程序仪表板是所有 Web 应用程序的仪表板。不过，它不需要仅限于应用程序… | ⚠️ 偏老 | **🔄 有更好替代品** | 现代导航面板推荐 Docker Compose 部署 **`Homepage`** 或 **`Sun-Panel`** |
| **Home Assistant** | `homeassistant` | `1.1.4-r20250321` | 开源智能家居系统，将本地控制和隐私放在首位。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **HTReader在线读书** | `htreader` | `1.0.2-r20230619` | HTReader 是一个网页版本在线读书。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **immich相册** | `immich` | `1.0.2-r20260722` | Immich 是一个自我托管的照片和视频管理解决方案。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **iStoreDup** | `istoredup` | `1.1.6-r20260722` | iStoreOS 容器版。此插件已废弃，iStoreOS 请使用更方便的「ShadoWRT」，… | ❌ 已废弃 | **🔄 有更好替代品** | 官方已停用；替代方案：同作者的 **`ShadoWRT`** 或标准 Docker / `qemux/qemu` |
| **1Panel** | `istorepanel` | `1.0.6-r20250406` | 1Panel 是新一代的 Linux 服务器运维管理面板 | ⚠️ 壳子偏老 | **🐳 按需手动 Docker (Compose) 装** | 直接用官方镜像通过 Docker Compose 部署 `1Panel` 更干净可控 |
| **开发工具集** | `ittools` | `1.0.4-r20250321` | 开发工具集是集成了很多有用的网页工具。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **Jackett** | `jackett` | `1.0.0-r20220718` | Jackett 是维护索引器抓取和翻译逻辑的单一存储库 - 消除了其他应用程序的负担。 | ⚠️ 偏老 | **🔄 有更好替代品** | PT/BT 索引器现代首选 Docker Compose 部署 **`Prowlarr`** |
| **Jellyfin私有影院** | `jellyfin` | `1.2.3-r20260829` | Jellyfin是一个免费自由的媒体系统软件，可以让您方便地管理和串流您的媒体。部分机型无需配… | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **可道云** | `kodexplorer` | `1.2.0-r20221114` | 一款快捷高效的私有云和在线文档管理系统，为个人网站、企业私有云部署、网络存储、在线文档管理、在… | ⚠️ 偏老/商业化 | **🔄 有更好替代品** | 开源替代：Docker Compose 部署 **`FileBrowser`** / **`OpenList`** / **`Nextcloud`** |
| **LANraragi电子书** | `lanraragi` | `1.0.0-r20250325` | LANraragi是一个开源的电子书、漫画管理平台。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **Memos知识管理** | `memos` | `1.0.2-r20230412` | 开源的极简的碎片化知识管理工具。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **MFUN** | `mfun` | `0.0.8-r2` | 轻量的影音媒体库 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **MiAir Next** | `miair-next` | `1.0.3-r20260821` | 让小米小爱音箱化身 DLNA / AirPlay 接收器，并附带现代化 Web 管理后台。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **MTPhotos相册** | `mtphotos` | `1.0.2-r20240524` | MTPhotos是一款简单、好用的照片管理系统。 | ✅ 维护中(商业收费) | **🔄 有更好替代品** | 开源免费替代：Docker Compose 部署 **`Immich`** |
| **MyMind思维导图** | `mymind` | `1.0.0-r20221106` | MyMind 是一个在线思维导图编辑器。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **Navidrome音乐** | `navidrome` | `1.0.0-r20250325` | Navidrome是开源音乐服务器，自建云端音乐播放器。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **nextcloud** | `nextcloud` | `1.1.0-r20221114` | 数据的安全之家。根据您的设置，从任何设备访问和共享您的文件、日历、联系人、邮件等 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **OneAPI** | `oneapi` | `1.0.1-r20250404` | OneAPI 是LLM API 管理 & 分发系统，支持 OpenAI、Azure、Anthr… | ⚠️ 上游分化 | **🔄 有更好替代品** | 推荐直接 Docker Compose 部署更活跃的社区分支 **`New API`** |
| **OpenWebUI** | `openwebui` | `1.0.8-r20250326` | Open WebUI 是一款可扩展、自托管的 AI 界面，能够无缝适配您的工作流程，且所有操作… | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **Owntone音乐平台** | `owntone` | `1.0.2-r20230619` | Owntone是一个支持iTunes, AirPlay, Chromecast等的音乐串流平台。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **Penpot设计平台** | `penpot` | `1.0.0-r20221114` | Penpot是第一个开源的便于团队协作的在线设计平台。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **PhotoPrism相册管理** | `photoprism` | `1.0.2-r20230619` | PhotoPrism是一个AI驱动的相册管理应用。 | ✅ 维护中 | **🔄 有更好替代品** | 内存开销偏高，开源相册现代首选 Docker Compose 部署 **`Immich`** |
| **Plex影院** | `plex` | `1.0.2-r20250325` | Plex是一个多媒体串流平台，可以让您方便地管理和串流您的媒体。 | ✅ 活跃(商业闭源) | **🔄 有更好替代品** | 开源免费替代：Docker 部署 **`Jellyfin`**；确需 Plex 建议直接 Compose 部署 |
| **Proxmox虚拟机(PVE)** | `pve` | `8.3.2-r20260723` | 运行在 iStoreOS 上面的 Proxmox(PVE) 虚拟机平台。 | ⚠️ 容器套娃不稳定 | **🔄 有更好替代品** | 在路由器 Docker 内套 PVE 稳定性差；替代方案：用标准 **`qemux/qemu`** 容器，或物理机底层直接装 Proxmox VE |
| **旺财狗** | `rebatedog` | `1.0.4-r2` | 一款跨平台的淘客发单系统 | ⚠️ 商业推广 | **❌ 不推荐** | 商业返利插件，不建议部署在主路由上 |
| **路由狗** | `routerdog` | `1.4.10-r2` | 为iStoreOS和Openwrt提供NAS界面和APP | ⚠️ 商业绑定 | **❌ 不推荐** | 厂商特定生态应用，非通用需求 |
| **RunMyNAS自定义固件** | `runmynas` | `1.1.1-r20240524` | RunMyNAS可以让你根据自己的需要，自定义自己的 iStoreOS 系统。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **ShadoWRT** | `shadowrt` | `1.3.0-r1` | ShadoWRT（系统分身）可创建管理 iStoreOS/OpenWRT 的分身，分身可跟随本… | ✅ 维护中 | **📦 按需手动 apk add 安装** | iStoreOS 特色轻分身（复用宿主机 `/rom` 作为虚拟旁路由），按需使用 |
| **TypeCho博客** | `typecho` | `1.0.2-r20240313` | TypeCho 是一个轻量级博客。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **Ubuntu** | `ubuntu` | `1.1.0-r20251013` | 带Web远程桌面的高性能Docker版Ubuntu。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **Unifi控制器** | `unifi` | `1.0.2-r20230619` | Ubnt AC 控制器。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **UptimeKuma** | `uptimekuma` | `1.0.1-r20251012` | Uptime Kuma 是一款易于使用的自托管监控工具。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **Vaultwarden私人密码箱** | `vaultwarden` | `1.0.0-r20221118` | Vaultwarden是Rust开发的Bitwarden服务器(私人密码箱)，包括Web Va… | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |
| **Xteve** | `xteve` | `1.0.2-r20230619` | Xteve是一个在线电视源的代理工具。 | ❌ 上游停更 | **🔄 有更好替代品** | 上游已停更；替代方案：Docker 部署活跃分支 **`Threadfin`** 或纯路由端 **`rtp2httpd`** |
| **迅雷下载** | `xunlei` | `1.0.3-r20240523` | 迅雷是一个常用的下载工具。本插件可部署 cnk3x 封装的 Docker 版迅雷。 | ❌ 闭源商业 | **🔄 有更好替代品** | 闭源且限制多；常规下载替代：Docker **`Gopeed`** / **`qBittorrent`** / **`OpenList`** |
| **智淀导航** | `zdinnav` | `1.1.1-r1` | 智淀导航：网页书签管理工具，搭建专属于你的导航网站。 | ✅ 标准容器应用 | **🐳 按需手动 Docker (Compose) 装** | 有需求时直接使用上游官方镜像与 Docker Compose 部署，免装 iStore 外壳 |

---

## 三、iStore 私有源 / 第三方源类（80 款）

以下软件不在 OpenWrt 25.12 官方源完整提供（少数如 `netdata`/`rclone`/`zerotier`/`transmission`/`airplay2` 仅核心或部分包在官方源），由 iStore 私有源分发。

| iStore 名称 | `app-meta` ID | 商店版本 | 核心依赖包 | 前端架构 | 状态 / 是否过时 | 推荐策略 | 说明 / 替代方案 |
|---|---|---|---|---|---|---|---|
| **51DDNS 远程控制** | `51ddns` | `0.6.6-r1` | `51ddns-agent`, `luci-app-51ddns`, `luci-i18n-51ddns-zh-cn` | 旧 Lua / 独立服务 | ⚠️ 商业小众 | **🔄 有更好替代品** | 需专用账号；替代方案：官方 **`frpc`** / **`Tailscale`** / **`Cloudflared`** / **`Lucky`** |
| **AgentFlow** | `agentflow` | `0.3.5-r11` | `agentflow`, `luci-app-agentflow` | 旧 Lua | ✅ 新兴 AI 应用 | **🐳 按需手动 Docker (Compose) 装** | AI 编排属重应用层，建议放 Docker 容器隔离运行，避免污染路由器 `/` |
| **AirConnect** | `airconnect` | `1.0.13-r20221214` | `airconnect`, `luci-app-airconnect`, `luci-i18n-airconnect-zh-cn` | 旧 Lua | ⚠️ 2022 老打包/旧 Lua | **🔄 有更好替代品** | 现代纯 JS 替代：配套源已收录 **`sbwml/luci-app-airconnect`**（25.12 原生 `.apk`），或 Docker 部署 `1activegeek/airconnect` |
| **AirPlay2** | `airplay2` | `1.0-r20230712` | `shairport-sync-openssl`, `luci-app-airplay2`, `luci-i18n-airplay2-zh-cn` | 旧 Lua | ⚠️ 旧 Lua 壳 | **📦 按需手动 apk add 安装** | 核心 `shairport-sync-openssl` 已在 OpenWrt 官方源，有声卡需求可直接 `apk add` |
| **alist网盘** | `alist` | `3.44.0-r4` | `luci-i18n-alist-zh-cn`, `alist`, `luci-app-alist` | JS(上游已停) | ❌ 已过时/社区分裂 | **🔄 有更好替代品** | 老旧 `3.44.0`；现代替代：**`OpenList`**（活跃开源继承分支） |
| **阿里云盘WebDAV** | `aliyundrive-webdav` | `2.3.3-r1` | `aliyundrive-webdav`, `luci-i18n-aliyundrive-webdav-zh-cn`, `luci-app-aliyundrive-webdav` | 旧 Lua | ⚠️ 单网盘旧 Lua | **🔄 有更好替代品** | 现代替代：**`OpenList`**（统一挂载多网盘并提供标准 WebDAV） |
| **访问AP/光猫** | `ap-modem` | `1.0.4-r20230408` | `luci-app-ap-modem`, `luci-i18n-ap-modem-zh-cn` | 纯 JS | ⚠️ 25.12 偶发失效 | **🔄 有更好替代品** | 无需插件：在原生 LuCI `网络 → 接口` 给 WAN 物理口添加一个光猫同网段静态 IP 别名接口即可 |
| **ARP绑定** | `arpbind` | `1.0.0-r1` | `luci-app-arpbind`, `luci-i18n-arpbind-zh-cn` | 旧 Lua | ⚠️ Lean 旧 Lua | **🔄 有更好替代品** | 95% 场景用原生 **`网络 → DHCP/DNS → 静态地址分配`**；确需静态 ARP 可在 `/etc/rc.local` 写 `ip neigh replace` |
| **定时设置** | `autotimeset` | `1.5-r20220426` | `luci-app-autotimeset`, `luci-i18n-autotimeset-zh-cn` | 旧 Lua | ⚠️ 2022 旧 Lua | **🔄 有更好替代品** | 现代纯 JS 替代：配套源 **`luci-app-taskplan`**（v3.0 开机+定时任务中心）或原生 LuCI `计划任务 (crontab)` |
| **百度网盘** | `baidudrive` | `1.0.6-r7` | `luci-i18n-baidudrive-zh-cn`, `luci-app-baidudrive`, `baidudrive` | 旧 Lua | ❌ 闭源+旧 Lua | **🔄 有更好替代品** | 现代替代：**`OpenList`** |
| **BaiduPCS-Web** | `baidupcs-web` | `3.7.4-r3` | `baidupcs-web`, `luci-app-baidupcs-web` | 旧 Lua | ⚠️ 老旧 Lua | **🔄 有更好替代品** | 现代替代：**`OpenList`** |
| **BeeconMini-自组网** | `beeconmini` | `2.0.12-r1` | `bxplug` | 旧 Lua / 独立服务 | ❌ 闭源商业硬件 | **❌ 不推荐** | 特定厂商硬件闭源插件 |
| **Claude Code** | `claude-code` | `2.1.326-r6` | `claude-code`, `luci-app-claude-code`, `luci-app-mise` | 旧 Lua | ⚠️ 路由装开发 CLI 套壳 | **🐳 按需手动 Docker (Compose) 装** | AI 开发 CLI 应在开发机或独立 Debian/Ubuntu 容器中运行，不建议装在路由器系统层 |
| **Cloudreve 私有云盘** | `cloudreve` | `0.0.1-r2026092417` | `luci-app-cloudreve`, `luci-i18n-cloudreve-zh-cn` | 旧 Lua | ⚠️ 旧 Lua 套壳 | **🐳 按需手动 Docker (Compose) 装** | 优秀开源私有云盘，建议直接 Docker Compose 部署官方最新镜像 |
| **Codex** | `codex` | `0.172.0-r5` | `codex`, `luci-app-codex`, `luci-app-mise` | 旧 Lua | ⚠️ 路由装开发 CLI 套壳 | **🐳 按需手动 Docker (Compose) 装** | 应在开发机或独立 Debian 容器运行 |
| **Codex CLI for iStoreOS（社区插件）** | `codex-istore` | `0.1.0-r1` | `luci-app-codex-istore`, `luci-i18n-codex-istore-zh-cn` | 纯 JS | ✅ 2026 社区 JS | **❌ 不推荐** | 主路由不建议直接运行高权限 AI Agent CLI，建议容器隔离 |
| **CPU频率限制** | `cpulimit` | `1.2.0-r1` | `cpulimit-ng`, `luci-app-cpulimit`, `luci-i18n-cpulimit-zh-cn` | 旧 Lua | ⚠️ 旧 Lua | **🔄 有更好替代品** | 现代替代：容器服务直接使用 Docker `--cpus` 资源限制 |
| **CUPS打印服务** | `cups` | `1.3.1-r1` | `luci-app-cupsd`, `cups`, `libcups`, `libcupsmime`, `libcupscgi`, `libcupsppdc` | 旧 Lua | ⚠️ 旧 Lua 壳 | **🐳 按需手动 Docker (Compose) 装** | 有打印服务需求时建议 Docker 跑 CUPS，避免在路由器装大量打印库 |
| **DDNS-GO** | `ddnsgo` | `6.12.2-r11` | `luci-app-ddns-go`, `luci-i18n-ddns-go-zh-cn`, `ddns-go` | 纯 JS | ✅ 活跃 + 纯 JS | **📦 按需手动 apk add 安装** | 优秀现代 Go DDNS；配套源已收录最新 **`ddns-go`** + 纯 JS **`luci-app-ddns-go`**，直接 `apk add` 即可 |
| **DDNSTO路由远程** | `ddnsto` | `4.2.9-r2` | `ddnsto`, `luci-app-ddnsto`, `luci-i18n-ddnsto-zh-cn` | 旧 Lua | ❌ 闭源收费+旧 Lua | **🔄 有更好替代品** | 现代替代：**`Tailscale`** / **`Cloudflared`** / **`WireGuard`** / **`frpc`** |
| **DiskMan磁盘管理** | `diskman` | `0.2.18-r1` | `luci-app-diskman`, `luci-i18n-diskman-zh-cn` | 旧 Lua | ✅ 活跃维护 | **✅ 已打进基底** | 固件基底已内置 `luci-app-diskman` |
| **DockerGo** | `dockergo` | `0.1.0-r1` | `luci-app-dockergo`, `luci-i18n-dockergo-zh-cn` | 旧 Lua | ⚠️ 商业实验壳 | **🔄 有更好替代品** | 替代方案：固件内置的官方 **`Dockerman JS`** 或 Docker 部署 **`1Panel`** |
| **Docker管理** | `dockermanager` | `0.1.2-r6` | `dockermanager`, `luci-app-dockermanager` | 旧 Lua | ⚠️ 商业套壳 | **🔄 有更好替代品** | 替代方案：固件内置的官方 **`Dockerman JS`** 或 Docker 部署 **`1Panel`** |
| **eMMC健康检测** | `emmc-health` | `1.1.3-r1` | `luci-app-emmc-health` | 纯 JS | ✅ 现代纯 JS | **📦 按需手动 apk add 安装** | 仅板载 eMMC 设备按需使用；SSD/NVMe 设备可直接用内置 `DiskMan` / `smartctl` |
| **IP限速** | `eqos` | `1.0.0-r2` | `luci-app-eqos`, `luci-i18n-eqos-zh-cn` | 旧 Lua | ⚠️ 老旧 Lua + tc | **🔄 有更好替代品** | 现代替代：配套源 **`bandix`** / **`bandix-plus`**（eBPF 可视化单机限速）或官方源 **`luci-app-sqm`**（CAKE 公平队列） |
| **FastNet 网络测速** | `fastnet` | `0.8.10-r23` | `fastnet`, `luci-app-fastnet`, `luci-i18n-fastnet-zh-cn` | 旧 Lua | ⚠️ 易有云工具/旧 Lua | **🔄 有更好替代品** | 替代方案：基底自带 **`iperf3`**，或 Docker 临时跑 **`OpenSpeedTest`** / **`HomeBox`** |
| **浮动网关** | `floatip` | `1.1.0-r1` | `floatip`, `luci-app-floatip`, `luci-i18n-floatip-zh-cn` | 旧 Lua | ⚠️ 旧 Lua | **📦 按需手动 apk add 安装** | 双主路由 VRRP 高可用场景按需使用；单路由不需要 |
| **Go-WebDAV** | `gowebdav` | `1.0.0-r2` | `gowebdav`, `luci-i18n-gowebdav-zh-cn`, `luci-app-gowebdav` | 旧 Lua | ⚠️ 2022 旧 Lua | **🔄 有更好替代品** | 现代替代：**`OpenList`** 或 Docker 部署轻量标准 WebDAV 容器 |
| **Hermes** | `hermes` | `1.0.0-r3` | `luci-app-hermes`, `luci-i18n-hermes-zh-cn` | 旧 Lua | ⚠️ 新兴 AI 套壳 | **🐳 按需手动 Docker (Compose) 装** | 建议放 Docker 容器隔离运行 |
| **Homebox内网测速** | `homebox` | `1.0.0-r2` | `homebox`, `luci-app-homebox`, `luci-i18n-homebox-zh-cn` | 旧 Lua | ⚠️ 旧 Lua 壳 | **🐳 按需手动 Docker (Compose) 装** | 实用内网测速工具，建议直接 Docker 运行（用完即停，零常驻开销） |
| **KSpeeder(原iStore增强)** | `istoreenhance` | `0.9.2-r16` | `istoreenhance`, `luci-app-istoreenhance`, `luci-i18n-istoreenhance-zh-cn` | 旧 Lua | ❌ 闭源商业加速 | **🔄 有更好替代品** | 替代方案：为 Docker 配置开源镜像源或配置标准 HTTP/SOCKS 代理 |
| **iStoreRouter** | `istorerouter` | `1.0.0-r1` | `luci-app-istorerouter`, `luci-theme-istorenas` | 旧 Lua / 独立服务 | ⚠️ 商业定制主题 | **🔄 有更好替代品** | 基底已自带开源 **`Argon`** 主题 + **`QuickStart`** |
| **iStoreNAS(原iStoreX)** | `istorex` | `3.0.21-r4` | `app-meta-linkeasefull`, `app-meta-dockermanager`, `app-meta-kaiplus`, `app-meta-baidudrive`, `app-meta-istoreenhance`, `luci-theme-istorenas` | 旧 Lua / 独立服务 | ❌ 闭源商业全家桶 | **❌ 不推荐** | 会强制拉入 `linkeasefull`/`baidudrive`/`istoreenhance` 等全套闭源商业组件 |
| **酷友社KAI** | `kaiplus` | `1.0.27-r1` | `luci-app-kaiplus`, `kaiplus`, `luci-i18n-kaiplus-zh-cn` | 旧 Lua | ❌ 商业生态套件 | **❌ 不推荐** | 非通用路由功能 |
| **Kimi Code** | `kimi` | `2.7.3-r6` | `kimi`, `luci-app-kimi`, `luci-app-mise` | 旧 Lua | ⚠️ 路由装开发 CLI 套壳 | **🐳 按需手动 Docker (Compose) 装** | 建议放开发机或独立 Debian 容器 |
| **局域网设备扫描** | `lan-scanner` | `1.1.0-r2` | `luci-app-lan-scanner` | 纯 JS | ✅ 纯 JS | **🔄 有更好替代品** | 与原生 LuCI DHCP 租约列表、`QuickStart` 及 **`Bandix`** 设备列表功能重叠 |
| **局域网设备唤醒** | `lan-wake` | `1.1.0-r1` | `luci-app-lan-wake` | 旧 Lua | ⚠️ 旧 Lua | **🔄 有更好替代品** | 基底已内置官方纯 JS **`luci-app-wol`** |
| **灵缇加速器** | `lingti-gameacc` | `1.4.4-r1` | `luci-app-LingTiGameAcc` | 旧 Lua | ❌ 闭源收费加速器 | **❌ 不推荐** | 商业主机游戏加速器 |
| **易有云** | `linkease` | `3.0.0-r4` | `linkease-runtime-transition`, `linkease`, `luci-app-linkease`, `luci-lib-linkeasefile`, `luci-i18n-linkease-zh-cn` | 旧 Lua | ❌ 闭源商业 | **🔄 有更好替代品** | 文件管理替代：基底 **`luci-app-filemanager`** + **`OpenList`**；远程穿透替代：**`Tailscale`** / **`Cloudflared`** |
| **易有云完整版** | `linkeasefull` | `3.0.32-r8` | `linkease-runtime-transition`, `linkease`, `linkeasefull`, `luci-app-linkeasefull`, `luci-app-linkeasefull-embed`, `luci-lib-linkeasefile`, `luci-i18n-linkeasefull-zh-cn` | 旧 Lua / 独立服务 | ❌ 闭源商业全家桶 | **🔄 有更好替代品** | 同上，使用开源组合替代 |
| **PicoClaw AI 助手** | `luci-app-picoclaw` | `1.2.1-r1` | `luci-app-picoclaw` | 旧 Lua | ⚠️ 新兴 AI 套壳 | **🐳 按需手动 Docker (Compose) 装** | 建议放 Docker 容器 |
| **Lucky** | `lucky` | `2.19.5-r1` | `luci-app-lucky`, `luci-i18n-lucky-zh-cn`, `lucky` | 旧 Lua 壳 + 现代独立 WebUI | ✅ 极其活跃(现代独立 WebUI) | **📦 按需手动 apk add 安装** | 全能 Go 单文件工具（DDNS/反代/HTTPS/STUN/端口转发）；配套源已收录最新 **`lucky`** + **`luci-app-lucky`**，也可 Docker Compose 部署 |
| **运行时环境** | `mise` | `0.1.1-r7` | `mise-runtime`, `luci-app-mise` | 旧 Lua | ⚠️ 路由装开发运行时 | **🐳 按需手动 Docker (Compose) 装** | 在路由器 `/` 安装多语言开发运行时极易撑爆 overlay，建议放 Debian 容器 |
| **移动通信模组** | `modem` | `1.4.4-r20240513` | `luci-app-modem`, `luci-i18n-modem-zh-cn`, `quectel-CM-5G`, `sms-tool` | 旧 Lua / 独立服务 | ⚠️ 4G/5G 模组专用 | **📦 按需手动 apk add 安装** | 仅插有 4G/5G 蜂窝模组的设备按需安装（需搭配蜂窝驱动） |
| **msd_lite** | `msd_lite` | `20250112-r1` | `msd_lite`, `luci-app-msd_lite`, `luci-i18n-msd_lite-zh-cn` | 旧 Lua | ⚠️ 旧 Lua | **🔄 有更好替代品** | IPTV 组播转发现代首选 **`rtp2httpd`**（纯 JS + 高性能 C 后端） |
| **多账号多拨** | `multiaccountdial` | `2.2-r2` | `luci-app-multiaccountdial` | 旧 Lua / 独立服务 | ⚠️ 运营商多拨 | **❌ 不推荐** | 绝大多数宽带运营商已封禁单线多拨 |
| **皎月连内网穿透** | `natpierce` | `26.6.15-r20260615` | `luci-app-natpierce` | 旧 Lua | ❌ 闭源商业穿透 | **🔄 有更好替代品** | 开源替代：**`Tailscale`** / **`WireGuard`** / **`EasyTier`** |
| **NetData系统监控** | `netdata` | `1.0.0-r1` | `netdata`, `luci-app-netdata`, `luci-i18n-netdata-zh-cn` | 旧 Lua 壳 + 独立 Web | ⚠️ Lean 旧壳(核心在官方源) | **🐳 按需手动 Docker (Compose) 装** | 内存占用偏高；需要全面监控建议 Docker 跑最新 Netdata，轻量监控用 **`Bandix`** + **`htop`** |
| **Nginx** | `nginx` | `0.0.2-r1` | `luci-nginxer` | 旧 Lua / 独立服务 | ⚠️ 替换 uHTTPd 易失联 | **🔄 有更好替代品** | 替换默认 uHTTPd 在跨版本升级时极易导致后台打不开；反代需求建议交给 Docker **`OpenResty`/`Caddy`/`Lucky`** |
| **NPS内网穿透客户端** | `npc` | `0.26.10-r27` | `luci-app-npc`, `luci-i18n-npc-zh-cn` | 旧 Lua | ❌ 上游 NPS 停更多年 + 旧 Lua | **🔄 有更好替代品** | NPS 已停更且存在已知安全风险；现代替代：官方 **`frpc`** / **`Cloudflared`** / **`Tailscale`** |
| **Nps内网穿透** | `nps` | `0.26.10-r27` | `luci-app-nps`, `luci-i18n-nps-zh-cn` | 旧 Lua | ❌ 上游 NPS 停更多年 + 旧 Lua | **🔄 有更好替代品** | 现代替代：官方 **`frps`** |
| **OpenClaw Launcher** | `openclawmgr` | `0.1.13-r3` | `luci-app-openclawmgr`, `luci-i18n-openclawmgr-zh-cn` | 旧 Lua | ⚠️ AI Agent 启动器 | **🐳 按需手动 Docker (Compose) 装** | 建议放 Docker 容器隔离运行 |
| **OpenCode** | `opencode` | `2.4.1-r7` | `opencode`, `luci-app-opencode`, `luci-app-mise` | 旧 Lua | ⚠️ 路由装开发 CLI 套壳 | **🐳 按需手动 Docker (Compose) 装** | 建议放开发机或独立 Debian 容器 |
| **梨享雾计算OpenFog** | `openfog` | `685.1-r20261027` | `luci-app-fogvdn`, `luci-i18n-fogvdn-zh-cn` | 旧 Lua | ❌ 跑 PCDN/雾计算 | **❌ 不推荐** | 家用宽带跑 PCDN 极易触发运营商封号/限速 |
| **节点小宝-远程助手** | `owjdxb` | `4.3.5-r20260911` | `owjdxb` | 旧 Lua / 独立服务 | ❌ 闭源商业穿透 | **🔄 有更好替代品** | 开源替代：**`Tailscale`** / **`Cloudflared`** / **`WireGuard`** |
| **贝锐蒲公英** | `pgyvpn` | `1.9.0-r2` | `pgyvpn`, `luci-app-pgyvpn` | 旧 Lua | ❌ 闭源收费组网 | **🔄 有更好替代品** | 开源替代：**`Tailscale`** / **`WireGuard`** / **`EasyTier`** |
| **关机** | `poweroff` | `1.0.0-r1` | `luci-i18n-poweroff-zh-cn`, `luci-app-poweroff` | 旧 Lua | ⚠️ 2020 旧 Lua | **🔄 有更好替代品** | 现代纯 JS 替代：配套源 **`luci-app-poweroffdevice`**（纯 JS + ubus），或直接 SSH/ttyd 执行 `poweroff` |
| **全能推送PushBot** | `pushbot` | `3.60-r1` | `luci-app-pushbot` | 旧 Lua | ⚠️ 旧 Lua 推送脚本 | **🔄 有更好替代品** | 现代替代：Docker 部署 **`Apprise`** / **`Gotify`** / **`Bark`** 或简单 Webhook 脚本 |
| **qBittorrent下载器** | `qbittorrent` | `4.6.7-r1` | `qBittorrent-static`, `luci-app-qbittorrent`, `luci-i18n-qbittorrent-zh-cn` | 旧 Lua / 独立服务 | ⚠️ 版本滞后 (4.6.7) | **🐳 按需手动 Docker (Compose) 装** | 有 BT 下载需求建议直接 Docker Compose 部署上游最新 `5.x` 镜像 |
| **qBittorrent增强版** | `qbittorrent-ee` | `4.6.7.10-r2` | `qBittorrent-EE`, `luci-app-qbittorrent-ee`, `luci-i18n-qbittorrent-ee-zh-cn` | 旧 Lua / 独立服务 | ⚠️ 版本滞后 (4.6.7) | **🐳 按需手动 Docker (Compose) 装** | 同上，直接 Docker 部署最新镜像 |
| **奇游联机宝加速器** | `qiyougamebooster` | `1.2.0-r1` | `qiyougamebooster`, `luci-i18n-qiyougamebooster-zh-cn`, `luci-app-qiyougamebooster` | 旧 Lua | ❌ 闭源收费加速器 | **❌ 不推荐** | 商业主机游戏加速器 |
| **Rclone** | `rclone` | `1.4.1-r4` | `rclone`, `rclone-ng`, `rclone-webui-react`, `luci-app-rclone`, `luci-i18n-rclone-zh-cn` | 旧 Lua | ⚠️ 旧 Lua 壳(核心在官方源) | **🔄 有更好替代品** | 现代纯 JS 替代：官方核心 `rclone`（内置官方中文 `rclone-web` 前端）+ 配套源自研纯 JS **`luci-app-rclone`** |
| **实时流量** | `rtbwmon` | `1.1.0-r1` | `luci-app-rtbwmon`, `luci-i18n-rtbwmon-zh-cn` | 旧 Lua | ⚠️ 老旧 Lua 流量监控 | **🔄 有更好替代品** | 现代替代：配套源 **`bandix`** / **`bandix-plus`**（eBPF + 纯 JS） |
| **rtp2httpd** | `rtp2httpd` | `3.17.2-r1` | `rtp2httpd`, `luci-app-rtp2httpd`, `luci-i18n-rtp2httpd-zh-cn` | 纯 JS | ✅ 活跃 + 纯 JS | **📦 按需手动 apk add 安装** | 目前 OpenWrt 上最现代高效的 IPTV 组播/RTSP/FCC 转发方案（配套源已收录 25.12 `.apk`） |
| **微信推送ServerChan** | `serverchan` | `2.01.3-r9` | `luci-app-serverchan` | 旧 Lua | ⚠️ Lean 旧 Lua | **🔄 有更好替代品** | 现代替代：Docker **`Apprise`** / **`Bark`** 或 Webhook |
| **Socat端口转发** | `socat` | `2025.06.09-r1` | `luci-app-socat`, `luci-i18n-socat-zh-cn` | 旧 Lua | ⚠️ 旧 Lua 端口转发 | **🔄 有更好替代品** | 现代纯 JS 替代：官方 `socat` + 配套源纯 JS **`luci-app-socat`**，或一站式 **`Lucky`** |
| **SunPanel导航页** | `sunpanel` | `1.3.1-r8` | `luci-i18n-sunpanel-zh-cn`, `sunpanel`, `luci-app-sunpanel` | 旧 Lua 壳 + 现代独立 WebUI | ⚠️ 旧 Lua 壳(本体现代) | **🐳 按需手动 Docker (Compose) 装** | 优秀自托管导航页，直接 Docker Compose 部署上游最新镜像 |
| **多线多拨** | `syncdial` | `2.1-r28` | `luci-app-mwan3helper`, `luci-i18n-mwan3helper-zh-cn`, `luci-app-syncdial` | 旧 Lua / 独立服务 | ⚠️ 运营商多拨 | **❌ 不推荐** | 绝大多数宽带运营商已封禁单线多拨 |
| **系统便利工具** | `systools` | `1.1.1-r1` | `luci-app-systools`, `luci-i18n-systools-zh-cn` | 旧 Lua | ⚠️ 旧 Lua 运维脚本箱 | **📦 按需手动 apk add 安装** | 一次性排障工具箱，不建议常驻，遇问题时临时使用 |
| **Tailscale（已废弃）** | `tailscale` | `0.0.6-r2` | `tailscaled`, `luci-app-tailscaler` | 旧 Lua / 独立服务 | ❌ 官方已标废弃 | **🔄 有更好替代品** | 现代替代：官方 `tailscale` 核心 + 配套源最新纯 JS **`luci-app-tailscale`**（基于 `Tokisaki-Galaxy` 上游 `v4.x`） |
| **Transmission** | `transmission` | `4.0.6-r4` | `transmission-daemon-openssl`, `transmission-web-control`, `luci-app-transmission`, `luci-i18n-transmission-zh-cn` | 纯 JS | ⚠️ 仅多打包旧 Web 主题 | **📦 按需手动 apk add 安装** | 直接从 OpenWrt 官方源 `apk add transmission-daemon luci-app-transmission`（纯 JS），或 Docker 部署 |
| **UPS电源管理** | `ups-manager` | `1.0.1-r1` | `luci-app-ups-manager` | 纯 JS | ✅ 现代纯 JS | **📦 按需手动 apk add 安装** | 有 USB UPS 设备时可选，界面比官方 `nut` 更直观 |
| **UU游戏加速器** | `uugamebooster` | `14.2.2-r1` | `uugamebooster`, `luci-i18n-uugamebooster-zh-cn`, `luci-app-uugamebooster` | 旧 Lua | ❌ 闭源收费加速器 | **❌ 不推荐** | 商业游戏加速器 |
| **VirtualDog虚拟机** | `virtualdog` | `1.0.3-r1` | `luci-app-virtualdog`, `virtualdog` | 旧 Lua | ⚠️ 易有云虚拟化封装 | **🔄 有更好替代品** | 替代方案：标准 Docker **`qemux/qemu`** 容器，或底层部署 Proxmox VE |
| **KMS服务器** | `vlmcsd` | `1113-r4` | `luci-i18n-vlmcsd-zh-cn`, `luci-app-vlmcsd`, `vlmcsd` | 旧 Lua | ⚠️ iStore 为旧 Lua 版 | **🔄 有更好替代品** | 有局域网 KMS 需求时，推荐安装配套源收录的现代纯 JS 版 **`vlmcsd`** + **`luci-app-vlmcsd`** |
| **FTP服务器** | `vsftpd` | `3.0.5-r1` | `vsftpd-alt`, `luci-app-vsftpd`, `luci-i18n-vsftpd-zh-cn` | 旧 Lua | ⚠️ 旧 Lua + 明文协议 | **🔄 有更好替代品** | FTP 已过时；替代方案：基底自带的加密 **`SFTP`** 与 **`Samba4`** |
| **MAC地址生成器** | `wan-mac` | `1.0.1-r20230405` | `luci-app-wan-mac`, `luci-i18n-wan-mac-zh-cn` | 纯 JS | ✅ 纯 JS(功能重复) | **🔄 有更好替代品** | 原生 LuCI **`网络 → 接口 → 设备 → 配置 → MAC 地址`** 已内置此功能 |
| **简单网络管控** | `webcontrol` | `1.2-r20240119` | `luci-app-timecontrol`, `luci-app-control-weburl`, `luci-app-control-webrestriction` | 旧 Lua / 独立服务 | ⚠️ 3 个老旧 Lua 捆绑 | **🔄 有更好替代品** | 现代纯 JS 替代：配套源 **`luci-app-timecontrol`**（fw4/nftables 定时上网管控）+ **`luci-app-adguardhome2`**（DNS 级过滤） |
| **迅雷快鸟** | `xlnetacc` | `1.0.5-r4` | `luci-app-xlnetacc`, `luci-i18n-xlnetacc-zh-cn` | 旧 Lua | ❌ 停服/失效商业加速 | **❌ 不推荐** | 迅雷快鸟多数地区已停服或失效 |
| **ZeroTier** | `zerotier` | `1.3.0-r1` | `zerotier`, `luci-app-zerotier`, `luci-i18n-zerotier-zh-cn` | 旧 Lua | ⚠️ iStore 为旧 Lua 壳(核心在官方源) | **🔄 有更好替代品** | 推荐官方 `zerotier` 核心 + 配套源纯 JS **`luci-app-zerotier`**；新部署异地组网更推荐 **`Tailscale`** + **`luci-app-tailscale`** 或 **`WireGuard`** |

---

## 四、通用软件分层管理建议

为了让 OpenWrt / iStoreOS 25.12 长期保持干净、可控、易升级，建议将全部软件按以下三层彻底解耦：

1. **固件基底层 (`/rom`)**：仅保留系统底座、全套硬件驱动、容器平台、基础文件共享与极少数纯 JS 系统运维工具（详见 [`package-audit-25.12.md`](package-audit-25.12.md)），**不焊死业务应用**。
2. **原生 `apk` 软件层 (`/overlay`)**：
   - 路由与网络级服务（如 DNS、组网、穿透、流量监控、IPTV 转发）优先通过 **OpenWrt 25.12 官方源**、**本仓库配套签名 `kmods` 源** 与 **预置的统一 EC 签名 `openwrt-25.12-feed` 自定义源**（已采用 `2` 后缀零重名避让，无需 `@tag` 即可在 LuCI 网页与 `apk` 命令行直接安装和升级）按需安装；
   - 对于官方源滞后或缺失的常用软件，通过 OpenWrt 25.12 SDK + GitHub Actions/Pages 自动构建并统一 EC 签名发布 `packages.adb`，实现原生 `apk update && apk upgrade` 一键追新。
3. **容器应用层 (Docker / Compose)**：媒体中心、相册、网盘服务端、下载器、笔记、密码库、导航面板、AI 工具等全部交给 Docker Compose 隔离部署，与路由器系统彻底解耦。
