# Generation 4 — proposed enterprise directory design

**Status:** Design only, updated 2026-12-16. All identifiers are fictional public examples.

New single-domain forest: ad.astra.example.test; NetBIOS LAB; alternative UPN suffix to be selected privately and verified before cloud integration. Windows Server 2022 supports Windows Server 2016 domain and forest functional levels. First DC hosts DNS, global catalog and initial five FSMO roles. After promotion, point domain members and the DC at internal AD DNS; configure approved external forwarders instead of public resolvers on domain-member adapters.

```text
ad.astra.example.test
├── Domain Controllers (default OU)
├── Staff
│   ├── EUC
│   ├── Finance
│   ├── HR
│   ├── Infrastructure
│   └── Service Desk
├── Devices
│   ├── Workstations
│   ├── Laptops
│   └── Member Servers
├── Groups
│   ├── Role-Based Access
│   ├── Resource Access
│   ├── GPO Assignment
│   └── Distribution Groups
├── Administration
│   ├── Privileged Accounts
│   ├── Service Accounts
│   └── Managed Service Accounts
├── Disabled Accounts
│   ├── Users
│   └── Computers
└── Cloud Identity
```

Built-in containers remain separate. Protect custom OUs against accidental deletion. Create groups and OUs only as requirements emerge; an OU is not a security boundary.

## Deployment approach — Hyper-V

The fresh Hyper-V server is patched and integrity-validated; local offline export completed. Independent backup and restore testing remain outstanding. First DC deployment will be manual through Server Manager, followed by command-line health validation and later automation. Recheck network/time, local administrator recovery and unique DSRM secret in a private vault. Configure internal DNS before/with promotion as appropriate; use forwarders for external resolution. CR-005 and CR-006 remain planned. See [foundation](gen4-hyperv-architecture.md) and [recovery baseline](gen4-recovery-baseline.md).

## Access and policy design

AGDLP: test account → global role group → domain local resource group → share/NTFS permission. Example GG-Finance-Staff → DL-FS01-Finance-RW → Modify on a fictional Finance folder. Test both permitted and denied access with nonprivileged accounts. Delegate limited OU tasks using dedicated role groups; reserve Domain Admins for required privileged work.

Recreate staff baseline (desktop background restriction) and workstation baseline (logon notice) as historical design intent; validate actual scope and effective policy. Proposed additional policies: domain password/lockout settings, member server baseline, drive mapping, audit, Windows LAPS and firewall. Domain account policy applies at domain scope; do not apply member-server policies blindly to DCs. Document inheritance, filtering, rollback and gpresult evidence.

## Roadmap (flexible)

December 2026: directory/DNS, OUs, groups, GPOs, client, file services and backup. January 2027: Azure/AZ-104 reinforcement and separately scoped Entra Connect Sync, after identity baseline and recovery are validated. February: enterprise storage, SAN/NAS, RAID/iSCSI/LUNs. March: failover clustering. April onward: monitoring, backup, disaster recovery and operations. Storage and clustering are gated on completed AD foundations. No hybrid synchronisation is currently verified.

This is a personal learning architecture, not an employer configuration or production directory export.
