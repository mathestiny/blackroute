# Validation and rollback

## Pre-change checks

1. Export or otherwise back up the current lab configurations.
2. Record current routes, firewall rules, Docker networks, and interface addresses.
3. Confirm console or out-of-band access before changing routing.
4. Confirm the Docker subnet does not overlap another route.

## Validation sequence

1. Confirm Debian forwarding is enabled.
2. Confirm the Docker bridge and container addresses.
3. Confirm the container default route points to `172.30.40.1`.
4. Confirm OPNsense has a route to `172.30.40.0/28` via `10.77.40.2`.
5. Confirm GIT01 has the specific return route.
6. Test SSH from Oxidized to each permitted destination.
7. Capture packets and verify source-IP preservation.
8. Test prohibited new sessions from GIT01.
9. Verify Oxidized collection and Git version history.
10. Restore a previous configuration in a controlled test.

See the individual test plans under `tests/`.

## Rollback principles

- Keep console access to OPNsense and Debian.
- Change one routing or firewall component at a time.
- Save the previous configuration before applying changes.
- If connectivity is lost, revert the last change from console or out-of-band access.
- Remove temporary routes only after the persistent replacement has been verified.
- Do not flush all firewall rules or disable Docker firewall management as a generic recovery step.

## Reboot persistence

Reboot Debian, OPNsense, and GIT01 separately. After each reboot, re-check interfaces, routes, forwarding, firewall rules, container health, and Git access.
