# Astra Infrastructure Lab

A personal infrastructure engineering lab covering Windows Server, Active Directory, Microsoft Azure, networking, Linux, containers, monitoring, automation and operational troubleshooting.

**Status:** Active learning project. This repository is a documentation-first portfolio, not a production deployment package. Some exercises have been completed in the lab, while others are planned or still require validation. The distinction is recorded below.

## Purpose

The aim is to develop practical infrastructure skills by building services, understanding their dependencies, applying security controls, validating changes and documenting recovery and troubleshooting. The lab provides a controlled environment for learning enterprise-style administration without using employer infrastructure.

## Portfolio overview

| Workstream | Current evidence-based status | Learning focus |
| --- | --- | --- |
| Windows Server & AD DS | Lab server deployed; domain administration and delegated-account exercises completed | Identity, DNS, OUs, security groups and permissions |
| Group Policy | Multiple policies configured; USB restriction/exception and shared-drive exercises undertaken | Policy scope, filtering, testing and rollback |
| Intune & Conditional Access | Astra baseline policy catalogue documented; implementation and validation still pending | Endpoint management, compliance, strong authentication, staged rollout and evidence |
| Service accounts | Dedicated account/group and scheduled-task exercise completed and validated | Least privilege and non-interactive logon |
| Azure | Windows Server VM and supporting cloud networking used for lab administration | Compute, virtual networking, access and cost awareness |
| Raspberry Pi | [CHG-001](docs/engineering-journal/entries/2026-12-30-pi-service-decommissioning.md) reduced the Pi to five core containers; Tailscale and private SSH administration retained; retired service data backed up | Lifecycle management, Linux, containers, private networking and recovery |
| Private DNS & TLS | AdGuard Home provides DNS; Tailscale Split DNS resolves the private home.arpa namespace; Nginx Proxy Manager serves trusted HTTPS using the Astra Root CA | DNS architecture, certificate trust, private service naming and secure remote access |
| Monitoring | Uptime Kuma retained with five successful initial monitoring checks; former Grafana/Prometheus metrics stack retired; alert delivery and outage validation remain pending | Availability monitoring, incident response and notification design |
| SAN / block storage | [Single-client Hyper-V iSCSI pilot](docs/storage/iscsi-san-lab.md) validated with a 10 GiB LUN, CHAP and matching file hashes; reconnect and unauthorised-access tests pending | Block storage, isolated networks, authentication, disk provisioning and troubleshooting |
| Backup | Scheduled backup, retention dry run and isolated test-file restore recorded; integrity and application recovery outstanding | Backup design, retention and restore verification |
| Discord automation | Astra server structure successfully bootstrapped with a reusable Python/JSON tool; generic version retained under `tools/` | Automation, configuration-as-code concepts, permissions and repeatability |
| Entra synchronisation | Planned; no completed end-to-end hybrid identity validation claimed | Identity lifecycle and hybrid architecture |
| VLAN segmentation | Planned; not claimed as implemented on the home network | Routing, switching and trust boundaries |
| Infrastructure as code | Learning roadmap | Terraform, Bicep and repeatable deployment |

These are summaries of previous lab exercises, not a claim that the entire environment is currently online or that all components have passed production acceptance testing. Screenshots and test results will be added only after they have been reviewed and sanitised.

## Current Windows infrastructure milestone — 20 December 2026

[Generation 4 Phase 1 sign-off](docs/windows-server/gen4-phase1-signoff.md): the defined Hyper-V directory and Windows 11 pilot foundation is complete within lab scope. AD DS, DNS, OU structure (44 custom OUs, 45 protected total), scoped role provisioning and [CR-015 client/GPO pilot](docs/windows-server/gen4-client-policy-implementation.md) were previously tested. [CR-014](docs/windows-server/gen4-rbac-implementation.md) permitted in-scope password reset/unlock, denied out-of-scope reset/unlock and denied reset after group removal and refreshed authentication, following an initial unexpected success. All three synthetic pilot identities were disabled, the temporary password policy removed and the pilot role group emptied. On 20 December, six core services, DCDiag, basic DNS, SRV discovery and current external time synchronisation passed. A [new post-join system-state backup](docs/windows-server/gen4-system-state-backup.md) completed and was catalogue-verified; two older versions no longer appear, so retention and independent copies require follow-up. [INC-006](docs/windows-server/incidents/ASTRA-INC-006.md) automatic NTP recovery, [INC-008](docs/windows-server/incidents/ASTRA-INC-008.md) root cause and isolated restore remain open. No production readiness or broader privilege/resource testing claimed. Pause major infrastructure expansion and prioritise AZ-104.

