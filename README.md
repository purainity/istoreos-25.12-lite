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

## 使用方法

1. 在 GitHub 上新建一个公开仓库，推送本目录：
   ```bash
   cd istoreos-25.12-lite
   git remote add origin https://github.com/<你的用户名>/istoreos-25.12-lite.git
   git push -u origin main
   ```
2. 打开仓库的 **Actions** → 选择 **Build iStoreOS 25.12 Lite (x86_64 EFI)** → 点击 **Run workflow**。
3. 编译完成后，在 **Releases** 或 **Artifacts** 下载 `*-squashfs-combined-efi.img.gz`。
4. 解压 `.img` 后放入 Docker QEMU（`qemux/qemu`）中挂载 `/boot.img`（`DISK_DISABLE=Y` + `--tmpfs /storage:size=64m`）直接验证。
