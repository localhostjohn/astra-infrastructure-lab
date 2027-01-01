# 1 January 2027 — Console v1.3 review checkpoint

**Status: packaged 30 December 2026; installation and runtime acceptance pending.** This extends the [v1.2 checkpoint](2026-12-30-powershell-infrastructure-console.md).

The private package was inspected on 1 January: it contains a console script, installer and README documenting 21 menu options. The archive is not published here because it contains lab-specific configuration. Package inspection is not a PowerShell execution test.

## Scope

- Retains SSH, Pi health, service shortcuts and network diagnostics.
- Adds Azure resource inventory, AD inventory, local iSCSI inspection, Windows event queries, backup hash comparison and private health reports.
- Provides Hyper-V inventory and explicitly confirmed VM start/graceful shutdown operations. These are state-changing operations, unlike inventory.
- Adds optional macOS SSH, Nextcloud and local development shortcuts.
- Installer is designed to preserve unrelated profile content, back up the profile and support rollback; actual installation and rollback remain untested.

## Acceptance gates

| Check | Status |
| --- | --- |
| Archive contents and documented menu | Inspected |
| Install, reload and rollback | Pending Windows test |
| Pi health via v1.3 | Pending; earlier console health check passed |
| Hyper-V inventory after security-token refresh | Pending |
| DNS, TCP and VPN diagnostics | Pending |
| Azure inventory | Pending personal subscription context and Az module |
| AD inventory | Pending RSAT, authorised identity and connectivity |
| iSCSI inventory | Pending execution on the initiator guest |
| Backup comparison and report generation | Pending; matching hashes do not prove recoverability |
| VM lifecycle controls | Pending separately approved disposable-VM test |
| Optional workspace shortcuts | Pending local configuration |

Use read-only checks first. Keep reports and live configuration private. Do not install modules, change privileges, modify infrastructure or test VM lifecycle actions merely to complete documentation. Preserve the existing SSH recovery route. No new live test results were available at this review.
