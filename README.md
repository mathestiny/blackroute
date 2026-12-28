# BLACKROUTE

**Network configuration backup, automation and recovery lab**

PNETLab · Oxidized · Docker · Debian · OPNsense · Git

BLACKROUTE is a reproducible lab for collecting network-device configurations, transporting them across segmented networks, and retaining versioned copies in Git.

## Objectives

- Simulate a routed enterprise-style network in PNETLab.
- Collect Cisco device configurations with Oxidized over SSH.
- Run Oxidized in a Docker bridge network without source NAT.
- Enforce least-privilege traffic flows with OPNsense.
- Store collected configurations on a separate Ubuntu Git server.
- Validate routing, source-IP preservation, segmentation, and recovery.

## Lab topology

| Segment | Network | Gateway | Role |
|---|---|---|---|
| VLAN 140 | `10.77.40.0/28` | `10.77.40.1` | Oxidized host transit |
| VLAN 150 | `10.77.50.0/28` | `10.77.50.1` | Network-device management |
| VLAN 160 | `10.77.60.0/28` | `10.77.60.1` | Git storage |
| Docker bridge | `172.30.40.0/28` | `172.30.40.1` | Oxidized container |
| Admin network | `192.168.250.0/24` | Lab-dependent | Temporary administration |

### Address plan

| Node | Address |
|---|---|
| OPNsense VLAN 140 | `10.77.40.1/28` |
| Debian Docker host | `10.77.40.2/28` |
| Docker bridge | `172.30.40.1/28` |
| Oxidized container | `172.30.40.2/28` |
| OPNsense VLAN 150 | `10.77.50.1/28` |
| R01 | `10.77.50.11/28` |
| SW01 | `10.77.50.12/28` |
| OPNsense VLAN 160 | `10.77.60.1/28` |
| Ubuntu GIT01 | `10.77.60.2/28` |
| Windows admin | `192.168.250.1/24` |
| PNETLab | `192.168.250.2/24` |
| Debian admin NIC | `192.168.250.3/24` |

These are documentation/example addresses. Replace them if they overlap with an existing environment.

## Architecture

1. **PNETLab** hosts the virtual topology and test nodes.
2. **OPNsense** routes between the collection, device-management, and Git VLANs and applies interface-level firewall policy.
3. **Debian** runs Docker and forwards traffic between the Docker bridge and VLAN 140.
4. **Oxidized** uses the container address `172.30.40.2` to connect to managed devices over SSH.
5. **GIT01** stores the collected repository in the isolated Git segment.

The intended design is routed, not NATed. OPNsense should see the Oxidized source as `172.30.40.2`, not the Debian host address `10.77.40.2`.

## Routing requirements

- Oxidized default gateway: `172.30.40.1`.
- Debian host default route: `10.77.40.1`.
- OPNsense route: `172.30.40.0/28` via `10.77.40.2`.
- GIT01 return route: `172.30.40.0/28` via `10.77.60.1`.
- Debian IPv4 forwarding enabled.
- Docker bridge masquerading disabled for this network.
- No outbound NAT rule may translate the Docker subnet.

See [routing design](docs/04-routing-design.md) before deploying.

## Repository map

- `docker/` — Compose deployment example.
- `oxidized/` — sanitized application configuration example.
- `debian/` — host routing and firewall reference.
- `git/` — GIT01 network example and repository setup.
- `opnsense/` — routing and firewall policy.
- `docs/` — design, deployment, and security notes.
- `tests/` — verification and recovery procedures.
- `diagrams/` — topology diagram assets.

## Deployment sequence

1. Build the topology in PNETLab and configure VLAN interfaces.
2. Configure OPNsense gateways, static routes, and ordered firewall rules.
3. Configure Debian forwarding and the Docker bridge.
4. Configure GIT01's return route and Git repository.
5. Deploy Oxidized and configure device credentials outside Git.
6. Run the routing and segmentation tests.
7. Test a configuration change, commit, and restore procedure.

## Security boundaries

- Never commit device credentials, private keys, real device configurations, or production addressing.
- Use dedicated, read-only device accounts where supported.
- Use SSH host-key verification; do not disable strict checking to make collection succeed.
- Restrict management access to the exact device addresses and required ports.
- GIT01 should not initiate connections to the device-management or Oxidized networks.
- Treat screenshots and packet captures as potentially sensitive evidence.
- Review all example commands and interface names before running them.

## Status

This repository is a lab blueprint and configuration reference. It is not a turnkey installer. Interface names, software versions, Oxidized model settings, SSH authentication, and OPNsense rules must be adapted and validated in the target lab.

## License

No license has been assigned yet. All rights remain with the respective authors unless a license is added.
