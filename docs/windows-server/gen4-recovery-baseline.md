# ASTRA-CR-012 — Pre-AD recovery baseline
**16 December 2026 | Local offline export completed; core files inventoried.**

After successful patching, DISM and SFC, the guest was gracefully shut down. Hyper-V reported Off / Operating normally. A dated export directory was created on the dedicated SSD; existing export paths were refused. The host identity, VM state and free space were checked before export.

| Metric | Observed |
|---|---|
| Source virtual capacity | 64 GiB dynamic VHDX |
| Source disk file | 23.816 GiB (rounded) |
| Host free before export | 139.19 GiB |
| Export duration | 11m 18.09s |
| Completion | 22:16:34 GMT |
| Exported VHDX | 23.816 GiB |
| Host free after export | 119.37 GiB |
| Core files | VHDX, VMCX, VMGS, VMRS present |

The apparent free-space decrease differs from the logical file size; no allocation/compression cause was established. Small configuration/runtime file sizes rounded to zero GiB; exact byte size and hashes not yet checked. No AD roles or forest present in this baseline.

## Remaining recovery acceptance
- Record exact byte lengths and SHA-256 hashes privately.
- Copy to independent physical storage and compare hashes; protect access to the export.
- Test import as a copy with a new VM ID and isolated/disconnected NIC; never boot a duplicate hostname on the live lab network. Verify boot, administrative access, build and integrity; record results and remove disposable test VM safely.
- After AD deployment implement supported system-state backup and directory recovery testing; this pre-AD export is not a domain-controller backup.

Same-SSD export is a local rollback asset, not protection against disk failure. Restore success is not claimed. No VM archives, live paths or identifiers are published.

## Follow-up — 17 December 2026

A separate [post-promotion system-state backup](gen4-system-state-backup.md) has succeeded and been catalogue-verified on a second physical storage device. The original pre-AD export remains historical; its independent copy and isolated import test are still outstanding. System-state restoration is also untested.

## 19 December 2026 — Pre-domain-join DC cold export

After the existing post-CR-014 partial backup failure, a graceful shutdown was verified, with the VM Off and no checkpoints. An offline Hyper-V export completed before the Windows 11 computer joined the domain.

| Export evidence | Observed |
|---|---|
| OS VHDX | 27.566 GiB |
| Backup VHDX | 30.098 GiB |
| Combined virtual-disk file sizes | 57.664 GiB |
| VHDX validation | Test-VHD returned True for both |
| Configuration | VMCX, VMGS and VMRS present |
| Host free space after export | Internal 94.52 GiB; external 94.77 GiB |

The export is on the physical host's internal storage, separate from the live OS VHDX on external storage but shared with the live backup VHDX. It is an interim local cold copy: container validation does not establish bootability, AD recoverability or independent media protection. No isolated import or recovery test has occurred. A subsequent controlled system-state retry succeeded before domain join; see [backup evidence](gen4-system-state-backup.md).

## 20 December 2026 — Recovery review

The [post-join System State backup](gen4-system-state-backup.md) completed at 17:40 and was catalogue-verified. The older cold export is still a pre-join, same-host asset and was not refreshed or imported in this session. Catalogue retention changed: two older System State versions are no longer listed; latest two remain. Independent copy, capacity/retention review, privately confirmed DSRM credentials and isolated recovery remain open. Never boot an exported duplicate DC on the active network. No production recovery acceptance claimed; see [Phase 1 sign-off](gen4-phase1-signoff.md).
