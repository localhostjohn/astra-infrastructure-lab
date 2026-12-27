# Astra Infrastructure Lab Roadmap

Astra is a hybrid infrastructure engineering lab used to design, automate, secure, monitor, troubleshoot and document Windows, Linux, networking and Azure infrastructure.

The current priority is **consolidation rather than expansion**. New services should only be added when they provide a capability the existing platform genuinely lacks and the additional operational complexity is justified.

## Engineering principle

All significant Astra work should move through the same lifecycle:

> **Depth → Automation → Resilience → Documentation**

1. **Depth** — understand the service, dependencies, protocols, security model and failure modes.
2. **Automation** — replace repeatable manual work with version-controlled configuration, scripts, Docker Compose, PowerShell or Bicep where appropriate.
3. **Resilience** — test failure, backup, restore and recovery rather than assuming they work.
4. **Documentation** — record architecture, decisions, validation, incidents, recovery steps and lessons learned.

A workstream is not complete simply because a service is installed.

## NOW — Consolidate the Astra Pi platform

### 1. Establish and maintain a known-good baseline

Keep GitHub documentation aligned with the validated lab state. Verify the sanitised inventory, dependencies, access paths, DNS, time synchronisation, storage, Docker state and recovery information before restructuring services.

**Evidence:** architecture documentation, generated inventory, validation notes and runbooks.

### 2. Service access architecture — Nginx Proxy Manager, PKI and Authentik

Nginx Proxy Manager remains the reverse-proxy/TLS layer and Authentik should provide application authentication only where it adds value. Preserve Tailscale as the remote network-access boundary and retain an emergency management path for critical infrastructure services.

**PKI & Device Trust Phase 2A is complete.** The two-tier internal CA hierarchy is now validated across Windows and macOS administrator endpoints using unique device certificates. Positive and negative mTLS tests have passed on both platforms.

Portainer is the first administration service protected by selective mTLS through Nginx Proxy Manager. A client certificate is required before the Portainer application is reached, and the direct Portainer management path is deliberately retained as a recovery route.

Portainer has also been upgraded from 2.45.0 to 2.45.1 with a pre-change backup and post-upgrade validation. The upgrade exposed a hidden dependency on Docker container-name resolution in the reverse-proxy upstream; the proxy now targets the host-published Portainer service through a stable management address instead. mTLS enforcement and direct recovery access were revalidated after the change.

The next PKI step is to decide whether another trusted device needs enrolment and then design the recovery model for protecting Nginx Proxy Manager itself. Do not protect NPM until its bypass/recovery path has been explicitly tested.

Do not place critical recovery dependencies behind an authentication or certificate chain that could prevent recovery during an Authentik, PKI or reverse-proxy failure. Preserve a documented direct recovery route for critical management services.

**Evidence:** architecture decision, certificate-chain validation, mTLS positive/negative test, protected-service matrix and recovery/bypass procedure.

### 3. DNS — AdGuard Home

Finish the Astra DNS baseline. Keep private DNS and Tailscale Split DNS reliable while applying sensible advertising/tracking/telemetry filtering. Streaming and core service reliability take priority over aggressive blocking.

Document upstream DNS, local/private records at a sanitised level, filtering policy, client behaviour and the recovery path if AdGuard becomes unavailable.

**Evidence:** DNS validation, filtering tests, service-reliability checks and recovery notes.

### 4. Observability rationalisation

Give each existing monitoring component a clear responsibility rather than adding another monitoring product:

- **Prometheus** — metrics collection and time-series data.
- **Grafana** — dashboards and visualisation.
- **Uptime Kuma** — service availability and endpoint checks.
- **NetAlertX** — network-device discovery/presence and change awareness.
- **Homepage** — service portal/status surface, not the monitoring system of record.

Remove unnecessary overlap only after validating that required visibility is retained.

**Evidence:** monitoring responsibility matrix, dependency map, alert/check tests and updated diagrams.

### 5. Docker operational audit

Audit the Pi containers and supporting configuration. For each important service record its purpose, image/version approach, Compose/configuration source, volumes, networks, ports, restart policy, health check, dependencies, secrets handling, backup requirement and recovery method.

Move repeatable configuration into version-controlled, sanitised deployment definitions where safe to do so. Never commit credentials, private keys, live tokens or sensitive infrastructure identifiers.

