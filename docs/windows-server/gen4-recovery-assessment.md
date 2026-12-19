# ASTRA-INF-001 — Historical infrastructure recovery assessment

**Date:** 2026-12-12 | Discovery concluded; decision to rebuild. Recovery not executed.

| Generation | Period | Evidence | Disposition |
|---|---|---|---|
| 1 | March–July 2026 | VMware server configuration, disk descriptor and 16 visible split disk extents; client folder located | Preserve; integrity and domain untested |
| 2 | August 2026 onwards | Earlier discussions record departmental OUs and staff baseline GPO | VM files not located; design retained |
| 3 | December 6, 2026 | VirtualBox DC configuration, 9.66 GB base VDI and snapshot folder; file server configuration and 2 MB VDI; historical ADUC screenshot | Preserve; snapshot chain and current access untested |
| 4 | December 12, 2026 | New VirtualBox Windows Server installation and verified network baseline | Active build |

The Generation 3 historical screenshot shows a domain, lab OU, two security groups and two test accounts. The small file server VDI suggests provisioning only; it does not establish whether an OS was installed. The earlier Windows Server documentation records historical DC checks and group membership. No current recovery or successful sync is inferred.

## Decision

The learner chose a clean Generation 4 build rather than further searching or restoring old VMs. Reuse the logical Generation 2 design, not its directory database. No legacy disks were intentionally modified or deleted in the documented discovery steps; no independent backup integrity test was completed.

## Lessons and actions

- Loss of administrator credentials was the reported reason for abandoning the earlier environment, not a demonstrated technical failure.
- Establish an encrypted credential vault, unique privileged credentials and a tested vault recovery path.
- Preserve entire VM directories and snapshot dependencies; verify backup integrity before attempting any isolated restore.
- Establish supported AD backup and restore procedures once the new forest exists.
- Record historical evidence separately from current validated state. No employer data or raw screenshots are published.
