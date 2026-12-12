# ASTRA-INC-001 — Prolonged Windows Update shutdown

**Date:** 2026-12-12 | **Related change:** ASTRA-CR-004 | **State:** Service restored; patch validation pending.

## Timeline (UK local time)

| Time | Observation |
|---|---|
| 18:17 | First recorded screen: Shutting down service: Update Orchestrator Service |
| 18:19 onward | Only target VM running; process diagnostics collected |
| 18:58 | Same shutdown screen |
| 18:59 | Repeated samples showed CPU activity with intermittent zero I/O |
| After 19:00 | ACPI shutdown requested as recovery approach; initial command failed due to undefined PowerShell variable. Successful delivery of retry not explicitly evidenced. Hard reset command issued. |
| 19:10:50 | Windows Update event 31, KB5122882, HRESULT 0xC1900401 |
| 19:11 | Desktop restored; learner reported update cleanup |
| Later | DISM ScanHealth and SFC passed; WUA search succeeded; Defender update installed; cumulative update processing observed |

Observed service disruption approximately 54 minutes from first screenshot to restored desktop.

## Diagnostics and risk decision

VirtualBox running VM list confirmed a single running guest. Likely guest process used approximately 4 GiB memory; CPU increased 37.28 seconds over 30 seconds (7.77% of 16 logical processors). Later process CPU counter 168%, reads 0.98 MiB/s and writes 15.73 MiB/s; subsequent readings 134% with no writes, then 116% and 104% with zero read/write activity. Process I/O is not equivalent to physical disk activity and CPU consumption does not prove servicing progress.

Initially avoided interruption. Prolonged unchanged screen and later lack of I/O supported escalation. Hard reset is disruptive and can corrupt servicing; it was used before AD DS deployment. No directory database was at risk in this standalone build. Root cause remains unknown.

## Recovery validation

- Hostname and admin desktop access restored.
- DISM /Online /Cleanup-Image /ScanHealth: no component store corruption detected.
- sfc /scannow: no integrity violations.
- Local hotfix list included KB5122881, KB5122882 and KB5137287.
- WindowsUpdateClient event 31 for KB5122882 with 0xC1900401; update also appeared installed and was not in subsequent outstanding list. Relationship to shutdown unconfirmed.
- Both CBS and Windows Update pending-restart registry checks returned false before sequential patching.
- KB4052623 download and installation both result 2, HRESULT 0; installation required no restart.
- KB5143584 still processing at checkpoint. CBS log showed successful DPX resume, cabinet extraction and subsequent applicability checks. QuickEdit selection mode was observed in the log-monitor console; exiting it revealed further log output. This is not evidence of a second servicing hang.

## Closure criteria

Confirm final cumulative update result, successful controlled restart, fresh update search, network and time validation; review residual errors and record root cause as unknown unless evidence establishes it. Retain raw logs privately. No forced reset should be performed during active servicing solely because a console appears static.

## Learning

Distinguish host process counters from guest servicing evidence; use CBS logs when guest access is available. Separate patching from role deployment, verify health after recovery, record limitations and avoid unnecessary rebuilds. This is lab troubleshooting evidence, not production incident ownership.