**Evidence:** service inventory, sanitised Compose/configuration, validation and operational runbook updates.

### 6. Storage validation

Do not place trusted Astra or personal data on storage that has not passed capacity and integrity validation. The previously questionable high-capacity external device remains unsuitable for trusted storage until it is independently verified.

**Evidence:** storage validation results and documented decision before production-like use.

### 7. Backup and recovery

Define what must be backed up, where backups are stored, retention expectations and the exact restore sequence. Include configuration and persistent data needed to rebuild the Pi platform.

Perform a restore test using disposable/test data before treating the backup design as validated. Record checksums or other integrity evidence where appropriate.

The long-term objective is a documented and increasingly automated rebuild path from a fresh Raspberry Pi OS installation to a validated Astra platform.

**Evidence:** backup inventory, restore log, recovery runbook, validation results and measured recovery observations.

### 8. Controlled failure testing

Once the baseline and recovery paths are established, deliberately test representative failures such as a stopped container, DNS outage, broken proxy path or configuration rollback. Diagnose and recover using the documented process.

Record useful failures as engineering evidence rather than hiding them.

**Evidence:** incident/experiment records, diagnosis, root cause, recovery steps and lessons learned.

## NEXT — Azure, Windows and automation

### 9. Continue Azure Infrastructure as Code with Bicep

Complete the current Bicep milestone before expanding the Azure environment. Use parameterised, version-controlled templates for networking, NSGs, NICs and selected compute resources. Validate deployments and teardown while controlling Azure cost.

**Evidence:** Bicep templates, deployment validation, architecture notes and cleanup record.

### 10. Complete the Windows Server infrastructure lab

Bring the existing Azure Windows Server VM online only for planned work sessions. Continue AD DS, DNS, OU/group design, service accounts, delegated administration, GPO and directory-health work.

Prefer repeatable PowerShell checks and configuration where appropriate.

**Evidence:** sanitised scripts, directory design, test matrix, troubleshooting records and validation output.

### 11. Hybrid identity

After the on-premises identity baseline is stable, complete the planned Microsoft Entra hybrid-identity work in controlled scope. Validate UPN design, synchronisation scope, privileged administration, MFA/security controls and lifecycle behaviour before expanding the design.

**Evidence:** architecture decision, synchronisation scope, positive/negative identity tests and rollback notes.

### 12. Automation maturity

Gradually reduce manual rebuild/configuration work using PowerShell, Bicep, Docker Compose and Astra's automated documentation tooling. Automation should solve an understood manual process rather than obscure how the platform works.

**Evidence:** scripts/templates, tests, before/after process documentation and failure handling.

## LATER — justified extensions

These are valuable but should not distract from consolidation:

- Network segmentation/VLAN design and validation.
- Further Intune/endpoint-management lab work.
- Additional resilience or secondary-host experiments.
- Storage/cloud-service expansion after trustworthy storage is available.
- Additional services only where a documented capability gap exists.

The OpenWrt travel router remains a useful standalone networking project. It should be maintained and documented without becoming a dependency of the core Astra platform. Tailscale remains installed on endpoints rather than the travel router.

## Service acceptance standard

An important Astra service should eventually have all of the following documented:

| Area | Required understanding |
| --- | --- |
| Purpose | Why the service exists and what capability it provides |
| Deployment | How it is installed/recreated and where configuration lives |
| Dependencies | DNS, networking, storage, identity and other service dependencies |
| Security | Authentication, exposure, secrets and least-privilege considerations |
| Monitoring | How availability/health is observed |
| Backup | What configuration/data must be protected |
| Recovery | How the service is restored or bypassed during failure |
| Validation | Evidence that the intended path actually works |
| Limitations | What has not yet been proven |

## Change gate for new services

Before adding another platform or container, answer:

1. Does Astra genuinely lack this capability?
2. Can an existing component already provide it?
3. Does it materially contribute to infrastructure-engineering learning or lab operation?
4. Is the additional operational and recovery complexity justified?

If those questions do not produce a clear case, record the idea for later rather than deploying it.

## Completion criteria

A workstream is complete when its **purpose, design, implementation, validation, limitations, recovery considerations and lessons learned** are documented.

An incomplete or failed experiment is still valuable portfolio evidence when accurately explained.

