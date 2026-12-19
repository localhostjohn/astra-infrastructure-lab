# ASTRA-CR-015 — Windows 11 domain client and pilot user policy

**19 December 2026 | Implemented and accepted for the defined pilot scope.**

This record uses fictional machine/domain labels and documentation-only IP addresses. It summarises observed lab evidence, not an employer environment, production configuration or a raw directory export.

## Objective and change scope

Provision one Hyper-V Windows 11 client, join it to the existing AD DS forest in the Pilot Devices OU, verify authentication and secure channel, and demonstrate that a user-scoped session-security GPO applies to the intended test identity but not to a control identity outside its linked OU. Leave both temporary test identities disabled at completion.

## Preconditions and recovery decision

- A powered-off DC export was completed before joining the workstation. Both exported VHDX containers passed Test-VHD; configuration files were present. This is a same-host cold copy, not an independently stored or restore-tested backup. See [recovery baseline](gen4-recovery-baseline.md).
- After startup, all six core AD services were running. DCDiag Connectivity, Advertising, SysVolCheck, NetLogons and Services passed.
- NTP initially reported Local CMOS Clock; guarded manual rediscovery restored external synchronization (stratum 5, leap indicator 0, last sync error 0). Startup recurrence remains open ([INC-006](incidents/ASTRA-INC-006.md)).
- The controlled post-CR-014 system-state backup retry completed successfully and its catalogue listed System State. The failed historical entry remains partial; the earlier two valid catalogue entries were retained. See [backup record](gen4-system-state-backup.md) and [INC-008](incidents/ASTRA-INC-008.md). This successful backup predates the workstation domain join.

## Client deployment and network checks

| Item | Observed |
|---|---|
| Client | LAB-W11-01, Hyper-V Generation 2 |
| OS | Windows 11 Enterprise Evaluation; OS caption verified, build 26300 |
| Initial networking | APIPA; no DHCP-provided IPv4 address |
| Address configuration (fictional) | 192.0.2.100/24; gateway 192.0.2.1; DNS 192.0.2.10 (DC only) |
| Preflight | Same virtual switch as DC; proposed address did not respond and neighbour resolution was incomplete (not a guarantee of vacancy) |
| Client rename | Initial insufficient-access error; subsequently renamed successfully |
| Final address state | Preferred |
| Gateway and DC ICMP | 4/4 replies each |
| AD DNS discovery | Correct LDAP SRV target, TCP port 389 and DC address |
| External DNS / HTTPS | Public name resolved; TCP 443 connectivity succeeded |
| DC locator | Correct DC, site, writable directory, LDAP, KDC and time-service flags |
| Licensing | Initial Notification mode; supported online activation succeeded; evaluation expires 19 March 2027 |

The network change and join were guarded against the wrong machine. A domain join attempt made in the DC console was blocked by the guard; the intended operation was then completed on the workstation. No public activation keys or live network identifiers are included.

## Join and authentication acceptance

The Pilot Devices OU existed and no same-name AD computer was found before joining. The workstation joined the intended domain with prompted authorised credentials and an explicit OU path; the operation reported success. After restarting:

| Validation | Actual | Result |
|---|---|---|
| Domain membership | PartOfDomain = True | Pass |
| Secure channel | Test-ComputerSecureChannel = True | Pass |
| Computer account | Enabled; Devices / Pilot Devices | Pass |
| In-scope domain user authentication | Correct user identity on member workstation | Pass |
| Out-of-scope domain user authentication | Correct control identity on same workstation | Pass |

A separate local recovery account was used during setup. No privileged domain account was required for the pilot's interactive user sessions. DC locator flags alone are not a Kerberos ticket inspection.

## Pilot Group Policy

Policy: **ASTRA - Pilot - User Session Security**.

