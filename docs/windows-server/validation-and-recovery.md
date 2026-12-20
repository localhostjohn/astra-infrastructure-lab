# Windows Server, AD DS and Virtualisation — Validation & Recovery

**Status:** Historical plan prepared 2026-11-16; Generation 4 dated acceptance evidence through 20 December 2026 is recorded below. This documentation records user-operated lab tests; no additional live test ran through the editor.

## Evidence discipline

Every result must record environment (VirtualBox or Azure), date/time and time zone, operator, objective, prerequisites, non-sensitive command/method, expected outcome, actual outcome, pass/fail/not-run, rollback and a link to sanitised evidence. Do not promote a plan, screenshot or mocked test to a passed live test.

## Baseline register

| ID | Environment | Check | Status |
| --- | --- | --- | --- |
| WIN-VB-01 | VirtualBox | Host/hypervisor version and VM inventory | Not run |
| WIN-VB-02 | VirtualBox | Virtual networking and guest isolation | Not run |
| WIN-VB-03 | VirtualBox | Windows Server roles and services | Not run |
| WIN-AZ-01 | Azure | VM inventory, size, state and access path | Not run |
| WIN-AZ-02 | Azure | VNet DNS, NSG and administrative exposure | Not run |
| WIN-AD-01 | Each applicable lab | Domain/DC enumeration, DNS SRV and DCDIAG | Not run |
| WIN-AD-02 | Each applicable lab | Disposable domain-client sign-in | Not run |
| WIN-GPO-01 | Each applicable lab | Applied restriction + allowed exception | Not run |
| WIN-SEC-01 | Each applicable lab | Delegated allowed + denied actions | Not run |
| WIN-SA-01 | Applicable lab | Scheduled task runs under intended identity | Not run |
| WIN-REC-01 | Disposable lab | Defined recovery and rollback exercise | Not run |

Historical AD DS and service-account exercises are described in [active-directory.md](../active-directory.md). Six **mocked Pester tests** are documented at [AD inventory unit-test evidence](../../evidence/2026-09-08-ad-inventory-unit-tests.md); they are separate from these live checks.

## Read-only baseline collection

On a Windows Server VM:

```powershell
$PSVersionTable.PSVersion
Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion, OsBuildNumber
Get-WindowsFeature AD-Domain-Services, DNS
Get-NetIPConfiguration
Get-Service NTDS, DNS -ErrorAction SilentlyContinue
```

On a host with AD administrative tools and appropriate permissions:

```powershell
Import-Module ActiveDirectory
Get-ADDomain
Get-ADDomainController -Filter *
Get-ADReplicationFailure -Target * -Scope Domain -ErrorAction SilentlyContinue
```

Replication results are meaningful only in the context of a confirmed topology. A single-DC environment cannot demonstrate multi-DC replication.

Use `dcdiag /test:dns` and `gpresult /r` selectively as appropriate. Sanitise outputs before publishing.

## Recovery design and safety

**VirtualBox:** A snapshot is a temporary rollback mechanism, not a backup. Record the VM backup location, storage dependency and restore scope. Test with a disposable server; do not roll back a live or multi-DC AD environment casually.

**Azure:** Confirm backup method, storage scope, VM power state and cost. Do not equate recovery-point creation with a tested recoverable domain controller. Prefer a separated disposable restore target for validation and consult supported AD DS recovery procedures.

For any domain controller, review authoritative/non-authoritative restore requirements, directory database consistency, SYSVOL, DNS and post-restore authentication before selecting a recovery method. Do not restore a production controller as a learning exercise.

## Runbook: safe controlled failure

