# Security controls

## Identity and access

- Use dedicated read-only accounts on network devices wherever supported.
- Use a separate Git service account with repository-scoped access.
- Keep administrative access separate from collection traffic.
- Rotate credentials and keys according to the lab's documented process.

## Network controls

- Keep collection, device management, and storage in separate VLANs.
- Permit only required TCP/22 flows from Oxidized.
- Deny new sessions from GIT01 to other zones.
- Preserve the original container source address; do not rely on NAT as a substitute for routing.
- Log and review denied traffic during validation.

## Secrets and data handling

Never commit:
- Passwords, API tokens, private keys, or recovery keys.
- Real network-device configurations.
- Sensitive topology exports or unredacted packet captures.
- Host-specific `.env` files.

Use sanitized examples and inspect every commit before pushing.

## Storage and recovery

LUKS2 is proposed for GIT01 storage. Define key custody, unlock responsibility, backup of recovery material, and boot-time behavior. Encryption at rest does not replace repository backups or access control.

## Change management

Record tested software versions, configuration changes, test results, and rollback steps. Re-test after routing, firewall, Docker, or host updates.
