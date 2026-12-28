# BLACKROUTE - Final Project Report

> **Project status:** Documentation and design baseline consolidated. The GitHub rollback exercise and evidence package are committed to the repository. The Oxidized/GIT01 workflow described here remains a design and lab-execution plan unless a section is explicitly marked as simulated. Simulated evidence is not proof of live network operation.

## 1. Executive summary

BLACKROUTE is an isolated network-lab project for practicing controlled network-device configuration backup, Git versioning, fault recovery, and validation. The intended workflow uses Oxidized to retrieve device configurations, a local Git repository to version snapshots, and a separate Git push to a Git server (GIT01).

The repository contains the architecture and validation documentation, example configuration files, a rollback exercise, and a clearly labelled synthetic evidence package. The exercise demonstrates the expected sequence of baseline capture, a controlled SSH-access fault, recovery through an independent console path, and a subsequent configuration check.

**Important distinction:** the repository's sample R01 configuration and evidence transcripts are illustrative. They were not collected from a live device. No claim is made that Oxidized, GIT01, the PNETLab nodes, firewall rules, or the end-to-end network path have passed live acceptance testing.

## 2. Objectives and scope

### Objectives

- Design an isolated, segmented lab for network automation and configuration backup.
- Use Oxidized as the configuration-polling component.
- Keep a local Git history of retrieved configurations.
- Transfer approved commits to a separate Git server.
- Demonstrate how a faulty management ACL can interrupt polling.
- Define a recovery procedure that does not depend on the failed SSH path.
- Document repeatable tests, expected results, and operational limitations.

### In scope

- PNETLab-based logical network design.
- OPNsense routing and segmentation policy.
- Debian host and Docker networking for Oxidized.
- Cisco-style device configuration examples.
- Ubuntu-based Git storage host.
- Git history, recovery procedure, and validation criteria.

### Out of scope

- Production deployment or production-device changes.
- Claims of a completed live Oxidized collection or remote push.
- Storage-encryption implementation verification.
- Security certification or a claim that the proposed firewall policy is production-ready.

## 3. Logical architecture

The lab is designed around separate management, collection/transit, and Git-storage networks. PNETLab management connectivity is separate from the isolated lab networks.

| Segment | Purpose | Network | Gateway |
|---|---|---|---|
| VLAN 140 | Oxidized collection / Debian transit | 10.77.40.0/28 | 10.77.40.1 |
| VLAN 150 | Network-device management | 10.77.50.0/28 | 10.77.50.1 |
| VLAN 160 | Git storage | 10.77.60.0/28 | 10.77.60.1 |
| Docker bridge | Oxidized container network | 172.30.40.0/28 | 172.30.40.1 |

### Intended addressing

| Component | Address |
|---|---|
| OPNsense VLAN 140 | 10.77.40.1/28 |
| Debian Oxidized host | 10.77.40.2/28 |
| Docker bridge gateway | 172.30.40.1/28 |
| Oxidized container | 172.30.40.2/28 |
| OPNsense VLAN 150 | 10.77.50.1/28 |
| R01 | 10.77.50.11/28 |
| SW01 | 10.77.50.12/28 |
| OPNsense VLAN 160 | 10.77.60.1/28 |
| GIT01 | 10.77.60.2/28 |

These are the project's intended lab addresses. Confirm actual interface assignments and routes in the running lab before applying configurations.

### Traffic flow

1. Oxidized in the Docker bridge initiates SSH connections to managed devices in VLAN 150.
2. Debian forwards routed traffic between the Docker bridge and the lab transit network.
3. OPNsense applies the inter-VLAN policy.
4. Oxidized initiates a separate SSH/Git transport connection to GIT01 when remote synchronization is performed.
5. Return traffic is permitted through stateful firewall tracking for connections initiated by Oxidized.

The intended design does not source-NAT the Docker subnet. On the device-management side, the expected source address is therefore 172.30.40.2. Verify this with packet capture; do not assume the observed source address.

