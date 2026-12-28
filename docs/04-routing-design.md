# Routing design

## Required routes

| Device | Destination | Next hop |
|---|---|---|
| Oxidized container | Default route | `172.30.40.1` |
| Debian host | Default route | `10.77.40.1` |
| OPNsense | `172.30.40.0/28` | `10.77.40.2` |
| GIT01 | `172.30.40.0/28` | `10.77.60.1` |

The OPNsense static route requires a gateway object pointing to Debian's VLAN 140 address. The GIT01 route is a specific return route, not a general default route.

## Debian forwarding

Enable IPv4 forwarding persistently using the file in `debian/sysctl-routing.conf`. Apply it with `sysctl --system` after reviewing the file.

Confirm:
```bash
sysctl net.ipv4.ip_forward
ip route
ip addr show br-oxidized
```

Expected forwarding value: `net.ipv4.ip_forward = 1`.

## Docker bridge

The Compose network assigns `172.30.40.1/28` to the bridge and `172.30.40.2/28` to the container. Bridge masquerading is disabled with Docker's bridge option. Confirm the effective firewall/NAT rules on the host; do not assume the Compose declaration alone proves there is no other NAT rule.

## GIT01 return route

Temporary route:
```bash
sudo ip route add 172.30.40.0/28 via 10.77.60.1
ip route get 172.30.40.2
```

For persistence, use the Netplan example in `git/git01-netplan.example.yaml`, replacing the interface name with the actual NIC and validating the YAML before applying it.

## Source-IP acceptance test

When Oxidized connects to R01 on TCP/22, the packet observed on OPNsense VLAN 150 must have:
- Source: `172.30.40.2`
- Destination: `10.77.50.11`
- Protocol: TCP
- Destination port: 22

If the observed source is `10.77.40.2`, investigate source NAT and forwarding rules before proceeding.
