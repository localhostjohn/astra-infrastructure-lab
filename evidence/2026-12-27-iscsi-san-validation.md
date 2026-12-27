# iSCSI SAN validation — 27 December 2026

**Scope:** Single-user personal ASTRA Hyper-V lab.  
**Evidence source:** Maintainer-provided console outputs and screenshots from the actual guided build; sanitised transcription rather than an independent rerun. Live IP addresses, host/domain names, IQNs, disk identifiers and credentials are omitted or replaced. The outcomes, observed capacities, ports and timings are retained. No employer systems or data were involved.

## Acceptance register

| Test | Observed evidence | Result |
| --- | --- | --- |
| SAN-01 Ubuntu deployment | Ubuntu Server 24.04.5 LTS booted on Hyper-V; targetcli-fb installed; initial tree had no targets or backstores. | PASS |
| SAN-02 Separate block device | Linux lsblk showed 25 GiB OS disk with boot/LVM partitions, and separate 10 GiB disk with no filesystems or mount points. Read-only wipefs -n returned no signatures. Stable WWN symlink matched the latter. | PASS |
| SAN-03 Network separation | Dedicated Hyper-V Private switch, static server and client addresses on a distinct /24, no storage default gateway, client DNS registration disabled. Initial Windows routes showed no conflicting connected storage subnet. | PASS (configuration); negative isolation/forwarding test not run |
| SAN-04 Target and mapping | targetcli created block object lun01 using stable WWN path, one iSCSI target, TPG1, LUN 0 and only dedicated portal. LUN0 mapped to backing object. | PASS |
| SAN-05 Configuration persistence | saveconfig succeeded; after a graceful SAN restart, targetcli ls showed same backstore, LUN0, explicit authentication policy and portal. Initial port was incorrect; repaired later. | PASS (pre-client configuration only) |
| SAN-06 TCP reachability | Windows ping initially passed, TCP 3260 failed; server ss/targetcli revealed 32560. Corrected portal to 3260. Subsequent Test-NetConnection reported ASTRA-SAN interface, storage source IP and TcpTestSucceeded True. | PASS after correction |
| SAN-07 Initiator authentication | Windows initiator IQN obtained from its Configuration tab. Explicit node ACL and mapped LUN 0 created; per-ACL CHAP configured. After rejected attempts and correction, Windows Targets reported Connected at 16:34 UTC. | PASS (one-way CHAP, authorised client) |
| SAN-08 Disk presentation | Windows Get-Disk showed Disk 1: LIO-ORG lun01, iSCSI, 10,737,418,240 bytes, RAW, Online, IsOffline False; separate Disk 0 SAS/GPT/80 GiB remained untouched. | PASS |
| SAN-09 Client storage provisioning | Disk 1 refreshed to GPT/Healthy; partition 2, drive E:, 9.98 GiB basic. Format-Volume returned NTFS, Fixed, Healthy, OK, 9.95 GiB free. | PASS |
| SAN-10 Data integrity | 24-byte test file created locally, copied to SAN volume, two SHA-256 hashes identical. | PASS |
| SAN-11 Clean shutdown | Maintainer confirmed completion of graceful shutdown instructions after Windows client release, followed by SAN and DC. | Reported; restart/data persistence not yet tested |
| SAN-12 Reconnect and verify stored file | No post-mount disconnect/reconnect or subsequent boot performed in this session. | NOT RUN |
| SAN-13 Unauthorised initiator denial | ACL/CHAP configured; bad/invalid credentials caused login failures, but an independently controlled unauthorised initiator test has not been performed. | NOT RUN |
| SAN-14 Failover / performance / backup | No cluster, multipath, failover, throughput, redundancy or backup restore tests performed. | NOT RUN |

## Chronological troubleshooting

