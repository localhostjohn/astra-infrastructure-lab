# ASTRA-CR-014 — Role-based access and scoped administration

**Dates:** 18–20 December 2026. **Status:** Provisioning, ACL inspection and defined Service Desk password-reset/unlock, out-of-scope denial and refreshed-context revocation tests passed. Broader privilege and resource-access tests remain open. All names below are synthetic reference examples; no raw directory export, live endpoints, credential material or ACL identifiers are included.

## Objective and preparation

Separate workforce identity, business role, resource entitlement and delegated administration before introducing GPOs, client systems or hybrid identity. Preserve the built-in directory containers and privileged memberships. No real user accounts are required for this exercise.

Pre-change: all six core services (ADWS, DFSR, DNS, KDC, Netlogon, NTDS) running; targeted DCDiag Connectivity, Advertising, SysVolCheck, NetLogons and Services passed. All 45 OUs remained protected against accidental deletion. External PDC synchronization recovered following a repeat startup DNS failure ([INC-006](incidents/ASTRA-INC-006.md)). A fresh system-state backup was completed and catalogue-verified before provisioning ([backup record](gen4-system-state-backup.md)); isolated restore remains untested.

## Identity and role model

| Department | Synthetic disabled workforce accounts | Global security role example |
|---|---:|---|
| Executive | 2 | GG-EXE-Staff |
| Finance | 3 | GG-FIN-Staff |
| Human Resources | 3 | GG-HR-Staff |
| Operations | 3 | GG-OPS-Staff |
| Service Desk | 3 | GG-SD-Staff |
| End User Computing | 2 | GG-EUC-Staff |
| Infrastructure | 2 | GG-INF-Staff |
| Network Engineering | 2 | GG-NET-Staff |
| Cyber Security | 2 | GG-CYB-Staff |
| Cloud Engineering | 2 | GG-CLD-Staff |
| **Total** | **24** | **10 global groups** |

Users placed in the matching departmental OUs beneath Accounts, with technology teams beneath Digital and Technology. All were individually verified disabled; no initial passwords were assigned. The independent department query returned the same counts and disabled states. Global security role groups and domain-local resource groups are stored separately beneath Groups. Group membership is not inferred from an OU placement.

## Resource access model (AGDLP)

```mermaid
flowchart LR
  F[3 synthetic Finance accounts] --> GF[GG-FIN-Staff]
  H[3 synthetic HR accounts] --> GH[GG-HR-Staff]
  GF --> DF[DL-FIN-RW]
  GH --> DH[DL-HR-RW]
  DF -. Future Modify permission .-> FS[Finance folder]
  DH -. Future Modify permission .-> HS[HR folder]
```

Two further domain-local groups, DL-FIN-RO and DL-HR-RO, were created but are intentionally unassigned. Direct membership checks confirmed each RW group contains its respective global role group; recursive queries returned exactly three corresponding synthetic users each. **No SMB shares, NTFS/share permissions or actual resource access were assigned or tested.** The RW suffix describes intended Modify access, not Full Control or an already-granted entitlement.

## Service Desk delegation pilot

Separate disabled administrative identity, disabled in-scope test identity and disabled out-of-scope control identity. These are **three additional** synthetic accounts, not counted among the 24 workforce users. Example design:

| Object | Placement / purpose |
|---|---|
| ADM-SD01 | Administration / Delegated Administrators; dedicated pilot operator |
| LAB-SD-TST01 | Testing and Development / Test Users; sacrificial target |
| LAB-SD-CTRL01 | Accounts / Operations; out-of-scope control |
| GG-ADM-SD-UserOps | Groups / Role-Based Access; one direct member, the dedicated operator |

The pilot role group was verified to have no parent-group memberships; its operator was not added to privileged built-in groups. Added exactly two object-specific allow ACEs to the Test Users OU DACL, inheritable by descendant user objects only:

| Permission | Purpose |
|---|---|
| Reset Password (extended right) | Scoped password reset |
| Read/write lockoutTime attribute | Scoped unlock capability |

