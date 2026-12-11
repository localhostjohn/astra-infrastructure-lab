# ASTRA | Enterprise Infrastructure Engineering Portfolio

**Microsoft Azure · Enterprise Networking · Secure Hybrid Infrastructure**

> ASTRA is no longer just a homelab. It's my long-term professional engineering portfolio.

I'm John Weekes, developing my career in infrastructure engineering through a Network Engineer degree apprenticeship, professional certifications and practical engineering. ASTRA is my independent, evolving environment for designing, implementing, operating and improving enterprise-style infrastructure.

My primary platform is Microsoft Azure, my technical specialism is networking, and my long-term ambition is Cloud & Network Infrastructure Architecture.

## Start here

| Explore | Description |
| --- | --- |
| [Professional roadmap](docs/roadmap.md) | Development priorities and engineering milestones |
| [Reference architecture](docs/architecture.md) | System design and trust boundaries |
| [Windows Server and virtualisation](docs/windows-server/README.md) | AD DS, DNS, Group Policy and lab deployment |
| [Azure infrastructure as code](infra/bicep/README.md) | Parameterised network foundation and deployment validation |
| [Engineering journal](docs/engineering-journal/README.md) | Decisions, experiments and reflections |
| [Evidence register](evidence/README.md) | Practical results and outstanding validation |
| [Security policy](SECURITY.md) | Safe publication and responsible lab operation |

## Engineering portfolio

| Workstream | Recorded evidence or design | Next validation |
| --- | --- | --- |
| Windows Server and identity | [6 December 2026 checkpoint](docs/windows-server/README.md): DC promotion, domain and forward DNS checks, Connectivity/Advertising tests, SYSVOL/NETLOGON, OUs and test groups | Assess backups and current VM state; validate LDAP SRV, client join and SMB permissions |
| Azure infrastructure | [Azure VM lab](docs/windows-server/azure-vm-deployment.md) and [Bicep network foundation](infra/bicep/README.md) | Confirm current resources, repeatability, teardown and cost controls |
| Networking | [Private access and DNS](docs/remote-access.md), Tailscale routing, [travel router](raspberry-pi/travel-router/README.md), [network triage](tools/network-triage/README.md) | Hybrid Azure connectivity and controlled fault tests |
| Security | [Two-tier PKI decision](docs/engineering-journal/decisions/ADR-002-two-tier-pki-selective-mtls.md) and recorded [selective mTLS tests](docs/engineering-journal/experiments/EXP-002-validate-portainer-selective-mtls.md) | Maintain recovery paths and revalidate controls |
| Endpoint and identity | [Intune and Conditional Access baseline](docs/intune/README.md) | Design only; deployment and hybrid identity validation pending |
| Automation | [AD inventory script](scripts/README.md), [Bicep](infra/bicep/README.md), [documentation tooling](tools/astra-docs/README.md), [Discord bootstrapper](tools/discord-server-bootstrapper/README.md) | Live-lab checks and repeatable deployment |
| Operations | [Linux and containers](docs/operations.md), [Pi operations](docs/raspberry-pi-operations.md), [print monitoring](docs/print-server/README.md) | Alert routing and bounded outage recovery |
| Resilience | [Restic backup and test-file restore](evidence/2026-09-09-raspberry-pi-backup-recovery.md) | Repository integrity and application recovery |

Recorded historical results are not proof that services are currently running. Planned architectures are not deployed environments. All results are scoped to the specific test performed.

## Certification-aligned development

| Stage | Qualification | Practical ASTRA focus |
| --- | --- | --- |
| Foundation | AZ-900 — completed | Cloud concepts and governance |
| Administration | AZ-104 — in preparation | Azure compute, storage, RBAC, networking, monitoring, backup and Bicep |
| Networking | AZ-700 — planned | Hub-and-spoke, routing, VPN, private endpoints, DNS and network security |
| Architecture | AZ-305 — planned | Design trade-offs, resilience, governance, cost and architecture decisions |

The certification roadmap guides practical work; it does not imply that certifications have been awarded or all lab competencies validated.

## Engineering lifecycle

**Design → Implement → Validate → Operate → Improve → Document**

Each significant change should record the problem, requirements, constraints, options, decision, implementation, validation, rollback or recovery and lessons learned. See the [engineering journal](docs/engineering-journal/README.md) and [validation standard](docs/validation.md).

## Selected evidence

- [AD inventory: six local mocked Pester tests](evidence/2026-09-08-ad-inventory-unit-tests.md). Live execution and CI success are not established by these tests.
- [Encrypted backup and isolated test-file recovery](evidence/2026-09-09-raspberry-pi-backup-recovery.md). Not proof of complete application recovery.
- [Configuration-driven Discord bootstrapper](evidence/2026-09-09-discord-server-bootstrapper.md).
- [Network triage test evidence](evidence/2026-10-02-network-triage-tests.md).
- [PKI device trust engineering entry](docs/engineering-journal/entries/2026-10-03-astra-pki-device-trust-phase-1.md).
- [Windows Server checkpoint](docs/windows-server/README.md), 6 December 2026.

Earlier portfolio overview and detailed milestones are preserved in the [historical portfolio baseline](docs/portfolio-history-2026.md).

## Repository guide

| Path | Purpose |
| --- | --- |
| `docs/` | Architecture, workstream documentation, runbooks and engineering journal |
| `infra/bicep/` | Azure infrastructure as code |
| `scripts/` and `tests/` | Reusable scripts and automated tests |
| `tools/` | Engineering utilities |
| `raspberry-pi/` | Pi-specific operational projects |
| `evidence/` | Dated validation records and evidence templates |
| `examples/` | Sanitised examples |
| `.github/workflows/` | Repository automation |

## Current priority — December 2026

1. Recover and assess the existing VirtualBox lab backups.
2. Establish the actual Windows Server baseline and complete client, DNS and file-access validation.
3. Progress AZ-104 practical work using bounded Azure deployments with cost and teardown controls.
4. Build towards AZ-700 after the administration foundation is established.

Existing Linux, monitoring, remote-access and security workstreams remain part of the portfolio; expansion is driven by engineering value, not the number of services installed.

## Safety and independence

ASTRA is a personal learning environment, not an employer deployment or production-ready package. All published examples must be sanitised. Never publish employer configurations, credentials, private keys, live network identifiers or confidential data. Keep personal lab evidence separate from workplace evidence. See [SECURITY.md](SECURITY.md).

Related projects: [AZ-104 Sprint](https://github.com/localhostjohn/az-104-sprint), [Entra Dynamic Group Rule Builder](https://github.com/localhostjohn/Entra-Dynamic-Group-Rule-Builder), [Astra DNS Blocklist](https://github.com/localhostjohn/astra-blocklist), [Ethical Hacking Command Reference](https://github.com/localhostjohn/ethical-hacking-command-reference).

---

**One continuous infrastructure project. One documented portfolio. One clear career specialism.**

Maintained by John Weekes. Independent personal portfolio; not affiliated with or endorsed by the vendors referenced.
