# ASTRA-INC-005 — Post-promotion directory health warnings

**17 December 2026 | Service recovery verified; root cause not conclusively established.**

Initial dcdiag /v failed DFSREvent despite passing connectivity, advertising, SYSVOL and Netlogon. DFSR events 1202 and 6016 reported error 1355 (domain unavailable); LDAP SRV lookup timed out during startup. Directory Service events 643, 614 and 1463 indicated outdated sorting/index metadata and indices selected for rebuilding.

| Time (local lab clock) | Event | Observation |
|---|---|---|
| 19:26:52 | DFSR 1202 | Could not contact directory |
| 19:32:56 | NTDS 643 / 614 / 1463 | Index warnings |
| 19:32:57 | NTDS 2014 | Six indices rebuilt |
| 19:34:14 | DFSR 1206 | DC contacted |
| 19:34:15 | DFSR 6016 | Directory configuration update failed |
| 19:34:17 | DFSR 4602 | SYSVOL initialized as primary member |
| 19:38:34 | NTDS 2014 | Three indices rebuilt |
| 19:39:15 | DFSR 6018 | Configuration updated successfully |

## Investigation and outcome

Reviewed chronology instead of restarting services, editing registry, forcing DFSR recovery or repairing NTDS. DfsrReplicatedFolderInfo showed Domain System Volume / SYSVOL Share state 4 (Normal). Both shares available, LDAP SRV and basic DNS checks passed, DC locator succeeded. Subsequent NTDS events explicitly confirmed index rebuilding. No manual repair required on observed evidence.

Likely transient promotion/startup dependencies; not a proven causal mechanism. DFSREvent examines recent historical events and can continue reporting failure after recovery. Keep logs; recheck after 24-hour window and investigate recurrence. Single DC cannot demonstrate partner replication. Index rebuild evidence is not a comprehensive database integrity test.

Review LDAP signing/channel binding and attribute/owner authorization, virtual disk write-cache, VBS/Credential Guard, startup WinRM SPN and DCOM warnings separately. Do not blanket-dismiss or change permissions merely to eliminate warning messages. Time startup incident tracked in [INC-006](ASTRA-INC-006.md).