The script inspected the target OU, resolved schema rights, confirmed protected OU and expected membership and recorded the before/after DACL privately. It changed the DACL, not owner or SACL. The scope did not include workforce OUs, computer objects, privileged groups, user creation/deletion or generic full control. Two explicit OU ACEs and two matching inherited ACEs on the in-scope test user verified; zero ACEs for this delegation trustee on the control user. No passwords changed or accounts enabled. ACL inspection alone does not establish effective access or absence of other permissions.

## Execution and verification register

| Step | Expected count | Observed | Status |
|---|---:|---|---|
| Workforce creation | 24 | Created 24; skipped 0; all disabled | Pass |
| Security group provisioning | 14 | 10 Global, 4 DomainLocal | Pass (scope counts) |
| Department membership | 24 | Added 24; skipped 0; ten group counts matched | Pass |
| Resource group nesting | 2 | Both direct nesting and recursive three-user membership verified | Pass |
| Delegation pilot | 4 | Three disabled identities and one Global Security group verified | Pass |
| Pilot role membership | 1 | Dedicated operator present | Pass |
| OU ACL delegation | 2 | Added 2; skipped 0; explicit 2, inherited 2, control 0 | Pass (structural) |

Totals for CR-014: 27 synthetic disabled users, 15 custom security groups, 25 direct user-to-group assignments and 2 group-to-group assignments; two delegated ACEs. Default primary-group relationships are excluded from the assignment count. Previews were reviewed before applying; repeat-run acceptance for these scripts is not yet recorded.

## Automation and operational controls

Six locally executed PowerShell scripts are catalogued in the [automation index](../../scripts/README.md). Each defaults to read-only preview, checks the intended local lab, requires explicit Apply/typed confirmation for mutation, verifies expected target state and stops on errors. They are not a transaction or general-purpose drift remediation engine. Script transfers used PowerShell Direct with a temporary VM session. Downloaded unsigned scripts were initially blocked by RemoteSigned; inspection and SHA-256 comparison preceded unblocking each specific trusted file. Machine execution policy remained unchanged; no bypass was used.

The delegation script first failed before its write stage because the ADSI adapter did not expose SecurityMasks directly; corrected the underlying DirectoryEntry access and validated the two-ACE deployment ([INC-007](incidents/ASTRA-INC-007.md)). Raw script hashes, private backup DACL records and live environment-bound source files are retained outside the public repository. The six scripts have not yet been parameterized and reviewed for public reuse.

## Effective-access acceptance gate

Use only disposable pilot identities and a deliberately scoped test session, with a verified backup/recovery path and independent administrative access. Use explicit nonprivileged credentials from an authorized management context; do not grant interactive or RDP logon to the DC for the exercise. Set unique test credentials privately only when needed; disable the accounts again and verify cleanup. Do not enable the full workforce dataset.

| Test | Expected | Observed |
|---|---|---|
| Delegated operator resets in-scope test password | Allowed | Not run |
| Delegated operator unlocks genuinely locked in-scope test user | Allowed | Not run |
| Delegated operator attempts out-of-scope control password reset/unlock | Denied | Not run |
| Delegated operator attempts unauthorized user/group administration within disposable scope | Denied | Not run |
| Ordinary user attempts another user's delegated operations | Denied | Not run |
| Remove pilot membership or narrowly revoke the two delegation ACEs; refresh test security context | Access revoked | Not run |
| Finance/HR read, modify and cross-department denial with test file share | Expected per entitlement; test after file-server provisioning | Not run |

For rollback, remove only change-specific membership links/ACEs after reviewing the current state against the saved private DACL; do not blindly replace an entire ACL or delete a populated OU. Recheck affected inheritance and independent administrative access. Post-change system-state backup completed with errors on 18 December; partial third catalogue version lacks System State. Two earlier versions remain listed. [INC-008](incidents/ASTRA-INC-008.md) remains open: preserve earlier recovery points and resolve the incident before further directory changes. No restore test yet.

