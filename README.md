# ASTRA | Infrastructure Engineering Portfolio

**Azure infrastructure · Enterprise networking · Secure hybrid infrastructure**

ASTRA is my independent engineering lab and professional portfolio. I use it to design, implement, troubleshoot and validate enterprise-style infrastructure, with Microsoft Azure as my primary cloud learning platform and networking as my technical specialism.

I'm John Weekes, an IT professional developing my infrastructure engineering skills through a Network Engineer degree apprenticeship, technical certifications and practical lab work. ASTRA is a personal environment, not an employer system or a production-ready deployment package.

## Start here

| Explore | What you'll find |
| --- | --- |
| [Reference architecture](docs/architecture.md) | Hyper-V, Azure, private networking, Linux services and planned hybrid identity |
| [Current Windows foundation](docs/windows-server/README.md) | AD DS, DNS, Hyper-V, Group Policy, change records and incidents |
| [Azure infrastructure as code](infra/bicep/README.md) | Parameterised Bicep network foundation and deployment guidance |
| [Network troubleshooting toolkit](tools/network-triage/README.md) | Reusable PowerShell network diagnostics and test evidence |
| [Engineering journal](docs/engineering-journal/README.md) | Architecture decisions, experiments and operational lessons |
| [Roadmap](docs/roadmap.md) | Current priorities, validation gates and future development |

## Latest engineering milestone — 19 December 2026

**Generation 4: Windows Server, Active Directory and a managed pilot workstation.** A fresh Hyper-V build replaced the earlier VirtualBox directory workstream. The following results are recorded at their dated lab checkpoints.

| Capability | Evidence-based result |
| --- | --- |
| [AD DS and DNS](docs/windows-server/gen4-directory-implementation.md) | Forest, FSMO ownership, forward and reverse DNS, AD sites and targeted DC health checks validated |
| [Enterprise OU design — CR-013](docs/windows-server/gen4-ou-implementation.md) | 44 custom OUs; 45 total protected; repeat child-OU provisioning created none |
| [RBAC — CR-014](docs/windows-server/gen4-rbac-implementation.md) | 27 synthetic identities, 15 custom security groups, departmental/resource nesting and scoped delegation ACEs verified structurally; effective delegation tests pending |
| [Client and Group Policy — CR-015](docs/windows-server/gen4-client-policy-implementation.md) | Windows 11 domain join, secure channel, OU placement, positive/negative user-policy tests and disabled test-account cleanup passed |
| [System-state recovery](docs/windows-server/gen4-system-state-backup.md) | Successful controlled backup retry after a partial failure; three catalogue versions list System State; pre-join recovery point, no restore proven |

**Outstanding:** effective delegated reset/unlock, out-of-scope denial and revocation; post-join backup baseline; automatic time recovery; independent backup copies and isolated restore testing. No file-share permission acceptance, hybrid identity deployment or production readiness is claimed.

## Engineering workstreams

| Workstream | Recorded evidence or design | Status / next gate |
| --- | --- | --- |
| Windows infrastructure | [Generation 4 Hyper-V](docs/windows-server/gen4-hyperv-architecture.md), AD DS, DNS, domain workstation | Pilot validated; complete delegation and recovery acceptance |
| Azure | [Earlier VM exercise](docs/windows-server/azure-vm-deployment.md), [Bicep network foundation](infra/bicep/README.md) | Historical VM state unverified; continue bounded Azure practice |
| Enterprise networking | [Private remote access](docs/remote-access.md), [travel router](raspberry-pi/travel-router/README.md), [network diagnostics](tools/network-triage/README.md) | Private-access path validated at checkpoint; routed hybrid connectivity and segmentation are planned |
| Identity and security | [Two-tier PKI](docs/engineering-journal/decisions/ADR-002-two-tier-pki-selective-mtls.md), [selective mTLS](docs/engineering-journal/experiments/EXP-002-validate-portainer-selective-mtls.md) | Specific certificate trust and Portainer protection tests recorded |
| Endpoint management | [Intune and Conditional Access baseline](docs/intune/README.md) | Design and staged validation plan; no completed hybrid enrolment or sync claimed |
| Automation | [PowerShell](scripts/README.md), [Bicep](infra/bicep/README.md), [network triage](tools/network-triage/README.md), [documentation utilities](tools/astra-docs/README.md) | Reviewed examples and mocked tests; live execution and repeatability tracked separately |
| Linux operations | [Pi services and Docker operations](docs/operations.md) | Private service access and historical operations evidence; alerting and application recovery need validation |
| Backup and resilience | [Restic test-file recovery](evidence/2026-09-09-raspberry-pi-backup-recovery.md), [DC backup record](docs/windows-server/gen4-system-state-backup.md) | Selected file restore verified historically; DC restoration and independent copies outstanding |

