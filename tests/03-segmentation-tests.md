# Segmentation test matrix

Run from the stated source node. Clear relevant firewall states between tests where necessary. Use logs and captures to identify the rule responsible; a timeout alone does not prove which rule blocked traffic.

| Source | Destination | Protocol | Expected |
|---|---|---|---|
| Oxidized `172.30.40.2` | R01 `10.77.50.11` | TCP/22 | Allow |
| Oxidized `172.30.40.2` | SW01 `10.77.50.12` | TCP/22 | Allow |
| Oxidized `172.30.40.2` | GIT01 `10.77.60.2` | TCP/22 | Allow if SSH transport is used |
| GIT01 `10.77.60.2` | R01 / SW01 | Any | Block |
| GIT01 `10.77.60.2` | Oxidized `172.30.40.2` | Any new session | Block |
| GIT01 `10.77.60.2` | Internet | Any | Block by intended no-default-route policy |
| Unauthorized zone | GIT01 | Any | Block |

Test return packets for an established Oxidized-initiated SSH session separately from new GIT01-originated sessions.
