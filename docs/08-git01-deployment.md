# GIT01 deployment

## Role

GIT01 is the isolated Git storage host in VLAN 160 at `10.77.60.2/28`. It stores the remote configuration repository and should accept only the required Git transport from the Oxidized collection host.

## Network

- Address: `10.77.60.2/28`.
- Connected gateway: `10.77.60.1`.
- Specific return route: `172.30.40.0/28` via `10.77.60.1`.
- No default route is intended in this lab design.

Temporary route:
```bash
sudo ip route add 172.30.40.0/28 via 10.77.60.1
```

Use `git/git01-netplan.example.yaml` as a persistence reference. Replace the interface name and validate the file before applying it.

## Git service

Create a dedicated, non-interactive Git account and a bare repository. Restrict its SSH key to the required Git operation and repository path. Exact forced-command configuration depends on the SSH and Git deployment model; review it before enabling.

## Storage

LUKS2 encryption is a planned storage control, not configured by the examples in this repository. Document the unlock process, recovery-key custody, and reboot availability before relying on encrypted storage. Do not store recovery keys beside the encrypted volume.

## Validation

- Confirm GIT01 can receive the intended Oxidized-initiated SSH connection.
- Confirm a new connection initiated by GIT01 to Oxidized or Cisco devices is blocked.
- Confirm Git push and clone/pull behavior for the intended account.
- Test repository integrity and restoration from a known commit.