1. Select a **non-critical disposable VM or test client**, not a live domain controller serving other clients.
2. Confirm backup/recovery path and admin access independently of the target.
3. Capture a healthy baseline and expected failure/impact.
4. Perform one bounded change (e.g. disable a disposable client's test DNS setting), documenting the exact change privately.
5. Observe resolution/sign-in failure without expanding the outage.
6. Restore the original setting; verify recovery, DNS and authentication.
7. Record timestamps, actual results, unexpected effects and improvement actions.

This sequence is an **example** and has not been executed here.

## Evidence record template

```markdown
# WIN-<ID> — <Test title>
- Date/time zone:
- Lab/environment:
- Build/version (sanitised):
- Goal and acceptance criterion:
- Preconditions and safety/rollback gate:
- Method / non-sensitive commands:
- Expected result:
- Observed result:
- Status: PASS / FAIL / NOT RUN / BLOCKED
- Sanitised evidence link:
- Remediation, retest and lessons:
```

## Sign-off

- [x] Documentation and safe, read-only checks prepared.
- [ ] Local VirtualBox current-state inventory independently captured.
- [ ] Azure VM current-state inventory independently captured.
- [ ] Live AD DS, DNS, GPO, delegation and service-account checks completed.
- [ ] One bounded fault and recovery exercise completed.
- [ ] Results, dates and evidence links reviewed and published safely.

**Portfolio conclusion:** The current artefacts provide a traceable implementation history and a repeatable validation plan. They do **not** yet evidence a presently healthy or production-ready Windows infrastructure.

## Generation 4 evidence checkpoint — 18 December 2026

This new Hyper-V workstream is separate from the earlier VirtualBox/Azure register above.

| Check | Status | Evidence |
|---|---|---|
| Targeted core DC services and five DCDiag tests | Pass | [CR-014 preflight](gen4-rbac-implementation.md) |
| All 45 OU protections | Pass | [CR-013](gen4-ou-implementation.md) |
| Workforce, role/resource groups and memberships | Pass | [CR-014](gen4-rbac-implementation.md) |
| Scoped OU and child ACE inspection | Pass (structural only) | [CR-014](gen4-rbac-implementation.md) |
| Effective permitted/denied delegation and revocation | Not run | [CR-014 test matrix](gen4-rbac-implementation.md) |
| NTP automatic cold-start recovery | Failed at checkpoint; manual recovery passed | [INC-006](incidents/ASTRA-INC-006.md) |
| Pre-CR-014 system-state backup / catalogue | Pass | [Backup](gen4-system-state-backup.md) |
| Post-CR-014 backup / catalogue | Failed (partial, System State absent) | [INC-008](incidents/ASTRA-INC-008.md) |
| Isolated restore; client sign-in; effective GPO/SMB; hybrid identity | Not run | [Directory design](gen4-directory-design.md) |

No additional live tests were run as part of the documentation edit.

## Generation 4 evidence checkpoint — 19 December 2026

| Check | Status | Evidence |
|---|---|---|
| Pre-join cold export | Pass for completion and VHDX checks only | [Recovery baseline](gen4-recovery-baseline.md) |
| Core DC services and targeted DCDiag | Pass | [CR-015](gen4-client-policy-implementation.md) |
| Automatic external NTP on startup | Failed; manual rediscovery passed | [INC-006](incidents/ASTRA-INC-006.md) |
| Post-CR-014 backup controlled retry | Pass (CLI and catalogue); root cause open | [INC-008](incidents/ASTRA-INC-008.md) |
| Windows 11 join, secure channel, OU | Pass | [CR-015](gen4-client-policy-implementation.md) |
| In-scope user policy and password-required resume | Pass for pilot | [CR-015](gen4-client-policy-implementation.md) |
| Out-of-scope user policy exclusion | Pass (RSoP and UI; registry not captured) | [CR-015](gen4-client-policy-implementation.md) |
| Pilot account cleanup | Both disabled | [CR-015](gen4-client-policy-implementation.md) |
| Effective delegated AD permissions and revocation | Not run | [CR-014](gen4-rbac-implementation.md) |
| Post-join recovery baseline, independent copy and isolated restore | Outstanding | [Backup](gen4-system-state-backup.md) |
| SMB permissions, broader GPO baseline, hybrid identity | Not run | [Directory design](gen4-directory-design.md) |

Latest accepted checks are point-in-time lab results. No restore was executed; no additional live tests were run through this documentation edit.

## Generation 4 evidence checkpoint — 20 December 2026

Environment: personal Hyper-V lab, operator: lab owner. Times are guest-reported local timestamps. Evidence sanitised; no raw output or identifiers published.

| Check | Status | Evidence |
|---|---|---|
| Scoped positive reset and genuine lockout/unlock | Pass | [CR-014](gen4-rbac-implementation.md) |
| Negative control reset/unlock | Pass (denial; separate post-denial locked flag not captured for unlock) | [CR-014](gen4-rbac-implementation.md) |
| Revocation after role removal | Initial fail; pass after ADWS restart and refreshed credentials | [CR-014](gen4-rbac-implementation.md) |
| Three test identities disabled/unlocked, test policy removed, role empty | Pass | [CR-014](gen4-rbac-implementation.md) |
| ADWS, DFSR, DNS, Netlogon, NTDS, W32Time | All running | Dated operator output |
| DCDiag quiet checks | No failures reported | `dcdiag /q` |
| Basic DNS test, DC SRV lookup | Pass | `dcdiag /test:DNS /DnsBasic`; explicit LDAP SRV lookup |
| External time synchronisation | Pass at checkpoint; stratum 5, leap indicator 0, last sync 17:05:08 | `w32tm /query /status` and `/source`; [INC-006](incidents/ASTRA-INC-006.md) |
| New post-join system-state backup / catalogue | Pass; completed 17:40, version 12/20/2026-17:16 | [Backup](gen4-system-state-backup.md) |
| Retention and independent media protection | Open; catalogue no longer lists two older versions | [Backup](gen4-system-state-backup.md) |
| Isolated restore, automatic cold-start NTP, other privilege/resource tests | Not run / open | [Phase 1 sign-off](gen4-phase1-signoff.md) |

Phase 1 accepted only for defined, proven lab scope. Historical VirtualBox/Azure baseline register remains separate. Current DC health results are checkpoint-specific, not proof of all historical warnings resolved or production readiness.
