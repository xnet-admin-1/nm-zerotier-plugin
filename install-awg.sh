#!/bin/bash
set -e

echo "Installing AmneziaWG NetworkManager plugin..."

# Install plugin service
install -m 755 nm-amneziawg-service /usr/libexec/nm-amneziawg-service

# Install NM VPN service file
install -m 644 nm-amneziawg-service.name /usr/lib/NetworkManager/VPN/nm-amneziawg-service.name

# Install D-Bus policy
install -m 644 nm-amneziawg-service.conf /etc/dbus-1/system.d/nm-amneziawg-service.conf

# Ensure amneziawg-go and awg tools are present
if ! command -v amneziawg-go &>/dev/null; then
    echo "ERROR: amneziawg-go not found in PATH. Install it first."
    exit 1
fi
if ! command -v awg-quick &>/dev/null; then
    echo "ERROR: awg-quick not found in PATH. Install amneziawg-tools first."
    exit 1
fi

mkdir -p /etc/amnezia/amneziawg

# Reload D-Bus
systemctl reload dbus

echo "Done. Create a connection with:"
echo "  nmcli connection add type vpn vpn-type amneziawg con-name awg0 \\"
echo "    vpn.data 'interface-name=awg0, address=10.8.0.2/32, dns=1.1.1.1, mtu=1420, endpoint=vpn.xnet.ngo:51820, peer-public-key=<KEY>, allowed-ips=0.0.0.0/0\\, ::/0, persistent-keepalive=0, jc=7, jmin=10, jmax=1000, s1=128, s2=56, h1=..., h2=..., h3=..., h4=...' \\"
echo "    vpn.secrets 'private-key=<KEY>, preshared-key=<KEY>'"
