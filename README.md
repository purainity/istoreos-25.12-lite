# iStoreOS 25.12 Lite (x86_64 EFI)

基于官方 `istoreos/istoreos`（`istoreos-25.12` 分支）与官方 `x86_64_efi` `config.seed` 裁剪构建的**通用精简版**固件，使用 GitHub Actions 云编译，不掺杂个人配置。

## 裁剪策略

- **剔除**：
  - `linkease`（易有云闭源组件）
  - `ddnsto`（闭源内网穿透）
  - `unishare` + `webdav2`
  - `davfs2`（WebDAV 客户端挂载）
  - `cifs-mount` + `kmod-fs-cifs`（CIFS 客户端挂载）
  - `oaf` / `appfilter`（应用过滤）
  - `ddns`（动态域名）
  - `nfs`（NFS 服务端与客户端）
  - `modem`（4G/5G 蜂窝模块、ModemManager、QMI/MBIM/NCM、ADB 拨号）
- **保留**：
  - iStoreOS 核心特性：QuickStart、Sandbox 沙箱、iStore 商店与系统备份还原、安全 `sysupgrade`
  - 文件共享与存储：`samba4`、`wsdd2`、`mergerfs`、`diskman`、`hd-idle`
  - 网络与容器：`upnp`、`dockerd`、`docker-compose`、`dockerman (JS)`、`dnsmasq-full`、`kmod-nft-tproxy/socket`、`ttyd`
  - 通用 x86 硬件驱动（有线/无线/USB 网卡、核显、KVM/VFIO 等）

## 使用方法

1. 在 GitHub 上新建一个仓库（公开或私有均可），把本目录推送上去：
   ```bash
   cd istoreos-25.12-lite
   git remote add origin https://github.com/<你的用户名>/istoreos-25.12-lite.git
   git push -u origin main
   ```
2. 打开仓库的 **Actions** → 选择 **Build iStoreOS 25.12 Lite (x86_64 EFI)** → 点击 **Run workflow**。
3. 编译完成（首次约 1.5 小时，后续有 `dl/` 缓存会更快）后，在 **Releases** 或 **Artifacts** 下载 `*-squashfs-combined-efi.img.gz`。
4. 解压 `.img` 后放入 Docker QEMU（`qemux/qemu`）中挂载 `/boot.img`（`DISK_DISABLE=Y` + `--tmpfs /storage:size=64m`）直接验证。
