# Recovery test plan

## Git history
1. Trigger a controlled configuration collection.
2. Confirm the expected configuration file is present in the local repository.
3. Confirm the change is committed.
4. Push to GIT01 using the documented transport.
5. Confirm the remote commit and repository integrity.

## Restore exercise
1. Select a known-good historical commit.
2. Export the target configuration from that commit.
3. Review and sanitize the file.
4. Restore only in the isolated lab using the device's supported procedure.
5. Verify device state and record the result.

## Persistence exercise
Reboot Debian, OPNsense, and GIT01 one at a time. After each reboot, verify interfaces, routes, forwarding, firewall rules, container health, Git access, and repository integrity.

Do not use production configurations or devices for the initial recovery exercise.
