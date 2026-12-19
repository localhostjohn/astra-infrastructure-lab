# ASTRA-INC-007 — PowerShell ADSI delegation adapter failure

**18 December 2026 | Recovered; structural validation passed.**

During ASTRA-CR-014's default read-only delegation preview on Windows PowerShell 5.1, the script stopped with a PropertyAssignmentException: SecurityMasks could not be found on the object. No ACL mutation had yet been requested or observed.

## Diagnosis and correction

The script accessed an ADSI adapter member as though it were directly exposed on the underlying .NET DirectoryEntry. Changed the access to the underlying object via PSBase: Options.SecurityMasks (DACL only), ObjectSecurity, CommitChanges and Dispose. Retained guest/domain/target preconditions, the explicit apply gate and object-specific scoping; did not relax the execution policy or grant additional rights.

The corrected script preview returned two planned ACEs and zero existing. Apply returned added 2, skipped 0; two explicit OU ACEs and two inherited target-user ACEs verified, and no matching control-user ACEs. No account enabled or password changed.

**Lesson:** exercise preview against the actual PowerShell/ADSI runtime before state-changing automation; resolve adapter differences rather than overriding permissions. Verify the precise DACL scope after a write, retain before/after evidence privately and test real allowed/denied access separately. This does not prove effective access, rollback or portability to another runtime.

See [CR-014 acceptance](../gen4-rbac-implementation.md).