## iSCSI SAN milestone — 27 December 2026

A dedicated Ubuntu/LIO iSCSI target on an isolated Hyper-V private network presented a 10 GiB block device to the existing Windows 11 lab client via a dedicated storage NIC. The authorised initiator connected with CHAP, Windows created a GPT/NTFS volume, and SHA-256 hashes matched after a real file copy and readback. Troubleshooting resolved host memory, incorrect TCP port and CHAP login obstacles. See the [build and operations runbook](docs/storage/iscsi-san-lab.md), [dated validation evidence](evidence/2026-12-27-iscsi-san-validation.md) and [engineering journal](docs/engineering-journal/entries/2026-12-27-iscsi-san-lab.md). A post-mount reconnect/data persistence test and independent negative-access test remain outstanding. This is a personal lab, not evidence of production SAN/Fibre Channel or clustering ownership. AZ-104 remains the primary development priority.

## Core infrastructure optimisation and console — 30 December 2026

[CHG-001](docs/engineering-journal/entries/2026-12-30-pi-service-decommissioning.md) retired nine unnecessary containers, reduced measured RAM use from 2.4 GiB to approximately 1.0 GiB and increased available storage from 8.1 GB to 17 GB at the change checkpoint. Authentication dependencies were migrated, backups were copied off-device and SHA-256 verified, and five Uptime Kuma monitors passed initial checks. Full application restore testing is not claimed.

The [PowerShell infrastructure console](docs/engineering-journal/entries/2026-12-30-powershell-infrastructure-console.md) provides dedicated SSH key authentication, a saved alias, private service shortcuts and a verified read-only remote health command. Version 1.1's interactive menu was demonstrated; v1.2 Hyper-V inventory and network-diagnostic retests remain outstanding.

## Historical portfolio milestone — September 2026

Astra's remote-access path is now validated end-to-end. The Raspberry Pi advertises the home LAN as a Tailscale subnet route, the route is approved in the Tailscale admin console, and Tailscale Split DNS sends queries for the private home.arpa namespace to AdGuard Home. Nginx Proxy Manager terminates HTTPS for the private service portal using an Astra-issued wildcard certificate chained to the Astra Root CA. An authorised iPhone successfully loaded the private portal over cellular data with Tailscale enabled.

The exact private DNS names, home IP addresses, certificate material and device identifiers are intentionally not published in this repository. The public documentation records the architecture and validation outcome without exposing the live environment.

A self-hosted RustDesk OSS service was added to the Pi during this historical exercise. On 27 September 2026 the Windows client registered through Tailscale and reached the Ready state. That checkpoint demonstrated registration only, not remote control. The RustDesk server was subsequently decommissioned in CHG-001 on 30 December 2026.



Recorded evidence covers a successful scheduled encrypted Restic backup to Azure, a retention dry run with no deletions, and an isolated disposable-file restore verified by matching SHA-256 hashes and byte comparison. These results demonstrate backup execution and recovery of the selected test file, not complete application recovery. See the [9 September backup and recovery evidence](evidence/2026-09-09-raspberry-pi-backup-recovery.md).

The read-only AD inventory script also has [six passing local mocked Pester tests recorded on 8 September](evidence/2026-09-08-ad-inventory-unit-tests.md). Live AD execution and CI success remain separate, unverified claims.

A reusable [Discord Server Bootstrapper](tools/discord-server-bootstrapper/README.md) has now been added after successfully completing the Astra server-structure build. It uses a JSON layout, local `.env` secrets, preview/apply modes, explicit confirmation and non-destructive reruns. See the [Discord bootstrapper evidence note](evidence/2026-09-09-discord-server-bootstrapper.md).

**Next milestone:** complete alert routing and perform a bounded outage of one disposable container, documenting healthy → down → recovered monitoring states, detection delay, rollback and lessons learned. No essential service or remote-access dependency should be stopped. Repository integrity and application-level restore validation remain outstanding.