- Enabled, non-enforced user GPO link: Testing and Development / Test Users.
- Authenticated Users has GpoApply; no direct link to Pilot Devices. User scope is determined by the user OU, not merely by the computer's OU.
- GPO report confirmed the four settings below. No broader workstation baseline or Intune policy was deployed as part of this test.

| Setting | Configured value |
|---|---|
| Enable screen saver | Enabled |
| Force specific screen saver | scrnsave.scr (Blank) |
| Password protect the screen saver | Enabled |
| Screen saver timeout | 120 seconds |

### Positive case — LAB-SD-TST01

The in-scope synthetic user belongs to Test Users and had no additional direct group memberships at preflight. It was temporarily enabled for the test using privately supplied credentials. The user signed into the Windows 11 guest; whoami and the user RSoP identified the expected account. Group Policy results at 20:12 showed the pilot GPO applied from the lab DC (policy last applied 20:11). The user token showed a standard-user context.

The user's policy registry values under HKCU\Software\Policies\Microsoft\Windows\Control Panel\Desktop were inspected:

| Value | Actual |
|---|---|
| ScreenSaveActive | 1 |
| ScreenSaverIsSecure | 1 |
| ScreenSaveTimeOut | 120 |
| SCRNSAVE.EXE | scrnsave.scr |

The executable existed. Screen Saver Settings showed Blank, two minutes, password protection checked and policy-managed fields unavailable for editing. An initial idle observation was inconclusive; after repeating the idle test, a lock screen was observed and the user confirmed a password was required to return to the desktop. This supports the expected behaviour; the exact elapsed time was not independently timed or other possible lock mechanisms isolated.

The Hyper-V enhanced session (RDP-based) rejected this account's remote interactive logon. Basic console session was used instead without granting additional remote-logon rights. This does not establish a general RDP-denial policy.

### Negative case — LAB-SD-CTRL01

The control user is in Accounts / Operations, outside Test Users. It was temporarily enabled for the test, signed in to the same workstation, and identity was verified. User RSoP at 20:36 showed no applied user GPOs; the pilot policy was absent. Screen Saver Settings showed (None), an editable selection, and password protection unchecked. The negative registry check was not captured because clipboard transfer was unavailable in the basic console session. RSoP and the UI contrast establish the tested scope exclusion; no claim of an independently measured no-lock duration is made.

### Cleanup and acceptance

Both pilot test accounts were subsequently verified disabled (Enabled = False). Password removal, cached-ticket revocation and session termination were not independently verified. No workforce accounts were enabled for this exercise.

| Test | Result |
|---|---|
| Client installation, activation, network and DC discovery | Pass |
| Domain membership, secure channel and correct computer OU | Pass |
| Positive standard-user sign-in and GPO application | Pass |
| Configured screen saver settings and observed password-required resume | Pass |
| Negative control-user GPO exclusion | Pass |
| Disable both temporary test accounts | Pass |

## Rollback and follow-up

Retain the pilot-only policy link; if rollback is required, review the existing link and settings, disable or remove only the change-specific link, then validate the resulting user policy after refresh. Rollback was not executed in this acceptance exercise. Do not remove the computer from the domain without confirming local administrative access, credentials and recovery readiness.

- Refresh the system-state baseline after the domain join and pilot tests; verify guest/host free space, catalogue recovery categories and backup events before considering further major changes.
- Complete CR-014 effective delegated password reset/unlock, out-of-scope denial and revocation tests. GPO scope testing is not a delegated AD access test.
- Investigate automatic NTP recovery, review outstanding directory warnings, configure backup scheduling/retention and preserve independently stored copies.
- Plan an isolated restore test. No recovery, multi-DC replication, resource permission or hybrid identity acceptance is claimed.
- Park file-server deployment, broader GPO baselines, Intune and Entra synchronization until their separately scoped gates; retain the AZ-104 study priority.

Evidence was summarised from operator-provided command outputs and screen observations. Raw screenshots, credentials, actual directory names, paths, MACs, GUIDs and private IP addresses are intentionally not published.
