# Network architecture

## Logical traffic path

Oxidized (`172.30.40.2`) sends SSH traffic to a managed device or GIT01. The Docker bridge gateway is the Debian host at `172.30.40.1`. Debian forwards the original packet through its VLAN 140 interface (`10.77.40.2`) to OPNsense (`10.77.40.1`). OPNsense routes it to VLAN 150 or VLAN 160.

Return traffic is routed back to the Docker subnet through OPNsense and Debian. No source NAT should occur.

## Trust zones

- Collection zone: Docker subnet `172.30.40.0/28`.
- Transit zone: VLAN 140.
- Device zone: VLAN 150.
- Storage zone: VLAN 160.
- Administration zone: temporary admin network.

## Design constraints

- The Docker subnet must be routable from OPNsense.
- The Debian host must forward packets and permit the required forwarded traffic.
- OPNsense must have a route back to the Docker subnet through Debian.
- GIT01 must have a return route to the Docker subnet through OPNsense.
- Firewall rules must be applied on the interface where the traffic enters OPNsense.
- Stateful return traffic for an allowed connection is distinct from a new connection initiated by the destination.

## Evidence

Capture traffic on Debian's VLAN 140 interface and on OPNsense VLAN 150. For a test SSH connection, confirm the source address remains `172.30.40.2`.
