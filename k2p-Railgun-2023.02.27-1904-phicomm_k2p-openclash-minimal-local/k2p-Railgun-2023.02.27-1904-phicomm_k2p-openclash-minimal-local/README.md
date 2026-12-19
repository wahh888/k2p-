# Railgun K2P OpenClash Minimal Firmware

This project builds an ImmortalWrt firmware for the Phicomm K2P with the OpenClash LuCI interface for Clash subscription import and LAN traffic management.

## Build contents

- Target: Phicomm K2P, ramips/mt7621.
- OpenClash: pinned to the commit for `v0.45.87-beta`.
- Included: OpenClash, SmartDNS, TurboACC, WireGuard, certificates, and basic network tools.
- Removed: SSR, ShadowsocksR, Xray configuration entries, DNS2Socks, DNS2TCP, IPT2Socks, Microsocks, PDNSD, UDPX, VLMCSd, UPnP, Wake-on-LAN, and DDNS components.
- The source revision and GitHub Actions are pinned. The remote SSH action was removed from the build workflow.

## Local build

The firmware must be compiled in a Linux environment. Windows users can install WSL2 Ubuntu:

```powershell
wsl --install -d Ubuntu
```

Inside Ubuntu, install the build dependencies:

```bash
sudo apt update
sudo apt install -y build-essential asciidoc binutils bzip2 gawk gettext git libncurses5-dev libz-dev patch python3 unzip zlib1g-dev lib32gcc1 libc6-dev-i386 flex uglifyjs gcc-multilib g++-multilib p7zip-full msmtp libssl-dev texinfo libglib2.0-dev xmlto qemu-utils upx libelf-dev autoconf automake libtool autopoint device-tree-compiler antlr3 gperf swig
```

Place the project where WSL can access it, then run this from the project root:

```bash
chmod +x build-local.sh
./build-local.sh
```

The script pins the ImmortalWrt and OpenClash commits, downloads the packages, builds the firmware, and checks the image size. The output is under `.build/immortalwrt/bin/targets/`. Use the file containing `phicomm_k2p-squashfs-sysupgrade.bin` for the router.
## Usage

1. Upload the project to your own GitHub repository.
2. Open `Actions -> Build Railgun for Phicomm K2P` and run the workflow manually.
3. Download the firmware artifact or Release files containing `phicomm_k2p`.
4. Flash `squashfs-sysupgrade.bin` through Breed or another K2P bootloader.
5. After boot, connect through LAN to `192.168.2.1` and set the root password in LuCI.
6. Open `Services -> OpenClash`, download the Clash.Meta (Mihomo) core, import a Clash subscription, and enable the service.

The first boot clears the default root password and disables Dropbear SSH. Enable Dropbear manually in system services after the initial LuCI setup if SSH access is needed.

## Security review

- The build uses the pinned ImmortalWrt commit `f684e4f47e97713b1af6424ffcdea0d75c413cf0`.
- OpenClash uses the pinned commit `dd9af916fa16a91335f79b8fb7abb48adde9fa24`.
- GitHub Actions are referenced by full commit values, and the remote SSH debug step was removed.
- The project files contain no subscription URL, access token, private key, or hard-coded proxy account.
- UPnP, VLMCSd, UDPX, and Dropbear are disabled by default to reduce exposed services.

K2P has limited flash storage. The workflow checks that firmware files are generated and blocks K2P images at or above 15 MiB. Back up the original firmware, EEPROM, and partition information in Breed before flashing.

## Note

The first installation should be performed from the bootloader. The router will regenerate its configuration after flashing, so the previous router settings must be entered again.