## 4. Component responsibilities

| Component | Responsibility |
|---|---|
| PNETLab | Hosts the logical network devices and lab topology |
| OPNsense | Routes between lab VLANs and enforces segmentation |
| Debian host | Runs Docker and provides the routed path for the container subnet |
| Oxidized container | Polls supported network devices and writes configuration snapshots |
| R01 / SW01 | Example managed network devices |
| GIT01 | Hosts a remote bare Git repository for configuration history |
| GitHub repository | Stores project documentation, examples, and synthetic exercise artifacts |

The GitHub repository is the project source and documentation repository. It is not the same thing as the proposed GIT01 remote used by the lab's Oxidized workflow.

## 5. Oxidized and Git workflow

The intended operational sequence is:

1. Oxidized connects to a device using its configured management protocol and credentials.
2. Oxidized retrieves the current configuration.
3. Oxidized's Git output stores changes in its **local** Git repository and creates commits when tracked content changes.
4. A separate synchronization mechanism pushes local commits to the bare repository on GIT01.
5. Operators inspect history and compare a snapshot with a known-good revision when recovery is required.

**Local commit and remote push are separate operations.** Configuring Oxidized's Git output does not, by itself, prove that commits are being pushed to GIT01. The push mechanism must be implemented and tested separately, using a dedicated Git identity, protected SSH key material, strict host-key verification, and visible failure handling.

A Git commit is content-based. If the restored device configuration is identical to an already stored snapshot, a subsequent poll may produce no new commit. Successful recovery should therefore be demonstrated by checking the live device configuration and comparing it with the known-good revision, not by expecting a new commit unconditionally.

## 6. Rollback exercise

The repository's exercise uses three illustrative R01 states:

- **Baseline:** the SSH ACL permits the intended Oxidized source address, 172.30.40.2.
- **Fault injection:** the ACL is changed to permit a different source address, interrupting Oxidized's SSH access.
- **Recovery:** the known-good ACL entry is restored through the device console or another independent management path.

The repository stores the example configuration and the exercise procedure. The fault is deliberately chosen to illustrate an important limitation of polling-based backup:

**If the fault prevents Oxidized from connecting, Oxidized cannot collect and commit the faulty configuration.** A missing poll or failed SSH session is not a backup of the inaccessible state. The independent console path is required to recover the device.

A Git checkout, revert, or export changes files in the repository; it does not automatically change the running device. To restore a device, an operator must review the known-good file and apply the configuration through an authorized management path, then verify the result.

Do not save an intentionally broken management ACL to startup configuration unless console recovery has been confirmed and is available.

## 7. Security design

The repository's policy documents describe the following intended controls:

- Permit only the Oxidized container to initiate SSH to the explicitly managed devices.
- Permit only the required Oxidized-to-GIT01 Git transport.
- Block unrelated traffic from the Oxidized subnet.
- Prevent GIT01 from initiating connections to managed devices or the Oxidized subnet.
- Keep PNETLab management access separate from the isolated lab data networks.
- Use a dedicated, minimally privileged Git account on GIT01.
- Keep private SSH keys out of Git, container images, and published artifacts.
- Verify the GIT01 SSH host key through a trusted channel before enabling strict host-key checking.
- Pin the Oxidized container image to a verified version or digest rather than relying on a floating `latest` tag.
- Review Docker-managed firewall rules and confirm that no unintended masquerading changes the source address.
- Define and test the GIT01 encrypted-storage unlock and reboot process before treating storage encryption as operational.

These are design requirements, not verified security outcomes. Firewall direction, rule order, state handling, Docker firewall behavior, and routing must be tested in the actual environment.

## 8. Validation plan

The following checks form the live-lab acceptance plan. Record actual command output, timestamps, device identity, and test result when executing them. Do not copy the synthetic evidence files as if they were live results.

