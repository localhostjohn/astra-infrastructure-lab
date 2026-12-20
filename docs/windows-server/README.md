# Astra Windows Server & Virtualisation

**Documentation baseline:** 2026-11-16  
**Scope:** Personal lab only; not NHSBSA production infrastructure.  
**Evidence state:** 20 December 2026 — Generation 4 Hyper-V forest, DNS, OU hierarchy, role provisioning, defined CR-014 delegation tests, Windows 11 client/user-policy pilot and post-join system-state backup validated. The Phase 1 lab baseline is accepted within this scope; automatic NTP startup recovery, backup retention/independent copies, isolated restore, broader security tests and resource access remain outstanding. Historical VirtualBox and separate Azure exercises are not implied to be current or integrated.

## Purpose

Document the Windows Server, Active Directory Domain Services (AD DS), DNS and virtualisation work carried out in **Microsoft Hyper-V**, historical **Oracle VirtualBox** and separate **Microsoft Azure IaaS**. The goal is reproducibility and evidence of design, operation, troubleshooting and safe recovery—not just installation.

## What is supported by existing records

- A Windows Server VM was deployed in a personal Azure environment for AD DS administration exercises.
- OU organisation, role-based groups, delegated permissions, GPO exercises and a scheduled task running under a dedicated identity have been recorded.
- The local VirtualBox checkpoint below records the domain controller checks and directory configuration observed during the walkthrough.
- The repository contains a read-only AD inventory PowerShell script and six **mocked** passing Pester tests; live domain-controller execution has **not** been demonstrated by those tests.

Do not infer that the VirtualBox and Azure directories are one domain, replicated, hybrid-synchronised, connected by VPN or currently running.

## Local VirtualBox checkpoint — 6 December 2026

The first Windows Server 2022 domain controller completed promotion to a new forest. The VM uses a static IPv4 address on an isolated VirtualBox Internal Network with no default gateway. Domain Administrator sign-in reached the desktop.

| Check | Observed result |
| --- | --- |
| `Get-ADDomain` | `DNSRoot` matched the intended lab domain. |
| Forward DNS lookup with `nslookup` | The lookup returned the domain controller’s hostname. |
| `dcdiag /test:Advertising` | Both Connectivity and Advertising passed. |
| `net share` | Both `NETLOGON` and `SYSVOL` appeared as separate shares. |

A lab OU was created with accidental-deletion protection. Two global security groups were created for read and modify access. Each ordinary test user was added to its corresponding group.

The second VM was created and left powered off. The next step is to confirm that Adapter 1 is attached to the same Internal Network before installing Windows Server. The explicit LDAP SRV lookup, a separate client domain join and effective SMB read-versus-modify access tests are pending.

## Documentation index

| Document | Purpose | Current status |
| --- | --- | --- |
| [VirtualBox deployment](virtualbox-deployment.md) | Local hypervisor, VM lifecycle, networking and host boundaries | Written; configuration inventory pending |
| [Azure VM deployment](azure-vm-deployment.md) | Azure IaaS hosting, access, network controls and cost | Written; live configuration pending |
| [AD DS and DNS](adds-and-dns.md) | Directory architecture, DNS prerequisites, admin tasks and checks | Local domain and forward DNS checks recorded in the checkpoint above; LDAP SRV lookup pending |
| [Group Policy](group-policy.md) | GPO design, scope, troubleshooting and rollback | Historical exercises recorded; Generation 4 user pilot passed; wider effective-policy testing pending |
| [Security and delegation](security-and-delegation.md) | Least privilege, role separation and service-account validation | Scoped Gen 4 delegated reset/unlock, denial and refreshed-context revocation passed; wider privilege tests pending |
| [Validation and recovery](validation-and-recovery.md) | Read-only checks, evidence register, restore exercises and sign-off | Dated core, client, scoped delegation and catalogue checks recorded; isolated restoration pending |

Also see the existing [Active Directory overview](../active-directory.md), [reference architecture](../architecture.md) and [portfolio evidence checklist](../../evidence/portfolio-evidence-checklist.md).

## Logical reference model

```mermaid
flowchart LR
  A[Administrator workstation] --> V[VirtualBox host]
  V --> L[Local Windows Server lab VM]
  L --> D1[AD DS / DNS exercises]
  A --> AZ[Azure management access]
  AZ --> C[Personal Azure Windows Server VM]
  C --> D2[AD DS / DNS exercises]
  D1 -. No verified replication or connectivity .- D2
```

The diagram shows two **separate learning environments**. It is not an inventory of live VMs or proof of connectivity. Hostnames, IP addresses, VM sizes, OS build numbers and domain names must be confirmed privately; use placeholders in public documentation.

## Completion criteria

- [ ] Confirm actual VM(s), OS version and lifecycle state without publishing live identifiers.
- [ ] Record VirtualBox storage, firmware, NIC attachment and isolation choices.
- [ ] Record Azure resource layout, administrative access path, network rules and deallocation/cost controls.
- [ ] Capture sanitised AD DS, DNS, GPO and delegation test results from an authorised live lab.
- [ ] Test at least one controlled failure and a recovery/rollback procedure.
- [ ] Publish a dated evidence record distinguishing passed, failed, skipped and not-tested outcomes.
- [ ] Update the main roadmap and evidence checklist with verified outcomes.

**Important:** This documentation workstream is complete as a *runbook and evidence framework*, but the underlying technical validation is not yet complete.

