# ASTRA-CR-013 — Enterprise OU structure

**Date:** 17 December 2026. **Status:** Implemented and technically accepted. Personal lab; no live domain names, hostnames or raw exports published.

## Design change and implementation

ADUC rejected the initial custom Users name at the domain root. Resolved by using Accounts; default CN=Users was preserved. No default objects moved or renamed. Eight custom root OUs created manually: Accounts, Administration, Cloud Identity, Devices, Disabled Accounts, Groups, Servers, Testing and Development. Used the ordered PowerShell deployment to create 36 child OUs beneath these roots. Host/domain validation, explicit parent DNs, error-stop behavior and accidental deletion protection on newly created objects were included. The script skips existing OUs and does not reconcile their properties.

## Acceptance evidence

| Check | Observed |
|---|---|
| First run | Created 36, skipped 0 |
| Expected custom hierarchy | 44 custom OUs, every parent-child path matched |
| Total inventory | 45 including default Domain Controllers OU |
| Initial deletion protection | 44 True, 1 False (default Domain Controllers OU) |
| Additional hardening | Domain Controllers OU protection enabled; recheck 45 True |
| Second run, same live script | Created 0, skipped 36 |

The second run demonstrates repeatability of this create-if-absent workflow at the verified target state; not general configuration drift remediation or transactional rollback. No users, groups, delegation, GPOs or clients provisioned by this change. No deliberate deletion or restore test was performed.

## Public reusable script

[New-AstraOUStructure.ps1](../../scripts/New-AstraOUStructure.ps1) is a parameterized, sanitized adaptation of the exact lab-tested logic with an explicit Apply gate and additional manufacturer check. These public changes have not been independently executed. Review source, use an authorized isolated lab, supply your own expected host/domain privately and precreate the eight roots. It stops on errors; prior successful writes remain. Do not run against production or blindly delete OUs on rollback.

Read-only verification:
```powershell
(Get-ADOrganizationalUnit -Filter *).Count
Get-ADOrganizationalUnit -Filter * | Sort-Object DistinguishedName | Select-Object Name, DistinguishedName
Get-ADOrganizationalUnit -Filter * -Properties ProtectedFromAccidentalDeletion | Group-Object ProtectedFromAccidentalDeletion | Select-Object Name, Count
```

See [directory design](gen4-directory-design.md) for the full reference tree. The first system-state backup predates CR-013; refresh the recovery baseline after significant changes. Independent backup copy, restore testing and recovery credential confirmation remain outstanding. Next: CR-014 — test users, security groups, AGDLP and scoped delegation, including permitted/denied access tests.

## Follow-up — 18 December 2026

All 45 OU protections rechecked; targeted directory health tests passed. Updated system-state backup verified before CR-014. See [RBAC and delegated administration](gen4-rbac-implementation.md) and [backup refresh](gen4-system-state-backup.md).
