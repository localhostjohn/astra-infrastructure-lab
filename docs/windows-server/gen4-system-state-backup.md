# Generation 4 — Post-promotion system-state backup

**17 December 2026 | Backup successful and catalogue verified; restore untested.** Follow-up to ASTRA-CR-012, not a replacement for the historical pre-AD export.

## Storage design and change

Physical host mapping confirmed two separate devices: internal NVMe for backup VHDX, USB-attached storage for live system VHDX. Created blank 64 GiB dynamically expanding VHDX on internal storage; attached via SCSI at location 2 without replacing OS disk. Guest identified new unallocated 64 GiB Disk 1, brought online, initialized GPT and formatted NTFS as E: (ASTRA-BACKUP). Existing OS disk unchanged. Host had 186.45 GiB free on internal volume and 114.49 GiB on live storage before provisioning. Real host identifiers, paths and device IDs omitted.

Separate physical devices reduce exposure to individual disk failure but remain in the same host failure domain; attached guest backup is not offline or ransomware-resistant. USB disconnection is an additional live-storage risk.

## Backup execution

All 11 VSS writers stable, no error, including NTDS and DFS Replication. Installed Windows Server Backup through Server Manager. Backup Once > Different options > Custom > System state only > Local drives > E:. VSS Copy Backup, no exclusions. Bare-metal recovery and backup destination not selected as source items.

| Evidence | Observed |
|---|---|
| Backup version identifier | 12/17/2026-20:41 |
| Last successful backup time (reported) | 20:41:08 |
| GUI result | Successful |
| Number of versions | 1 |
| LastBackupResultHR / DetailedHR | 0 / 0 |
| Current operation | NoOperationInProgress |
| Catalogue recovery categories | Volumes, files, applications, system state |
| Destination capacity | 63.98 GiB |
| Free before / after | 63.89 / 46.18 GiB |
| Free-space decrease | 17.71 GiB (rounded; not exact backup file size) |
| Scheduled backup | None |

GUI success observed at 21:21; exact completion time/duration not measured. Catalogue timestamp is not an independently measured completion time. Catalogue categories do not establish full-server/bare-metal recovery.

## Verification

```powershell
wbadmin get versions -backupTarget:E:
Get-Volume -DriveLetter E
Get-WBSummary
```

These read-only checks were executed inside the authorized guest. Catalogue availability and successful status verified; no restore attempted.

## Follow-up and recovery limitations

- Protect backup access; maintain independent encrypted/offline copy using supported methods and verify integrity. Do not publish backup archives, identifiers or credentials.
- Define retention and schedule, monitor host and guest free space, repeat after significant directory changes.
- Plan supported isolated recovery test with matching OS/DC context, DSRM credentials verified privately and no duplicate DC connected to live network. Establish full-server/bare-metal protection separately if needed.
- Confirm recovery of AD, SYSVOL, DNS and authentication in isolated test; record RPO/RTO observations only after test.
- Preserve pre-AD export as historical rollback asset; it cannot recover post-promotion directory state.

Next directory change: CR-013, after documenting evidence and privately confirming recovery credentials.

## 18 December 2026 — Recovery baseline refresh

An attempted refresh after OU provisioning on 17 December did not produce a new catalogue version (last operation unsuccessful; no operation in progress). The earlier valid backup remained listed. A new system-state backup on 18 December completed successfully before CR-014 provisioning.

| Check | Observed |
|---|---|
| Version identifier | 12/18/2026-19:22 |
| Start / reported completion | 19:22:37 / 19:56 (approximately 33 minutes) |
| Catalogue versions | 2: 17 December 20:41 and 18 December 19:22 |
| LastBackupResultHR / DetailedHR | 0 / 0 |
| CurrentOperationStatus | NoOperationInProgress |
| Catalogue recovery categories | Volumes, files, applications, system state |
| Later destination free space | 39.6 GiB of 63.98 GiB |
| Recurring schedule | None |

Second catalogue version protects the OU baseline before user/group/delegation work. A further system-state backup started at 20:56:39 after CR-014 and completed with errors at 21:14:53; **partial backup only, System State absent**. Both earlier catalogue versions remain listed as System State-capable. The latest summary reported three versions and zero HRESULTs, but Backup Events 7 and 519 and the CLI error contradicted that aggregate status. See [INC-008](incidents/ASTRA-INC-008.md) for the source-file read error, EFI fresh-backup retention warning and recovery gate. Preserve the older versions independently before retrying. No restore, independent offline copy or full-server recovery has been demonstrated. Monitor guest and host capacity before further versions; do not delete the last known-good version just to reclaim space.

## 19 December 2026 — Controlled retry after INC-008

A pre-domain-join cold VM export was taken first; both VHDX containers passed validation. It is an interim same-host copy, not independent recovery evidence. The EFI partition inventory showed 100 MiB EFI, 16 MiB reserved, approximately 63.37 GiB OS and 524 MiB recovery; no partition change or repair was performed.

| Check | Observed |
|---|---|
| Start / reported completion | 19:32:37 / 19:57 (approximately 24 minutes) |
| Version identifier | 12/19/2026-19:32 |
| CLI outcome | System-state backup successfully completed |
| LastBackupResultHR / DetailedHR | 0 / 0 |
| CurrentOperationStatus | NoOperationInProgress |
| Catalogue versions | 4 |
| System State listed | 17 Dec 20:41; 18 Dec 19:22; 19 Dec 19:32 |
| Partial version | 18 Dec 20:56; System State absent |
| Free space afterwards | 26.85 GiB of 63.98 GiB |

Three versions list System State; the earlier failed partial entry was retained. The successful retry establishes functional recovery of the backup operation, not the cause of the earlier failure. No post-retry Backup Event 4 or storage-event review was supplied, and no restore was performed. The successful backup predates CR-015 domain join and pilot account changes; a new baseline, schedule, capacity planning, independent copies and isolated recovery remain outstanding. See [CR-015](gen4-client-policy-implementation.md) and [INC-008](incidents/ASTRA-INC-008.md).
