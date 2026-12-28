# OPNsense policy checklist

This file is a human-applied policy reference, not an API payload.

## Required routing

- [ ] VLAN 140 gateway to Debian: `10.77.40.2`.
- [ ] Static route `172.30.40.0/28` through that gateway.
- [ ] No outbound NAT translation for `172.30.40.0/28`.

## VLAN 140 rules, in order

- [ ] Pass Oxidized `172.30.40.2` to R01 `10.77.50.11`, TCP/22.
- [ ] Pass Oxidized `172.30.40.2` to SW01 `10.77.50.12`, TCP/22.
- [ ] Pass Oxidized `172.30.40.2` to GIT01 `10.77.60.2`, TCP/22, if SSH Git transport is used.
- [ ] Block remaining traffic from `172.30.40.0/28`.

## VLAN 160 rules, in order

- [ ] Block GIT01 to Cisco management addresses, any protocol.
- [ ] Block GIT01 to the Oxidized subnet, any protocol.
- [ ] Block GIT01 to all other destinations, any protocol.

Stateful return traffic for an established allowed connection should be tested separately from a new session initiated by GIT01.

## Validation

- [ ] Review interface assignment and rule order.
- [ ] Review firewall logs during positive and negative tests.
- [ ] Verify state table behavior.
- [ ] Confirm source address preservation on VLAN 150.
- [ ] Save a configuration backup before and after changes.
