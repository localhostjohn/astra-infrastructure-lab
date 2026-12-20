# ASTRA Generation 4 — Phase 1 sign-off

**20 December 2026 | Accepted within defined personal lab scope; not production-ready.**

## Scope and evidence

Hyper-V Windows Server 2022 domain controller (AD DS/DNS), a Windows 11 Enterprise evaluation member client, enterprise OU and role model, scoped Service Desk delegation, pilot user Group Policy and local recovery baseline. The separate historical VirtualBox and personal Azure IaaS exercises are not assumed integrated. No employer infrastructure is involved. The lab owner performed the tests; public evidence is sanitised.

| Acceptance gate | Evidence | Disposition |
|---|---|---|
| Directory and OU baseline (CR-005/006/013) | Prior forest, DNS, FSMO, OU and accidental-deletion checks; 44 custom OUs plus default Domain Controllers | Accepted at prior checkpoints |
| Client and pilot policy (CR-015) | Join, secure channel, standard-user authentication, positive/negative policy scope and cleanup | Accepted for defined pilot, 19 Dec |
| Administrative delegation (CR-014) | Permitted in-scope reset and true lockout/unlock; control reset and unlock denied | Pass, 20 Dec |
| Permission revocation (CR-014) | Initial unexpected success after membership removal, audited at 16:55:36; after ADWS restart and credential refresh, credentialed read allowed and reset denied with unchanged timestamp | Pass on retest; exact cache mechanism unconfirmed |
| Test cleanup | Three synthetic identities disabled/unlocked; temporary policy absent; delegation group empty; scoped OU ACEs retained | Pass |
| DC, DNS and time | Six services running; quiet DCDiag no failures reported; DNS basic and LDAP SRV passed; external time sync at 17:05:08 | Pass at checkpoint |
| Post-join recovery baseline | CLI System State success at 17:40; catalogue version 12/20/2026-17:16 lists System State; E: healthy, 31.95 GiB free | Pass for backup creation and catalogue, not restore |

See [CR-014 detailed tests](gen4-rbac-implementation.md), [CR-015](gen4-client-policy-implementation.md), [validation register](validation-and-recovery.md), [backup record](gen4-system-state-backup.md) and [recovery assets](gen4-recovery-baseline.md).

## Operational lessons and limitations

- Verify effective authorisation rather than treating ACLs or group removal as proof. Distinguish authentication exceptions from access denial; record actual state changes and event evidence. The revocation retest passed following service and credential refresh, not a proven immediate invalidation of pre-existing tokens.
- Default domain lockout threshold was 0. A temporary fine-grained policy applied to only two disposable test identities allowed a controlled lockout; it was removed. Review a suitable permanent policy separately. No domain-wide change or extra DC logon rights granted.
- Keep default domain Users/Builtin containers and predefined accounts/groups separate from purpose-built Accounts, Administration, Groups and Devices OUs; manage custom objects intentionally.
- Time currently synchronised, but [INC-006](incidents/ASTRA-INC-006.md) automatic startup recovery and redundancy remain unresolved.
- The latest backup succeeded, but two older System State-capable versions no longer appear in the catalogue. Two valid System State versions and one historical partial version remain. Retention mechanism and [INC-008](incidents/ASTRA-INC-008.md) original failure cause are unconfirmed.
- Existing cold export is pre-join, same-host and VHDX-validated only. Independent offline copies, scheduled retention/capacity management, final backup/storage-event review, DSRM credential confirmation and an isolated restore remain outstanding. Do not run destructive recovery on the live DC or start a duplicate DC on its live network.
- Broader delegated administration, ordinary-user denial tests, file service permissions, SMB, wider machine/user policy, member time sync and hybrid identity are not accepted by these tests.

## Handover and next priority

Pause major ASTRA expansion and prioritise AZ-104 study. Keep current VM and backup assets protected; plan independent copies and safe isolated recovery before expansion. File services, DHCP, second DC, clustering, Entra/Intune, remote access expansion and wider GPO/automation are later, separately scoped work. No new VMs or services were introduced for this sign-off.

**Conclusion:** defined Phase 1 sign-off checklist closes as a point-in-time learning milestone, with explicitly recorded resilience and security follow-ups. No full-server restore, multi-DC replication, enterprise production readiness or broader permission testing claimed.