The objective is not to maximise the number of services in Astra. The objective is to demonstrate that the environment can be **understood, automated, operated, troubleshot and recovered**.


## Windows Server virtualisation evidence workstream — 16 November 2026

**Documentation published:** [Windows Server & Virtualisation](windows-server/README.md) now provides separate VirtualBox and Azure IaaS runbooks, AD DS/DNS and GPO/security notes, and a validation/recovery register. This completes the documentation **structure**, not the live testing.

**Next acceptance gates:** inventory the real VirtualBox and Azure VM configuration privately; verify AD DS/DNS health, effective GPO application, permitted/denied delegated actions and scheduled-task identity; then run one safe disposable recovery test. Publish dated, sanitised evidence in the [validation register](windows-server/validation-and-recovery.md). Do not claim the Azure and VirtualBox labs are joined, replicated, continuously online or production-ready without evidence.


## Windows infrastructure workstream — December 2026 update

The local Generation 4 directory build is the current Windows professional-development priority; this does not invalidate the separate Pi or Azure workstreams. See the [Generation 4 foundation checkpoint](windows-server/gen4-foundation.md) and [phased directory roadmap](windows-server/gen4-directory-design.md). Complete AD foundations before enterprise storage or clustering; dates are flexible.

## Generation 4 acceptance — 16 December 2026 (historical)

CR-007 through CR-011 completed on the fresh Hyper-V build. CR-012 local offline export completed; independent copy and restore test pending. See [architecture](windows-server/gen4-hyperv-architecture.md), [patch validation](windows-server/gen4-patch-management.md) and [recovery baseline](windows-server/gen4-recovery-baseline.md). Next: verify startup, networking and credential recovery; manually install AD DS/DNS (CR-005), promote forest (CR-006), validate DNS and directory health, then implement OUs/groups/GPOs and client join. Hybrid identity, storage and clustering remain gated on directory foundations. Earlier Azure and Pi plans remain separate.

### Revised directory design and scope control

The [enterprise OU design](windows-server/gen4-directory-design.md) now uses a custom Accounts OU directly beneath the domain root, alongside Devices, Servers, Groups, Administration and other planned OUs. Preserve the built-in Users container and Domain Controllers OU. CR-013–015 follow forest validation. CR-016–019 (Tailscale subnet routing, grants, split DNS and security validation) remain deferred; dedicated always-on hardware and a secondary DC are parked. Prioritise the current Hyper-V DC01 build without hardware expansion.


## Generation 4 implementation — 17 December 2026

| Workstream | Status |
|---|---|
| CR-005 AD DS role / CR-006 forest | Implemented; core checks passed with exceptions recorded |
| DNS / NTP / AD sites | Implemented and validated at checkpoint |
| INC-005 / INC-006 | Recovery verified; root-cause and recurrence follow-up outstanding |
| Post-promotion system-state backup | Successful; one catalogue version verified, 17.71 GiB free-space decrease |
| CR-013 enterprise OUs | Implemented and accepted; 45 total OUs protected; repeat run 0 created / 36 skipped |
| CR-014 / CR-015 | Next: RBAC and delegation; then GPO and client testing |

See [directory implementation](windows-server/gen4-directory-implementation.md) and [system-state backup](windows-server/gen4-system-state-backup.md). Recheck DFSREvent after its event window, validate automatic NTP recovery, review LDAP/storage/VBS warnings, verify credentials privately, configure backup schedule and independent copy, and test restoration in isolation. No second DC, hybrid sync or VPN expansion yet. Keep AZ-104 and Azure learning as a separate January priority.

See [CR-013 implementation and acceptance](windows-server/gen4-ou-implementation.md) and [public OU provisioning example](../scripts/New-AstraOUStructure.ps1). Refresh the post-promotion recovery baseline after directory changes; restore testing remains outstanding.

## Generation 4 implementation — 18 December 2026

