# Debian and Docker routing

## Host prerequisites

- Debian host has a VLAN 140 interface configured as `10.77.40.2/28`.
- Host default route points to `10.77.40.1`.
- Docker Engine and Compose plugin are installed from a trusted source.
- IPv4 forwarding is enabled.
- Host firewall policy permits only the required forwarded traffic.

## Enable forwarding

Review `debian/sysctl-routing.conf`, then apply:
```bash
sudo sysctl --system
sysctl net.ipv4.ip_forward
```

## Deploy the bridge

Review `docker/docker-compose.yml` and set a verified, pinned Oxidized image version before deployment. Confirm that `172.30.40.0/28` is unused.

```bash
docker compose config
docker compose up -d
docker network inspect oxidized_net
docker exec oxidized ip route
```

Expected bridge gateway: `172.30.40.1`. Expected container address: `172.30.40.2`.

## NAT and forwarding checks

Inspect the active firewall backend and rules:
```bash
sudo iptables -t nat -S
sudo nft list ruleset
```

The effective rules must not masquerade traffic sourced from `172.30.40.0/28`. Docker may manage firewall rules; do not disable Docker firewall management globally as a shortcut.

The `DOCKER-USER` chain may be relevant on an iptables-based Docker installation. Its availability and interaction with nftables depend on the host configuration. Build and test a narrow policy for the actual backend; do not paste unreviewed rules into a remote host.

## Packet capture

On the VLAN 140 interface:
```bash
sudo tcpdump -ni <vlan140-interface> 'host 10.77.50.11 and tcp port 22'
```

On OPNsense VLAN 150, capture the same test. The source must remain `172.30.40.2`.
