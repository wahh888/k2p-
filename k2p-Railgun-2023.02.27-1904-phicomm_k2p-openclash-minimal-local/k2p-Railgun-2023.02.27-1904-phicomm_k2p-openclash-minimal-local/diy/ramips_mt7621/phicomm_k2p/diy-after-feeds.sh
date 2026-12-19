#!/bin/bash
set -eu

# Use a clear product name in LuCI.
sed -i 's/ImmortalWrt/Railgun/g' package/base-files/files/bin/config_generate

# Enable 802.11r fast transition for the K2P radio driver.
sed -i 's/FtSupport=0/FtSupport=1/g' package/kernel/mt-drivers/mt_wifi/files/mt7615.1.2G.dat
sed -i 's/FtSupport=0/FtSupport=1/g' package/kernel/mt-drivers/mt_wifi/files/mt7615.1.5G.dat

# Disable bridge netfilter hooks that cause unnecessary processing on this router.
sed -i "/exit 0/i\\echo 'net.bridge.bridge-nf-call-arptables=0' >> /etc/sysctl.conf\\necho 'net.bridge.bridge-nf-call-ip6tables=0' >> /etc/sysctl.conf\\necho 'net.bridge.bridge-nf-call-iptables=0' >> /etc/sysctl.conf" package/emortal/default-settings/files/99-default-settings
