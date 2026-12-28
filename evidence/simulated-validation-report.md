# BLACKROUTE - Oxidized/Git rollback validation report

<badge>SIMULATED EVIDENCE - NOT A LIVE TEST</badge>

## 1. Scope

This report models a backup, fault, recovery, and verification workflow for router R01.

- R01 management address: `10.77.50.11`
- Oxidized container address: `172.30.40.2`
- GIT01 address: `10.77.60.2`
- Illustrative remote: `ssh://git@10.77.60.2/srv/git/blackroute-configs.git`
- Illustrative local repository: `/var/lib/oxidized/configs`

**No PNETLab node, router, switch, Debian host, Oxidized process, or GIT01 server was accessed during preparation of this report.** All results below are synthetic examples.

## 2. Simulated change history

| Sequence | Event | Expected repository effect |
|---|---|---|
| 1 | Collect known-good R01 configuration | Initial snapshot committed |
| 2 | Change permitted SSH source to an incorrect address | A commit is possible only if the poller can still collect the changed configuration |
| 3 | Poll while ACL blocks Oxidized | Collection fails; no faulty snapshot is available from polling |
| 4 | Restore ACL through console | Device access is restored |
| 5 | Collect configuration again | If content matches the baseline, Git reports no content change |

The existing repository exercise also contains a separate illustrative fault-state commit. That history is a teaching artifact; it does not prove that Oxidized collected the fault state.

## 3. Simulated validation matrix

| Test | Expected outcome | Demonstration status |
|---|---|---|
| Oxidized SSH collection to R01 | Successful configuration retrieval | PASS - simulated |
| Local Git snapshot | New baseline commit exists | PASS - simulated |
| Push to GIT01 | Remote branch receives commit | PASS - simulated |
| ACL blocks Oxidized | SSH collection fails | PASS - simulated |
| Recovery via console | Known-good ACL restored | PASS - simulated |
| Post-recovery collection | R01 config retrieved | PASS - simulated |
| Config comparison | Recovered content equals baseline | PASS - simulated |
| Real device execution | Requires PNETLab run | NOT TESTED |

## 4. Important Git behavior

Git stores content versions. It does not create a new commit merely because a recovery action occurred. If the recovered configuration is byte-for-byte identical to the last committed version, the working tree remains clean and no new commit is required.

A separate synthetic fault snapshot can be committed for demonstration, but a real Oxidized poll cannot capture a configuration during a period when the access list prevents SSH access.

## 5. Acceptance criteria for a real lab run

Do not mark these criteria complete until tested in PNETLab:

- [ ] Confirm the actual Oxidized container and repository paths.
- [ ] Confirm SSH host-key verification for R01 and GIT01.
- [ ] Capture a real baseline from R01.
- [ ] Verify the baseline commit in Oxidized's local Git repository.
- [ ] Verify the remote commit in GIT01's bare repository.
- [ ] Perform the ACL fault only in the isolated lab.
- [ ] Recover through console or another verified management path.
- [ ] Collect again and compare the recovered configuration with the baseline.
- [ ] Save real command output and timestamps separately from this synthetic report.

## 6. Conclusion

The example demonstrates the intended Git version-control and recovery logic. It is not evidence of successful live network automation, device backup, SSH connectivity, or remote repository operation.
