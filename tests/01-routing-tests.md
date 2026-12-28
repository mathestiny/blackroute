# Routing test plan

| Test | Command / observation | Expected |
|---|---|---|
| Debian forwarding | `sysctl net.ipv4.ip_forward` | `1` |
| Docker bridge | `ip addr show br-oxidized` | `172.30.40.1/28` |
| Container route | `docker exec oxidized ip route` | Default via `172.30.40.1` |
| OPNsense route | Route table | `172.30.40.0/28` via `10.77.40.2` |
| GIT01 return route | `ip route get 172.30.40.2` | Via `10.77.60.1` |
| GIT01 default route | `ip route show default` | None, per this design |

Record actual outputs, date, software versions, and any deviations in a separate sanitized test report.