## Public repository safety

Never commit secrets, private keys, real credentials, raw directory exports, public IPs or detailed live network identifiers. Use fictional identities and documentation-only addresses (e.g. `192.0.2.0/24`) in examples. Review screenshots for sensitive tabs, account names and metadata before publication.


## Generation 4 checkpoint — 12 December 2026

The December 6 checkpoint above is historical (Generation 3). A clean Generation 4 build is now underway; Windows Server networking and time were validated before patching, but AD DS promotion has not occurred. See [foundation and changes](gen4-foundation.md), [recovery assessment](gen4-recovery-assessment.md), [proposed directory design](gen4-directory-design.md) and [ASTRA-INC-001](incidents/ASTRA-INC-001.md).

## Generation 4 checkpoint — 16 December 2026 (historical)

- [Hyper-V architecture and changes CR-007–010](gen4-hyperv-architecture.md)
- [Patching and integrity CR-011](gen4-patch-management.md)
- [Offline recovery baseline CR-012](gen4-recovery-baseline.md)
- [Historical VirtualBox servicing incident](incidents/ASTRA-INC-002.md)
- [Execution environment incident](incidents/ASTRA-INC-003.md)
- [Hyper-V console incident](incidents/ASTRA-INC-004.md)
- [Proposed directory deployment](gen4-directory-design.md)

At this checkpoint AD deployment was still planned.

## Generation 4 checkpoint — 17 December 2026

- [AD DS, DNS, time and sites implementation — CR-005/006](gen4-directory-implementation.md)
- [Post-promotion directory health incident — INC-005](incidents/ASTRA-INC-005.md)
- [NTP startup incident — INC-006](incidents/ASTRA-INC-006.md)
- [System-state backup and catalogue verification](gen4-system-state-backup.md)
- [Enterprise OU design](gen4-directory-design.md)
- [CR-013 OU implementation and acceptance](gen4-ou-implementation.md) — 44 custom OUs, 45 protected total; repeat run created none. Next: CR-014 RBAC and delegation.

Core checks passed with recorded exceptions. The historical DFSREvent failure needs retest; backup restoration and independent copies remain unverified. No current client join, delegated access, GPO or hybrid identity acceptance is claimed.

## Generation 4 checkpoint — 18 December 2026

- [CR-014 RBAC and scoped administration](gen4-rbac-implementation.md) — 27 synthetic disabled users, 15 security groups, 25 direct assignments, two group nesting relationships and two scoped delegation ACEs verified structurally.
- [INC-007 PowerShell ADSI adapter incident](incidents/ASTRA-INC-007.md) — corrected implementation verified by ACL inspection.
- [INC-006 NTP recurrence](incidents/ASTRA-INC-006.md) — recovered by manual rediscovery; permanent startup recovery still open.
- [Backup refresh](gen4-system-state-backup.md) — two earlier system-state versions remain available in the catalogue; third partial version lacks System State.
- [INC-008 partial system-state backup failure](incidents/ASTRA-INC-008.md) — root cause open; preserve earlier recoveries before retry.
- [PowerShell automation catalogue](../../scripts/README.md) — six local scripts recorded; environment-bound source retained privately pending public review.

Next: protect existing recovery points and resolve INC-008, then effective positive/negative delegation and revocation tests, followed by CR-015 GPO and domain-client pilot. No effective access, resource permissions, hybrid identity or restore acceptance claimed.

## Generation 4 checkpoint — 19 December 2026 (historical)

- [CR-015 Windows 11 domain client and pilot policy](gen4-client-policy-implementation.md) — successful domain join, secure channel, computer OU placement, standard-user sign-in, positive/negative GPO scope, observed password-required resume and both test accounts disabled.
- [Pre-join cold export](gen4-recovery-baseline.md) — both VHDX containers validated; same-host copy, not a restore.
- [Controlled backup retry](gen4-system-state-backup.md) — successful System State backup, four catalogue versions with three listing System State; [INC-008](incidents/ASTRA-INC-008.md) root cause not confirmed.
- [NTP recurrence](incidents/ASTRA-INC-006.md) — manual rediscovery recovered external synchronization; automatic startup synchronization remains open.

Next: refresh recovery baseline after the join and pilot, complete CR-014 effective delegation and revocation, address automatic time recovery, establish scheduled backup/retention and independent copies, test isolated restoration, and review outstanding directory warnings. Resource access, broader endpoint policy, Entra/Intune and high availability remain later scoped work. Prioritise AZ-104 before substantial expansion.

## Current Generation 4 checkpoint — 20 December 2026

- [Phase 1 sign-off and exam-priority handover](gen4-phase1-signoff.md) — accepted for narrowly defined lab scope.
- [CR-014 effective delegation](gen4-rbac-implementation.md) — permitted resets/unlocks, denied control actions, group revocation retest and cleanup verified; initial unexpected post-revocation reset recorded.
- [Health and validation](validation-and-recovery.md) — six services running; DCDiag quiet with no reported failures, DNS and SRV checks passed; external NTP synchronised at this checkpoint.
- [Recovery refresh](gen4-system-state-backup.md) — CLI and catalogue confirm new post-join System State version, with two older versions no longer listed. Isolated recovery and independent copies remain unverified.

AZ-104 preparation is the immediate priority; do not provision new services as part of this sign-off. Review durable time recovery, retention, storage/backup events and independent isolated restoration as separately scoped resilience work. Broader privilege/resource tests remain open.