Next at the 18 December checkpoint: complete CR-014 effective permissions and revocation testing, then CR-015 staged Group Policy and domain-client acceptance. See the 19 December update below. Resource permissions, service accounts, Intune/Entra synchronization, secondary DC and remote access remain separate gated work.

## 19 December 2026 — Client/policy follow-up

The controlled backup retry succeeded before CR-015, with System State listed in the new catalogue version; a same-host cold export also passed VHDX checks. The backup incident's root cause and restore acceptance remain open. The client and user GPO pilot subsequently passed positive/negative scope tests; LAB-SD-TST01 and LAB-SD-CTRL01 were temporarily enabled for authentication testing and confirmed disabled again. The earlier account counts and memberships are provisioning checkpoint evidence.

**At the 19 December checkpoint, CR-014 effective-access acceptance remained outstanding:** the pilot did not test delegated operator password resets, unlocking, out-of-scope administrative denials or revocation; no resource access was tested. Use the existing test matrix for the next session. Refresh the recovery baseline after CR-015 and before further substantial changes. See [CR-015](gen4-client-policy-implementation.md).

## 20 December 2026 — Defined effective-access acceptance

Operator: lab owner; personal Hyper-V DC and synthetic test identities only. All three identities began disabled. Group membership, intended OU boundaries and credentialed read access were verified. An initial alternate-credential authentication exception was isolated by explicitly targeting the DC and using the domain-qualified test identity; the individual causal factor was not established. Secure prompts were used; no credentials were recorded.

| Test | Expected | Observed |
|---|---|---|
| In-scope password reset as delegated operator | Allowed | Pass; password timestamp changed at 16:34:50; Security Event 4724 Audit Success later verified caller/target |
| Lockout precondition | Genuinely locked | Pass; domain default threshold 0, no fine-grained policy for in-scope user; temporary policy scoped to disposable identities only (threshold 3, 10-minute duration/window), LockedOut True at count 3 |
| In-scope unlock as delegated operator | Allowed | Pass; LockedOut changed to False, bad password count 0 |
| Out-of-scope password reset | Denied | Pass; Access is denied and timestamp unchanged |
| Out-of-scope unlock of locked control identity | Denied | Pass; insufficient access rights (8344), confirmed locked before request; separate post-denial status was not captured |
| Remove operator from delegated role | Membership removed | Pass; Domain Users only in direct membership listing |
| First reset after removal | Denied | **Fail**; timestamp updated at 16:55:36, Event 4724 Audit Success identified the delegated operator |
| Revocation after refreshed authentication | Denied | Pass; credentialed read succeeded, reset returned Access is denied, password timestamp unchanged at 16:55:36 |
| Cleanup | All test identities disabled, temporary policy removed, role empty | Pass; all three disabled and unlocked; policy and role-member queries returned no entries |

The Reset Password and lockout-property ACEs were observed inherited from the scoped role; no direct operator ACE was found in the focused inspection, and current authorisation group enumeration omitted the role. The initial revocation failure was investigated through actual password timestamps and Security Event 4724 rather than assumed to be a command error. After restarting AD Web Services (brief management interruption) and establishing fresh credentials with a reset temporary password, authentication succeeded and the reset was denied. An existing authentication context is plausible; the exact ticket/token/cache mechanism was not established. Immediate revocation of every outstanding session is **not** claimed. Operational lesson: refresh and validate effective access after membership removal, and disable compromised/temporary identities when appropriate.

A local logon-type denial during the lockout exercise did not justify granting new DC logon rights; the controlled authentication attempts were restricted to the two disposable accounts. The default domain password policy was not changed. Default threshold 0 is an outstanding security-policy review item, not an accepted production setting. Temporary policy scope and membership were removed; the two role-based OU ACLs were retained.

**Disposition:** defined password-reset/unlock and refreshed-context revocation pilot accepted. Arbitrary user/group administration, ordinary-user negative tests, finance/HR file permissions, broad security hardening and immediate token invalidation remain untested. See [Phase 1 sign-off](gen4-phase1-signoff.md).
