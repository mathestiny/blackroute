#!/usr/bin/env bash
set -euo pipefail

echo "== IPv4 forwarding =="
sysctl net.ipv4.ip_forward

echo
echo "== Host routes =="
ip -4 route

echo
echo "== Docker bridge =="
ip -4 addr show br-oxidized || true

echo
echo "== NAT rules (iptables, if available) =="
if command -v iptables >/dev/null 2>&1; then
  sudo iptables -t nat -S
else
  echo "iptables not installed"
fi

echo
echo "== nftables ruleset (if available) =="
if command -v nft >/dev/null 2>&1; then
  sudo nft list ruleset
else
  echo "nft not installed"
fi

echo
echo "Review output manually. This script makes no changes."