Historical results establish what was observed when tested, not that each system is currently running. Proposed architecture is not deployment evidence.

## Selected engineering evidence

| Evidence | Why it matters |
| --- | --- |
| [CR-015 — Client join and user-policy acceptance](docs/windows-server/gen4-client-policy-implementation.md) | Positive and negative scope testing; verifies behaviour, not just configuration |
| [INC-008 — Partial system-state backup failure](docs/windows-server/incidents/ASTRA-INC-008.md) | Investigation, contradictory catalogue/summary evidence and controlled successful retry, with root cause unconfirmed |
| [INC-007 — Delegation script error](docs/windows-server/incidents/ASTRA-INC-007.md) | Diagnosis, corrected implementation and scoped ACL verification |
| [Network triage test evidence](evidence/2026-10-02-network-triage-tests.md) | Repeatable, read-only diagnostic automation and documented test boundaries |
| [PKI and Portainer upgrade validation](docs/engineering-journal/experiments/EXP-002-validate-portainer-selective-mtls.md) | Certificate-based access control, negative testing and recovery-path preservation |
| [AD inventory mocked Pester tests](evidence/2026-09-08-ad-inventory-unit-tests.md) | Unit-test evidence; separate from live AD script acceptance |
| [Restic backup and selected-file restoration](evidence/2026-09-09-raspberry-pi-backup-recovery.md) | Recovery verified for an isolated test file; not complete application recovery |

See the [validation standard](docs/validation.md), [Windows acceptance register](docs/windows-server/validation-and-recovery.md) and [evidence index](evidence/README.md) for detailed status.

## Professional development roadmap

| Stage | Learning focus |
| --- | --- |
| Current | Complete the scoped AD delegation/recovery checks and prioritise AZ-104 preparation |
| Next | Azure administration practice: compute, networking, identity, storage, governance, monitoring, backup and Bicep |
| Later | AZ-700 networking, private connectivity, routing and network security |
| Long term | Architecture and automation; AZ-305 as experience develops |

AZ-900 is completed; AZ-104 is in preparation. AZ-700 and AZ-305 are future goals, not earned certifications. Dates and infrastructure expansion are conditional on acceptance, capacity and cost.

## Repository guide

| Directory | Purpose |
| --- | --- |
| [docs/](docs/) | Architecture, runbooks, security, roadmap and engineering journal |
| [docs/windows-server/](docs/windows-server/) | Generation 4 and separate historical VirtualBox/Azure evidence |
| [infra/bicep/](infra/bicep/README.md) | Azure infrastructure as code |
| [scripts/](scripts/README.md) and [tests/](tests/) | PowerShell and other reusable scripts, with tests |
| [tools/](tools/) | Diagnostic and engineering utilities |
| [raspberry-pi/](raspberry-pi/) | Pi-specific projects and operational notes |
| [evidence/](evidence/README.md) | Dated test records and evidence templates |
| [examples/](examples/README.md) | Sanitised examples |

The [historical portfolio baseline](docs/portfolio-history-2026.md) preserves the earlier overview.

## Engineering method and publication

Design → implement → validate → operate → improve → document.

Each significant change records the requirements, design decision, implementation, test result, rollback or recovery plan, and lessons learned. This repository deliberately distinguishes **configured**, **validated at checkpoint**, **historical**, and **planned** work.

All public examples use sanitised identifiers. No employer infrastructure, credentials, private keys, live AD exports or backup archives belong in this repository. See [SECURITY.md](SECURITY.md). Work only in environments you own or are authorised to test.

Related projects: [AZ-104 Sprint](https://github.com/localhostjohn/az-104-sprint) · [Entra Dynamic Group Rule Builder](https://github.com/localhostjohn/Entra-Dynamic-Group-Rule-Builder) · [Astra DNS Blocklist](https://github.com/localhostjohn/astra-blocklist) · [Ethical Hacking Command Reference](https://github.com/localhostjohn/ethical-hacking-command-reference).

Maintained by John Weekes. Independent personal portfolio; no employer or vendor endorsement implied.
