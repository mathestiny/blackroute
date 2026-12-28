# OPNsense routing and firewall policy

This is a policy specification, not an importable OPNsense configuration. Apply rules in the GUI or through a separately reviewed automation workflow.

## Routing

1. Create a gateway on VLAN 140 using Debian `10.77.40.2`.
2. Add a static route for `172.30.40.0/28` through that gateway.
3. Confirm the route is active and does not conflict with another route.
4. Ensure no outbound NAT rule translates `172.30.40.0/28`.

## Aliases

| Alias | Contents |
|---|---|
| `OXIDIZED_CONTAINER` | `172.30.40.2` |
| `OXIDIZED_SUBNET` | `172.30.40.0/28` |
| `CISCO_DEVICES` | `10.77.50.11`, `10.77.50.12` |
| `GIT01` | `10.77.60.2` |
| `SSH_PORT` | TCP/22 |

## VLAN 140 ingress policy

Order rules from most specific to most general:

1. Pass `OXIDIZED_CONTAINER` to R01 (`10.77.50.11`), TCP/22.
2. Pass `OXIDIZED_CONTAINER` to SW01 (`10.77.50.12`), TCP/22.
3. Pass `OXIDIZED_CONTAINER` to GIT01 (`10.77.60.2`), TCP/22, only if the Git transport design uses SSH.
4. Block `OXIDIZED_SUBNET` to any destination, any protocol.

Do not add a broad allow rule above the block.

## VLAN 160 ingress policy

The objective is to prevent GIT01 from initiating sessions to other zones while allowing replies to an established Oxidized-initiated SSH session through state tracking.

1. Block GIT01 to `CISCO_DEVICES`, any protocol.
2. Block GIT01 to `OXIDIZED_SUBNET`, any protocol.
3. Block GIT01 to any destination, any protocol.

Review the actual rule order and state table behavior on the installed OPNsense release. A stateful firewall normally permits return packets for an established allowed flow; verify this with packet captures and logs rather than assuming.

## VLAN 150

Do not add broad rules that allow managed devices to initiate connections to the collection or storage zones. Permit only management and administration flows that are explicitly required by the lab.

## Validation

- Inspect firewall logs for each expected pass and block.
- Clear relevant states between tests where appropriate.
- Test new GIT01-originated connections separately from replies to established SSH sessions.
- Confirm the source IP seen on VLAN 150 is `172.30.40.2`.
