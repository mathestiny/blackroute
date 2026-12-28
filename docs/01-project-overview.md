# Project overview

## Purpose

BLACKROUTE demonstrates a segmented configuration-backup workflow. It combines a virtual lab, routed container networking, firewall policy, configuration collection, and Git version history.

## Scope

Included:
- PNETLab-based topology and repeatable validation.
- Oxidized collection over SSH.
- Docker bridge networking with source NAT disabled.
- OPNsense inter-VLAN routing and least-privilege filtering.
- A separate Git storage host.
- Recovery and rollback exercises.

Not included:
- Production-ready hardening for every platform.
- Automated OPNsense provisioning.
- A guarantee that every network-device model works with the sample Oxidized configuration.
- Storage encryption automation or unattended LUKS unlocking.

## Roles

| Component | Responsibility |
|---|---|
| PNETLab | Virtual topology and test execution |
| OPNsense | Routing, stateful filtering, segmentation |
| Debian host | Docker runtime and IPv4 forwarding |
| Oxidized | Device configuration collection |
| Ubuntu GIT01 | Git repository storage |
| Admin workstation | Controlled administration and evidence capture |

## Success criteria

- OPNsense observes source address `172.30.40.2` for Oxidized-originated sessions.
- Only explicitly permitted SSH flows are initiated by Oxidized.
- GIT01 cannot initiate sessions to the device-management or Oxidized networks.
- A collected configuration is versioned and can be restored from Git.
- Tests are repeated after host and firewall reboots.
