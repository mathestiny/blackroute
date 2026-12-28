# Oxidized → Git → rollback exercise

> **Status: simulated Git history.** The R01 snapshots in this branch were authored for a lab demonstration. They were not collected by Oxidized and were not applied to a live router.

## What this exercise demonstrates

The branch contains three successive commits to the same tracked R01 configuration:

1. Baseline: SSH access permits the Oxidized container at `172.30.40.2`.
2. Fault: the permit entry is changed to `172.30.40.99`, so Oxidized at `172.30.40.2` no longer matches the access list.
3. Recovery: the known-good permit entry is restored.

This is a repository-history simulation. The actual device rollback must be performed through the device console or another management path if the bad ACL blocks SSH.

## Important distinction

Oxidized's Git output commits collected configuration changes to its **local Git repository**. That does not automatically mean the commits have been pushed to GIT01. A separate authenticated Git transport or scheduled push is required.

The example Oxidized output repository in this project is:

```text
/root/.config/oxidized/configs.git
```

Confirm the actual path and whether the repository is bare before using the commands below.

## 1. Prepare GIT01

On Ubuntu GIT01 (`10.77.60.2`), install Git and OpenSSH server:

```bash
sudo apt update
sudo apt install -y git openssh-server
sudo systemctl enable --now ssh
sudo adduser --disabled-password --gecos "" git
sudo install -d -o git -g git -m 0750 /srv/git
sudo -u git git init --bare /srv/git/blackroute-configs.git
```

Use a dedicated SSH key for the Oxidized push identity. Install only its **public** key in `/home/git/.ssh/authorized_keys`; keep the private key on the Debian/Oxidized host and never commit it.

On GIT01, prepare the SSH directory:

```bash
sudo install -d -o git -g git -m 0700 /home/git/.ssh
sudo touch /home/git/.ssh/authorized_keys
sudo chown git:git /home/git/.ssh/authorized_keys
sudo chmod 0600 /home/git/.ssh/authorized_keys
```

Add the public key to `authorized_keys` using a secure administrative method. Do not paste a private key into this repository.

## 2. Verify local Oxidized Git output on Debian

Run these commands on the Debian host. Adjust the path if your Compose volume maps the repository elsewhere.

```bash
sudo docker exec oxidized sh -lc 'ls -la /root/.config/oxidized'
sudo docker exec oxidized sh -lc 'git -C /root/.config/oxidized/configs.git status'
sudo docker exec oxidized sh -lc 'git -C /root/.config/oxidized/configs.git log --oneline -5'
```

If Git is not installed in the container, inspect the mounted repository from the Debian host instead. Do not assume the container path is also the host path.

## 3. Add GIT01 as a remote

On the machine that can access the local Oxidized Git repository, configure SSH key authentication and verify the host key first.

```bash
ssh-keyscan -H 10.77.60.2
```

Review the returned host-key fingerprint against a trusted value obtained from GIT01 before adding it to `known_hosts`. Do not blindly trust an unverified scan.

Then add the remote to the local Oxidized repository:

```bash
git -C /path/to/oxidized/configs.git remote add origin \
  ssh://git@10.77.60.2/srv/git/blackroute-configs.git
git -C /path/to/oxidized/configs.git remote -v
```

If `origin` already exists, inspect it and use `git remote set-url origin ...` instead of adding a duplicate.

Test SSH and push access as the same operating-system identity that will run the push:

```bash
ssh -T git@10.77.60.2
git -C /path/to/oxidized/configs.git push -u origin HEAD
```

The path `/path/to/oxidized/configs.git` is a placeholder. Replace it with the real host-side path. If the repository is inside the container, either run the Git commands inside the container with a securely mounted key and known_hosts file, or expose the persistent repository to a host-side push job. Do not copy private keys into the image.

## 4. Controlled fault injection on R01

Use the R01 console, not an SSH session that could be cut off by the test. Confirm the baseline first:

```text
show access-lists OXIDIZED-SSH
show running-config | section line vty
```

The baseline ACL should permit `172.30.40.2`. Save a baseline collection in Oxidized and confirm the local Git commit and remote push.

Then introduce the fault:

```text
configure terminal
ip access-list standard OXIDIZED-SSH
no permit host 172.30.40.2
permit host 172.30.40.99
end
```

This intentionally prevents the Oxidized container at `172.30.40.2` from matching the VTY access list. Do not save this broken state to startup-config unless you have a verified console recovery path.

Trigger an Oxidized collection. The SSH collection should fail while the ACL is broken, so Oxidized may not be able to capture the broken configuration. This is an important limitation: a polling-based backup tool cannot retrieve a configuration from a device it can no longer reach.

## 5. Restore R01 through the console

On the R01 console:

```text
configure terminal
ip access-list standard OXIDIZED-SSH
no permit host 172.30.40.99
permit host 172.30.40.2
end
show access-lists OXIDIZED-SSH
```

Verify SSH connectivity from the Oxidized container, then trigger another collection. The resulting config should match the known-good baseline.

If the fault did not block management access and Oxidized successfully collected it, the Git history should contain the changed snapshot. If it did block access, the fault state must be documented from the console; it cannot be claimed as an Oxidized-collected snapshot.

## 6. Git-based configuration restore

To inspect and export a previous known-good configuration from a repository:

```bash
git log --oneline -- path/to/R01
git show <KNOWN_GOOD_COMMIT>:path/to/R01 > /tmp/R01.known-good
```

Review the exported file before applying it. Restore through the console or a separate management path. Do not pipe an unreviewed historical configuration directly into a production device.

After restoration, run a fresh Oxidized collection and verify the device's current configuration. A Git revert of the backup repository is not itself a device rollback; it only changes repository history.

## 7. Acceptance criteria

- [ ] Oxidized can SSH to R01 and SW01 using dedicated least-privilege credentials.
- [ ] A baseline configuration is collected and committed locally.
- [ ] The local repository has a remote pointing to GIT01.
- [ ] A push from the actual Oxidized execution identity succeeds.
- [ ] The intentional ACL fault is applied from the console.
- [ ] The test records whether Oxidized could still collect the fault state.
- [ ] The known-good ACL is restored through the console.
- [ ] SSH collection succeeds again.
- [ ] A post-recovery collection is committed and pushed.
- [ ] The repository and device state are verified independently.

## Security notes

Use only isolated lab devices and sanitized configurations. Do not commit credentials, private keys, production configurations, or real public IP information. Protect the Git server with SSH key authentication and restrict the `git` account to the required repository operations where practical.