| Area | Acceptance check |
|---|---|
| Addressing | Confirm each interface has the intended address and mask |
| Routing | Confirm Debian, container, OPNsense, and GIT01 have the intended routes |
| Forwarding | Confirm IPv4 forwarding is enabled on Debian |
| Docker NAT | Confirm the Docker subnet is not unintentionally masqueraded |
| Source address | Capture traffic and confirm devices see 172.30.40.2 as the SSH source |
| Device access | Confirm Oxidized can reach R01 and SW01 on TCP/22 |
| Git access | Confirm the designated Git identity can reach GIT01 on TCP/22 |
| Segmentation | Confirm GIT01 cannot initiate traffic to devices or the Oxidized subnet |
| Internet isolation | Confirm GIT01 has no unintended Internet path |
| Local history | Confirm a real Oxidized poll creates or updates the expected local repository content |
| Remote synchronization | Confirm the separate push process transfers commits to GIT01 |
| Recovery | Restore the known-good configuration using the independent console path |
| Post-recovery | Confirm device configuration and a subsequent Oxidized poll match the known-good state |
| Persistence | Reboot relevant hosts separately and verify routes, services, and policy persist |

A timeout alone does not establish that a firewall rule blocked traffic. Correlate test results with firewall logs, state tables, and packet captures.

## 9. Evidence integrity and project status

The repository includes a synthetic evidence package under `evidence/`, including a representative session transcript, Git history, configuration comparison, and validation report.

All command output, timestamps, commit identifiers, and PASS results in those evidence files are **SIMULATED**. They illustrate expected behavior and documentation format. They are not measurements from PNETLab, a live network device, an actual Oxidized process, an SSH session, or GIT01.

### Status summary

| Deliverable | Status |
|---|---|
| Project architecture and design documentation | Present in repository |
| Example configuration and policy files | Present in repository |
| Oxidized/Git rollback procedure | Documented |
| Synthetic rollback evidence | Present and labelled |
| Live Oxidized polling | Not verified by this report |
| Live Git push to GIT01 | Not verified by this report |
| Live firewall and routing acceptance tests | Not verified by this report |
| Live device recovery | Not verified by this report |

## 10. Risks and limitations

- Polling-based backup cannot capture a device state that it cannot reach.
- Local Git history and remote Git synchronization can diverge if the push process fails.
- An incorrect route or unintended NAT can invalidate source-based firewall policy.
- Docker may manage firewall rules independently of the host's intended policy; inspect the effective ruleset.
- A Git snapshot is not a complete device recovery plan unless the operator knows how to apply and validate it.
- Example interface names, mount paths, image tags, and configuration syntax must be checked against the actual installed software versions.
- The design requires independent console access for recovery from management-plane lockout.
- Synthetic evidence must remain separate from real test records.

## 11. Recommended implementation sequence

1. Review the current repository documentation and confirm the intended IP plan against the live PNETLab topology.
2. Verify Debian forwarding, Docker bridge addressing, routes, and absence of unintended source NAT.
3. Configure and validate OPNsense routes and least-privilege firewall rules.
4. Confirm SSH reachability from the Oxidized container to each managed device and to GIT01.
5. Configure Oxidized using the actual container version, mount paths, device credentials, and supported model definitions.
6. Verify local configuration retrieval and local Git commits.
7. Implement and test a separate remote-push mechanism to GIT01.
8. Capture a real baseline and protect the recovery path.
9. Perform controlled fault injection with console access ready.
10. Restore the known-good configuration, verify the live device, and run a post-recovery collection.
11. Store actual logs and validation records separately from the synthetic examples.
12. Test persistence after controlled reboots and document any deviations.

## 12. Conclusion

BLACKROUTE provides a documented design and a reproducible framework for learning network configuration versioning and recovery. Its GitHub materials establish the intended architecture, workflow, rollback procedure, and evidence format. The next milestone is live execution and collection of independently verifiable test results. Until those tests are performed, the simulated evidence must not be represented as operational proof.
