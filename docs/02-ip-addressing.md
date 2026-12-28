# IP addressing plan

All addresses below are lab examples. Confirm that they do not overlap with networks already in use.

| VLAN / segment | Network | Gateway | Purpose |
|---|---|---|---|
| VLAN 140 | `10.77.40.0/28` | `10.77.40.1` | Debian host transit |
| VLAN 150 | `10.77.50.0/28` | `10.77.50.1` | Cisco management |
| VLAN 160 | `10.77.60.0/28` | `10.77.60.1` | Git storage |
| Docker bridge | `172.30.40.0/28` | `172.30.40.1` | Oxidized container |
| Admin | `192.168.250.0/24` | Lab-dependent | Temporary management |

## Node assignments

| Node | Interface / role | Address |
|---|---|---|
| OPNsense | VLAN 140 | `10.77.40.1/28` |
| Debian | VLAN 140 NIC | `10.77.40.2/28` |
| Docker bridge | `br-oxidized` | `172.30.40.1/28` |
| Oxidized | Container | `172.30.40.2/28` |
| OPNsense | VLAN 150 | `10.77.50.1/28` |
| R01 | Management | `10.77.50.11/28` |
| SW01 | Management | `10.77.50.12/28` |
| OPNsense | VLAN 160 | `10.77.60.1/28` |
| GIT01 | Management | `10.77.60.2/28` |
| Windows admin | Temporary admin | `192.168.250.1/24` |
| PNETLab | Temporary admin | `192.168.250.2/24` |
| Debian | Admin NIC | `192.168.250.3/24` |

## Addressing rules

- Do not assign the network address or broadcast address to a host.
- Keep the Docker subnet unique across the lab and any connected networks.
- Do not configure a default gateway on GIT01 if the intended policy is no general outbound access; use the documented return route only.
- Record actual PNETLab interface mappings separately from this logical plan.