See the [detailed evidence checklist and controlled outage plan](evidence/portfolio-evidence-checklist.md) for completed evidence, remaining checks, safety gates and acceptance criteria.

## Astra Engineering Journal

The [Astra Engineering Journal](docs/engineering-journal/README.md) records the reasoning behind significant changes as the lab evolves. It complements the stable documentation and reviewed evidence by capturing problems, constraints, options considered, architecture decisions, experiments, measurements, failures, lessons learned and next actions.

A new [Astra Intune Baseline](docs/intune/README.md) now defines the proposed endpoint-management and Conditional Access policy stack. It deliberately separates design from validated deployment, with a policy register and rollout/evidence model so future Intune work can be tested safely before automation.

The journal includes:

- chronological engineering entries;
- Architecture Decision Records (ADRs);
- repeatable experiment records;
- research notes;
- periodic engineering reflections.

This creates a traceable path from **problem → decision → implementation → validation → evidence → reflection** while keeping proposed work clearly separate from validated results. It also preserves research-ready material that may later support a degree project or dissertation without claiming that the lab automatically satisfies any academic assessment requirement.

## Reference architecture

The diagram below is an illustrative portfolio design, not a copy of my actual network. It uses fictional names and addresses. Only the relationships documented as completed should be treated as implemented.

```mermaid
flowchart TB
    A[Administrator workstation] --> B[Private management access]
    B --> C[Azure lab network]
    B --> D[Home lab network]
    C --> E[Windows Server / AD DS]
    E --> F[Lab users and computers]
    D --> G[Raspberry Pi 5]
    G --> H[Docker / Portainer]
    H --> I[Uptime Kuma]
    H --> J[AdGuard Home]
    H --> N[NGINX Proxy Manager / Homepage]
    A -->|SSH alias / read-only checks| G
    I -. Notification validation pending .-> P[Operations notifications]
    G --> K[Backup repository]
    E -. Planned and subject to validation .-> L[Microsoft Entra ID]
    D -. Planned segmentation .-> M[VLANs and routed subnets]
```

See [Architecture](docs/architecture.md) and [Remote Access](docs/remote-access.md) for trust boundaries, private DNS, Tailscale routing and certificate considerations.

## Repository structure

```text
astra-infrastructure-lab/
├── README.md
├── SECURITY.md
├── .gitignore
├── docs/
│   ├── architecture.md
│   ├── active-directory.md
│   ├── operations.md
│   ├── backup-recovery.md
│   ├── raspberry-pi-operations.md
│   ├── remote-access.md
│   ├── validation.md
│   ├── roadmap.md
│   ├── intune/
│   │   ├── README.md
│   │   ├── policy-register.md
│   │   ├── conditional-access-baseline.md
│   │   ├── device-management-baseline.md
│   │   └── rollout-validation.md
│   └── engineering-journal/
│       ├── README.md
│       ├── entries/
│       ├── decisions/
│       ├── experiments/
│       ├── research-notes/
│       └── reflections/
├── scripts/
│   ├── README.md
│   ├── Get-AstraADHealth.ps1
│   └── Run-AstraResticRestoreDrill.sh
├── tests/
│   └── Get-AstraADHealth.Tests.ps1
├── tools/
│   └── discord-server-bootstrapper/
│       ├── README.md
│       ├── setup.py
│       ├── layout.py
│       ├── layout.json
│       ├── requirements.txt
│       └── tests/
├── evidence/
│   ├── README.md
│   ├── 2026-09-08-ad-inventory-unit-tests.md
│   ├── 2026-09-09-raspberry-pi-backup-recovery.md
│   ├── 2026-09-09-discord-server-bootstrapper.md
│   ├── portfolio-evidence-checklist.md
│   └── backup-restore-evidence-template.md
└── examples/
    └── README.md
```

This repository intentionally does not contain live deployment secrets, actual AD exports, production policies, private DNS records or real backup archives. Future scripts and infrastructure-as-code examples will be added only after review and lab validation.

## What the project demonstrates

The emphasis is on infrastructure engineering rather than simply installing products. Each workstream should demonstrate requirements, design choices, implementation, security considerations, evidence of testing, failure handling and lessons learned.

