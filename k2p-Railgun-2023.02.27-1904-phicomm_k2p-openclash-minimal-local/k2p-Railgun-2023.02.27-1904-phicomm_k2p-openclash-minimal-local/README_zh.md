# Railgun K2P OpenClash 精简固件

此项目构建面向斐讯 K2P 的 ImmortalWrt 固件，预装 OpenClash 管理界面，用于导入 Clash 订阅并管理局域网设备的代理流量。

## 构建内容

- 目标设备：Phicomm K2P，ramips/mt7621。
- OpenClash：固定到 `v0.45.87-beta` 对应提交。
- 保留：OpenClash、SmartDNS、TurboACC、WireGuard、证书和基本网络工具。
- 移除：SSR、ShadowsocksR、Xray 配置项、DNS2Socks、DNS2TCP、IPT2Socks、Microsocks、PDNSD、UDPX、VLMCSd、UPnP、远程唤醒和动态域名组件。
- 构建源码和 GitHub Actions 均固定版本，构建流程移除了远程 SSH 操作。

## 本地构建

本项目需要在 Linux 环境中编译。Windows 用户可以先安装 WSL2 Ubuntu：

```powershell
wsl --install -d Ubuntu
```

进入 Ubuntu 后安装编译依赖：

```bash
sudo apt update
sudo apt install -y build-essential asciidoc binutils bzip2 gawk gettext git libncurses5-dev libz-dev patch python3 unzip zlib1g-dev lib32gcc1 libc6-dev-i386 flex uglifyjs gcc-multilib g++-multilib p7zip-full msmtp libssl-dev texinfo libglib2.0-dev xmlto qemu-utils upx libelf-dev autoconf automake libtool autopoint device-tree-compiler antlr3 gperf swig
```

把项目目录放到 WSL 可访问的路径后，在项目根目录运行：

```bash
chmod +x build-local.sh
./build-local.sh
```

脚本会固定下载 ImmortalWrt 和 OpenClash 的指定提交，完成依赖下载、编译和固件大小检查。生成的固件位于 `.build/immortalwrt/bin/targets/`，选择文件名带有 `phicomm_k2p-squashfs-sysupgrade.bin` 的文件刷入路由器。
## 使用方法

1. 将项目文件上传到自己的 GitHub 仓库。
2. 打开 `Actions -> Build Railgun for Phicomm K2P`，手动运行工作流。
3. 从工作流产物或 Release 下载带有 `phicomm_k2p` 的固件文件。
4. 使用 Breed 或其他 K2P Bootloader 刷写 `squashfs-sysupgrade.bin`。
5. 路由器启动后通过 LAN 访问 `192.168.2.1`，在 LuCI 中先设置 root 密码。
6. 打开“服务 -> OpenClash”，下载 Clash.Meta（Mihomo）内核，导入 Clash 订阅并启用服务。

首次启动会清空 root 的默认密码并停用 Dropbear SSH。完成 LuCI 初始设置后，如需 SSH，可在系统服务中手动启用 Dropbear。

## 安全检查结果

- 构建源码使用固定提交 `f684e4f47e97713b1af6424ffcdea0d75c413cf0`。
- OpenClash 使用固定提交 `dd9af916fa16a91335f79b8fb7abb48adde9fa24`。
- GitHub Actions 使用完整提交值调用，并移除了远程 SSH 调试步骤。
- 项目文件不包含订阅地址、访问令牌、私钥或硬编码代理账户。
- 默认关闭 UPnP、VLMCSd、UDPX 和 Dropbear，减少局域网服务暴露。

K2P 的闪存容量有限。工作流会在编译后检查固件文件是否生成，并阻止达到 15 MiB 的 K2P 固件镜像；刷写前请在 Breed 中备份原厂固件、EEPROM 和分区信息。

## 说明

K2P 固件需要从 Bootloader 进行首次刷写。刷写后配置文件会重新生成，原有路由器设置需要重新配置。
