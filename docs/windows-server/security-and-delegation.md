# Windows Server Security, Delegation and Service Accounts

**Status:** Historical lab exercises recorded; defined Gen 4 scoped password-reset/unlock, control denials and refreshed-context revocation validated on 20 December. Broader privilege, service-account and resource-access acceptance remain separate.

## Principles

- Use standard user identities for routine work and separate privileged identities for administration.
- Delegate the minimum scope needed to a role group; avoid Domain Admins for normal OU operations.
- Prefer role groups to direct user ACLs; record ownership and review memberships.
- Protect service-account credentials, avoid interactive logon where not needed and document credential rotation.
- Do not publish passwords, tokens, private IPs, actual directory DNs, ACL dumps or real accounts.

## Previously recorded activity

The [existing AD documentation](../active-directory.md) records dedicated privileged accounts, role-based security groups, OU delegation, and a service-account exercise with batch-logon rights and a validated scheduled task. This is **historical evidence**; present deployment state and effective access need to be checked again.

## Delegation test matrix

| Persona | Action | Expected | Observed |
| --- | --- | --- | --- |
| Standard lab user | Modify protected OU | Denied | Not captured |
| Delegated test admin | Modify intended test OU object | Allowed | Not captured |
| Delegated test admin | Modify out-of-scope OU | Denied | Not captured |
| Separate privileged admin | Approved elevated task | Allowed under controlled context | Not captured |

Record identity type, lab OU scope, group membership, command or GUI action, timestamp and result. Perform only in an authorised disposable lab.

## Service-account exercise

1. Describe the exact scheduled workload and required local/resource permissions.
2. Use an identity dedicated to that workload.
3. Grant only the required `Log on as a batch job` right and file/network access.
4. Prevent unnecessary privileged group membership and interactive access.
5. Confirm scheduled-task execution **under the intended identity**, not merely that a task exists.
6. Record failure behaviour, credential expiry/rotation and removal procedure.

## Read-only checks

```powershell
Import-Module ActiveDirectory
Get-ADGroupMember -Identity "<LAB_ROLE_GROUP>" |
  Select-Object Name, ObjectClass
Get-ADUser -Identity "<LAB_SERVICE_ACCOUNT>" -Properties Enabled, PasswordLastSet |
  Select-Object Name, Enabled, PasswordLastSet
Get-ScheduledTask | Select-Object TaskName, TaskPath, State
```

These commands require suitable privileges and tools. Avoid collecting or publishing sensitive details. Membership and task listings are **inputs to** a security review, not proof of least privilege.

## Evidence outstanding

- [ ] Approved role and permission matrix.
- [ ] One successful permitted delegation test.
- [ ] One unsuccessful out-of-scope test.
- [ ] Scheduled-task identity and success/failure observations.
- [ ] Recovery/revocation test and dated result.

## Generation 4 pilot — 18 December 2026

[ASTRA-CR-014](gen4-rbac-implementation.md) records the new Hyper-V directory's 24 disabled workforce identities and 3 separate disabled pilot identities, 15 custom security groups, AGDLP nesting and two scoped domain delegation ACEs. Group memberships and DACL inheritance were verified; no effective password reset/unlock, out-of-scope denial, resource access or revocation was tested. Use the specific CR-014 test matrix before accepting effective delegation. Historical service-account evidence above is unchanged.

## 19 December 2026 — Pilot boundary

[CR-015](gen4-client-policy-implementation.md) verified standard-user workstation authentication, scoped GPO application, out-of-scope GPO exclusion and cleanup of the two test identities. Enhanced-session remote sign-in was denied for the in-scope test user; basic console sign-in worked without new remote-login privileges. These observations are not proof of effective AD delegation. CR-014 permitted reset/unlock, denied out-of-scope administrative operations, unauthorized privilege tests and revocation remain outstanding. No new privileges are inferred from the policy test.

## 20 December 2026 — Effective delegation boundary accepted

[CR-014](gen4-rbac-implementation.md) records the positive password reset (timestamp and audit event), genuine account lockout and unlock, denied out-of-scope reset/unlock, initially unexpected successful reset after role removal, then denied reset after management service and credential refresh with unchanged timestamp. All three synthetic accounts were disabled and unlocked afterwards, the temporary fine-grained password policy removed and the role group emptied. Default domain lockout threshold 0 remains a review item; the global policy was not changed. The predefined domain accounts and groups in the default Users/Builtin containers were left in place; custom workforce identities, administrators and role groups remain in purpose-built OUs. Immediate token invalidation, broader OU changes and group administration, ordinary-user negative tests, SMB/AGDLP resource access and wider security hardening remain untested.