The [Active Directory](docs/active-directory.md) notes record identity and policy exercises. The [Astra Intune Baseline](docs/intune/README.md) documents the proposed Conditional Access, compliance, endpoint-security, update, application and BYOD controls together with a staged validation model. [Operations](docs/operations.md) covers Linux, containers and service operations. [Backup and Recovery Engineering](docs/backup-recovery.md) separates backup execution, retention, repository integrity and recovery, with a reusable disposable restore drill. [Remote Access](docs/remote-access.md) records the validated private-access, Split DNS and TLS architecture. [Validation](docs/validation.md) defines how results are recorded without inventing test outcomes. The [Roadmap](docs/roadmap.md) separates completed work from the next stages of learning. The [Engineering Journal](docs/engineering-journal/README.md) preserves the reasoning, decisions, experiments and reflections behind significant changes. The [Discord Server Bootstrapper](tools/discord-server-bootstrapper/README.md) provides a reusable automation example for configuration-driven service setup.

## First practical automation example

The [read-only AD inventory script](scripts/README.md) provides a concrete, reviewable starting point for PowerShell automation. It collects domain, forest and domain-controller metadata, supports optional replication-failure queries, and includes mocked Pester tests. It does not change directory objects or write files unless a local report path is explicitly supplied. Six local mocked tests are [recorded as passed](evidence/2026-09-08-ad-inventory-unit-tests.md); live-lab execution and CI success are not yet verified.

## Network troubleshooting automation

[Astra Network Triage](tools/network-triage/README.md) collects read-only Windows network configuration, name-resolution, ICMP, TCP and optional HTTP/HTTPS evidence for a selected service. It includes structured reports, next-check guidance, mocked and loopback tests, and [planned controlled fault scenarios](tools/network-triage/LAB-SCENARIOS.md). Runtime and lab validation are tracked separately; illustrative output is not live evidence.

## Getting started

This is not a one-command deployment. Begin with the reference architecture and select a single workstream. Use isolated lab infrastructure, take a suitable snapshot or backup, and follow the relevant official product documentation. Replace every example hostname, domain and IP address with values appropriate to your own authorised lab.

For Windows Server work, start with a disposable VM and a lab-only directory. For Linux work, use a separate test VM or Pi where a mistake cannot interrupt essential home services. Never paste example commands into an employer environment or expose management services to the public internet.

## Related projects

- [Entra Dynamic Group Rule Builder](https://github.com/localhostjohn/Entra-Dynamic-Group-Rule-Builder)
- [AZ-104 Sprint](https://github.com/localhostjohn/az-104-sprint)
- [Astra DNS Blocklist](https://github.com/localhostjohn/astra-blocklist)
- [Ethical Hacking Command Reference](https://github.com/localhostjohn/ethical-hacking-command-reference)

## References

- [Microsoft Learn: Windows Server](https://learn.microsoft.com/windows-server/)
- [Microsoft Learn: Active Directory Domain Services](https://learn.microsoft.com/windows-server/identity/ad-ds/)
- [Microsoft Learn: Azure](https://learn.microsoft.com/azure/)
- [Microsoft Learn: Microsoft Entra](https://learn.microsoft.com/entra/)
- [Microsoft Learn: Microsoft Intune](https://learn.microsoft.com/mem/intune/)
- [Microsoft Learn: Conditional Access](https://learn.microsoft.com/entra/identity/conditional-access/)
- [Docker documentation](https://docs.docker.com/)
- [Tailscale documentation](https://tailscale.com/kb/)
- [Prometheus documentation](https://prometheus.io/docs/)
- [Grafana documentation](https://grafana.com/docs/)
- [Restic documentation](https://restic.readthedocs.io/)

## Security and publication

See [SECURITY.md](SECURITY.md). All public examples are based on personal lab environments or fictional data. Employer infrastructure, internal configuration, credentials and confidential information are not published here.

Maintained by John Weekes as a personal learning portfolio. The repository is not affiliated with or endorsed by the vendors whose products are referenced.


## Windows Server and virtualisation documentation

The [Windows Server & Virtualisation documentation](docs/windows-server/README.md) covers the current Hyper-V foundation, historical VirtualBox and separate personal Azure IaaS Windows Server lab workstreams, AD DS/DNS, Group Policy, least-privilege delegation and a validation/recovery runbook. Historical exercises are distinguished from current configuration and tests that have not been rerun. These documents are a portfolio evidence framework, **not a claim of production ownership or completed live acceptance testing**.
