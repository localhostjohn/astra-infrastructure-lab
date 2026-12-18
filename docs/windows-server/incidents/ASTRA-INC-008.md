# ASTRA-INC-008 — Partial system-state backup failure

**18 December 2026 | Open; root cause unconfirmed, recovery retest outstanding.**

## Impact and timeline

The post-CR-014 system-state backup was started at 20:56:39. At 21:14:53 (about 18 minutes later), Windows Server Backup reported completion with errors; the command reported system-state failure. The earlier 17 December and 18 December pre-change catalogue versions still list System State as a recovery type. The third version lists volumes, files and applications only. Current directory state is not protected by a newly verified system-state backup; no restore is proven.

| Evidence | Observation |
|---|---|
| Backup error | `0x80070015` (device not ready) while reading a WinSxS component ServiceManifest.xml |
| Backup Event 24 | Fresh EFI System Partition backup initiated; reported reason volume size changed; warned older versions could be affected |
| Backup Events 519 and 7 | Volume backup failure and completion with errors |
| Backup Event 14 | Operation completed; not proof of successful system-state backup |
| Earlier backup Event 4 | Successful pre-change backup at 19:56:50 |
| Summary | Three versions, latest time reported successful, both HRESULT fields zero, no active operation |
| Catalogue | First two versions list System State; third does not |
| Third-version items | EFI System Partition and application items labelled FRS/SYSVOL, AD/NTDS and Registry; listing does not establish recoverability or prove legacy FRS is in use |

Do not count the third entry as a valid system-state recovery point despite its aggregate summary status and partial application inventory.

## Non-destructive investigation

- Live source file read and SHA-256 calculation succeeded after failure. This verifies current readability, not content integrity or readability from the earlier snapshot. Raw paths and hashes omitted.
- All 11 VSS writers, including NTDS and DFSR, stable with no error after the failure.
- Guest volumes healthy with 37.99 and 33.35 GiB free; host volumes had 152.66 and 112.06 GiB free. Virtual disks were accessible and dynamically allocated. Both physical disks reported Healthy/OK. No matching storage fault observed in the returned host event subset; this is not a comprehensive diagnostic or proof of hardware integrity.
- Two guest disk Event 51 warnings at 19:24:12 occurred during the earlier successful backup, not the later failed operation. Device identity and causal relationship remain unconfirmed.
- Event 24 records a reported EFI volume size change; no actual resize or reason established by this evidence. Do not modify EFI partitions or dismiss the version-retention warning.

Current hypothesis: transient snapshot or storage read issue, unconfirmed. No persistent unreadability was reproduced, and no repair, retention deletion or backup retry was performed.

## Next actions and acceptance

Pause state-changing directory work. Preserve the existing pre-change recovery versions using an independently stored, supported backup/copy method; verify catalogue and integrity, and keep a suitable isolated recovery plan. Do not delete partial or older versions merely to reclaim storage. Review detailed backup event data, EFI partition inventory and snapshot/storage logs without changing partitions. Once existing recovery points are protected and the retry plan is reviewed, perform one bounded system-state backup (prefer a separately provisioned target if available). Validate CLI result, Backup Event 4 without accompanying failure, and the recovery types in the catalogue; confirm System State is listed for the new version and earlier recovery versions remain available. Investigate if failure recurs, rather than repeatedly retrying or assuming corruption.

Restoration of directory data/SYSVOL/DNS and authentication in an isolated environment remains a separate acceptance test. No successful remediation or root cause is claimed.

See [backup record](../gen4-system-state-backup.md) and [CR-014](../gen4-rbac-implementation.md).