| Workstream | Status |
|---|---|
| Core services and targeted DCDiag | Passed; full historical event/warning retest outstanding |
| CR-013 OU baseline | 45/45 protections rechecked |
| Recovery baseline | Two system-state versions listed; third post-CR-014 version partial, System State absent |
| CR-014 workforce, roles, AGDLP | Provisioned; membership checks passed |
| CR-014 delegated Service Desk pilot | Two scoped ACEs and inheritance verified; effective allow/deny and revocation not yet tested |
| INC-006 | Startup failure repeated; manual recovery verified |
| INC-007 | PowerShell ADSI adapter corrected; structural retest passed |
| INC-008 | Partial system-state backup failure; read-only investigation performed; independent preservation and controlled retest pending |
| CR-015 | Planned after effective-access acceptance: staged GPO and domain client |
| File shares / Entra / Intune / VPN / second DC | Deferred pending foundation acceptance |

See [CR-014 implementation](windows-server/gen4-rbac-implementation.md), [backup](windows-server/gen4-system-state-backup.md) and [automation evidence](../scripts/README.md). Protect existing recovery points and resolve [INC-008](windows-server/incidents/ASTRA-INC-008.md) before further directory changes. Complete effective least-privilege tests, automatic time recovery, public script review, backup scheduling and independent isolated restore before expanding the estate. Retain the January AZ-104 priority.

## Generation 4 checkpoint — 19 December 2026 (historical)

| Workstream | Status |
|---|---|
| CR-013 OU baseline and core AD DS/DNS | Accepted at prior checkpoints; targeted DC health retest passed |
| CR-014 role provisioning and structural delegation | Provisioned; effective permitted/denied access and revocation pending |
| CR-015 Windows 11 client and pilot user GPO | Accepted for defined pilot; both test identities disabled |
| INC-008 backup | Successful controlled retry; root cause open |
| Local cold export | Completed and both disk containers validated; no isolated restoration |
| INC-006 automatic time recovery | Recurred; manual recovery verified |
| Recovery after CR-015 | Refresh required; independent copy, schedule/retention and restore test outstanding |
| File services, Entra/Intune, second DC, clustering | Deferred |

Next session (planned 20 December): review DC health/time and recovery capacity, plan a refreshed recovery baseline, run the CR-014 effective delegation and revocation matrix, disable temporary test identities and record the results. Reassess backup scheduling and independent isolated recovery. Prioritise January AZ-104 study before major infrastructure expansion; file services will be the next separately scoped deployment. See [CR-015](windows-server/gen4-client-policy-implementation.md).

## Current Generation 4 checkpoint — 20 December 2026

**Phase 1 lab foundation accepted; AZ-104 is now the primary study priority.** See the [sign-off](windows-server/gen4-phase1-signoff.md).

| Workstream | Disposition |
|---|---|
| Core directory, DNS, OU baseline | Point-in-time health passed; prior foundation accepted |
| CR-014 defined Service Desk delegation | Positive/negative reset and unlock tests, refreshed-context revocation retest and cleanup passed; broader privilege/resource tests open |
| CR-015 domain client and pilot GPO | Accepted for the defined pilot on 19 December |
| Recovery | New post-join System State backup completed and catalogue verified; independent copies, retention policy and isolated restore not yet validated |
| INC-006 / INC-008 | Current time synchronised; backup functionality recovered; root causes and durable resilience follow-up open |
| New infrastructure | Pause until AZ-104 study/exam priority is met; file server next separately scoped deployment |

No new VMs, hybrid identity, DHCP, file services, secondary DC, clustering, VPN expansion or wider endpoint policy in this phase. Continue maintenance necessary to preserve recovery points; plan independent offline copies and isolated recovery before expansion. Do not present the lab as production-ready. Use the existing Azure learning workstream rather than expanding the local estate.

## iSCSI SAN checkpoint — 27 December 2026

The [isolated Hyper-V iSCSI SAN](storage/iscsi-san-lab.md) now presents a 10 GiB LUN to a single authorised Windows client; CHAP login, NTFS volume and file-hash integrity passed. [Sanitised evidence](../evidence/2026-12-27-iscsi-san-validation.md) retains observed failures and corrections. SAN-12 passed: manual authenticated reconnect and unchanged stored file hash after shutdown/reboot. Next bounded SAN session: complete the separate Ubuntu initiator setup and test access denial with a positive authorised control. Plan a separate backup/restore and performance exercise; do not extend to clustering or multi-host access until the prerequisite controls and appropriate design are in place. Existing Tailscale remains; experimental VPN development is paused. AZ-104 remains the primary development focus, with other lab expansion deferred.
