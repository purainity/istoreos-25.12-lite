# iStoreOS 25.12 Lite (x86_64 EFI)

基于官方 `istoreos/istoreos`（`istoreos-25.12` 分支）与官方 `x86_64_efi` `config.seed` 裁剪构建的**通用精简基底版**固件，使用 GitHub Actions 云编译，不掺杂个人配置，严格不打包闭源组件和旧 Lua 冗余插件。

## 裁剪与增补策略（详见 [`docs/package-audit-25.12.md`](docs/package-audit-25.12.md)）

- **剔除**：
  - 闭源商业系：`linkease`、`ddnsto`、`unishare` + `webdav2`
  - 冗余/过时/旧 Lua：`luci-app-ota`、`luci-app-filetransfer` + `luci-lib-fs`、`davfs2`、`cifs-mount` + `kmod-fs-cifs`、`oaf` / `appfilter`、`ddns`、`nfs`、`modem`（4G/5G/ADB 拨号）、`sstp`、`strace`、`perl` + `lm-sensors-detect`
- **新增官方纯 JS 基底套件（零旧 Lua、不引入第三方源）**：
  - `luci-app-filemanager`（官方纯 JS 文件管理器）
  - `luci-app-uhttpd`（Web 后台端口/HTTPS 配置）
- **保留**：
  - iStoreOS 核心特性：QuickStart、Sandbox 沙箱、iStore 商店与系统完整备份还原、安全 `sysupgrade`
  - 文件共享与存储：`samba4`、`wsdd2`、`mergerfs`、`diskman`、`hd-idle`、`ntfs3-mount`
  - 网络与容器：`upnp`、`relayd`、`wireguard`、`dockerd`、`docker-compose`、`dockerman (JS)`、`dnsmasq-full`、`kmod-nft-tproxy/socket`、`ttyd`
  - 通用 x86 全套硬件驱动与微码（有线/Wi-Fi 无线/USB 网卡、Intel/AMD 核显与 SR-IOV、KVM/VFIO）

- **开箱即用签名软件源（彻底解决 25.12 `kmods` 404 问题）**：
  - 编译时开启 `CONFIG_ALL_KMODS=y`（仅以 `=m` 编译，不增大固件体积），产物由仓库 EC 私钥统一签名并发布至本仓库 GitHub Pages；
  - 固件内置对应签名公钥（`/etc/apk/keys/custom-25.12-feed.pem`），首次开机自动将 `distfeeds.list` 的 `kmods` 源指向本仓库 Pages，并预置同账号下的 `openwrt-25.12-feed` 自定义源（均加入 `sysupgrade` 保留清单）。

## 使用方法

1. 在 GitHub 上新建一个公开仓库，推送本目录：
   ```bash
   cd istoreos-25.12-lite
   git remote add origin https://github.com/<你的用户名>/istoreos-25.12-lite.git
   git push -u origin main
   ```
2. （推荐，启用签名 `kmods` 源）在仓库 **Settings → Secrets and variables → Actions** 添加 `APK_SIGNING_KEY`（EC `prime256v1` 私钥 PEM，建议与配套 `openwrt-25.12-feed` 共用同一把私钥），并在 **Settings → Pages** 将 Source 设为 **GitHub Actions**。
3. 打开仓库的 **Actions** → 选择 **Build iStoreOS 25.12 Lite (x86_64 EFI)** → 点击 **Run workflow**。
4. 编译完成后，在 **Releases** 或 **Artifacts** 下载 `*-squashfs-combined-efi.img.gz`，配套 `kmods` 源将自动部署到 `https://<你的用户名>.github.io/istoreos-25.12-lite/`。
5. 解压 `.img` 后放入 Docker QEMU（`qemux/qemu`）中挂载 `/boot.img`（`DISK_DISABLE=Y` + `--tmpfs /storage:size=64m`）直接验证。