| UTC time (approximate checkpoints) | Symptom / observation | Diagnosis and action |
| --- | --- | --- |
| 11:25–12:12 | Created Ubuntu VM, installed target tools, changed to private switch and attached new 10 GiB VHDX. | Separate SCSI disk added rather than replacing OS disk; boot and login confirmed. |
| 14:27–15:20 | New disk blank, storage NIC had link but no IPv4. Netplan draft contained two interface stanzas after a spelling error. | Corrected the actual interface name, removed mistaken stanza, configured static IP and verified with ip -br addr. |
| 15:22–15:42 | Built block backstore, target, mapped LUN 0, portal, saved configuration. | Stable WWN used; disabled default wildcard portal; no auto generated ACLs; CHAP required. |
| 15:44–15:47 | DC startup failed with 0x800705AA and 4 GiB requested; host Task Manager showed only 3.5 GiB available. | Reduced DC startup RAM temporarily to 2 GiB; all three VMs then showed Running. No AD failure inferred. |
| 15:50–15:56 | Added a second Windows NIC without replacing the domain NIC; source IP and interface verified. Ping succeeded but TCP 3260 failed. | Distinguished L3 network reachability from service-port availability. |
| 15:58–16:07 | SAN console became unresponsive; reconnected console and attempted alternate TTY without success. | Graceful Hyper-V shutdown succeeded; after restart, saved configuration survived. ss -lnt and targetcli ls showed listener on TCP 32560. Removed only the incorrect portal, created standard TCP 3260, retested successfully. Cause of console unresponsiveness itself not established. |
| 16:08–16:34 | Discovered target; initial CHAP logon rejected invalid length (17 characters exceeded the 16-byte maximum). A subsequent valid-length attempt returned authentication failure and reconnecting. | Corrected the lab secret to a Windows-compatible length, verified the configured username and secret privately, disconnected the stale attempt, retried with explicit settings. Connected confirmed. The exact cause of the later authentication mismatch was not isolated beyond correction and clean retry. |
| 16:36–16:38 | Disk 1 iSCSI RAW, initial Initialise-Disk return still RAW; fresh enumeration showed GPT. | Created new partition and NTFS volume on verified LUN only, wrote and read test data and verified integrity. |
| 16:43 | Maintainer reported lab shutdown complete. | Client-first orderly shutdown requested; no post-shutdown recovery test claimed. |

These are checkpoint timestamps, not measured continuous working time or a formal recovery-time objective.

## Integrity evidence — passed

At 16:37 UTC a disposable file was created on local temporary storage and copied to the iSCSI-backed NTFS volume. It was confirmed as 24 bytes. Sanitised transcription:

~~~text
Algorithm: SHA256
Local reference: 93E04DFD82A1FC6F41A5FE5780B072FCF47AC4CB0851030DE84759535C726727
SAN copy:        93E04DFD82A1FC6F41A5FE5780B072FCF47AC4CB0851030DE84759535C726727
Result: MATCH
~~~

The matching hashes demonstrate intact file content after copying to and reading from the mounted SAN LUN. They do not demonstrate retained data across an iSCSI interruption, background backup, a restore, or performance under concurrent load.

## Next bounded validation session

1. Start the SAN and Windows client in safe order; confirm the private listener and authenticated connection. Re-identify the expected existing GPT/NTFS LUN. Do not initialise, repartition or format an existing disk.
2. After closing anything using the volume, safely offline the verified SAN disk and disconnect the specific target. Reconnect with correct authentication, bring only the verified disk online if required, then hash the original stored file. Pass only when it matches the reference digest above.
3. In a separate controlled test, verify an unauthorised initiator or deliberately incorrect CHAP login is denied and the known authorised initiator remains able to connect. Document only observed results.
4. Record start/end timestamps, any errors and rollback. Restore the authorised connection if required; do not weaken the target security policy just to obtain a passing test.
5. Once the single-client path is fully validated, consider a separate storage-redundancy/Windows failover-clustering experiment. This document does not claim clustering competence.

See the [build and operations runbook](../docs/storage/iscsi-san-lab.md). Public documentation uses illustrative identifiers and addresses under [repository security policy](../SECURITY.md).
