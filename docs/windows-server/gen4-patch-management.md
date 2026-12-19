# ASTRA-CR-011 — Windows Server patching and integrity
**Date:** 16 December 2026. **Status:** Complete for the recorded software scan and integrity checks. KB identifiers and versions are from local guest evidence, not independent catalog verification.

| Update | Observed outcome |
|---|---|
| KB5122882 September cumulative update | Installed; controlled reboot; build 20348.5622 verified. Original synchronous installer output not captured; exact duration uncertain. |
| KB4052623 Defender platform | Version 4.18.26110.10 verified; AV and real-time protection enabled. |
| KB2267602 Defender intelligence | Version 1.467.31.0 verified after signature refresh. |
| KB5139776 .NET | Download 6.86 s; install 33.00 s; result 2 / HRESULT 0; reboot performed; no longer offered. |
| KB890830 MSRT | Download 8.54 s; install 55.88 s; result 2 / HRESULT 0; no reboot. |
| KB5143584 December cumulative update | Download 56.73 s; install 17m 38.71s; result 2 / HRESULT 0; reboot required. |

## December CU timeline (GMT)
21:30:12 installation started; 21:31:39 component maintenance completed S_OK; 21:31:40 delta processing; 21:37:12 applicability planning; 21:40:46 package state persistence; 21:44:55 successful playback delta generation; 21:47:51 installer returned success. Guest last boot 21:51:29.

Intermediate informational HRESULTs did not establish overall failure; servicing continued. WUA reported idle/no reboot at an intermediate point despite ongoing CBS activity; cause unknown. TiWorker CPU time increased from 208.44 to 489.34 seconds on the same PID. CPU time is cumulative, not percentage completion. Avoid forced reset, concurrent repair or service termination while servicing is active. A previous script depended on missing session variables; reinitialising WUA and using a self-contained script resolved that invocation error.

## Final acceptance
- Build 20348.6019 and KB5143584 registered.
- WUA reboot required: False.
- WUA scan for uninstalled, non-hidden software updates: 0 (not a claim of all possible firmware/driver/security coverage).
- DISM ScanHealth: no component store corruption detected.
- SFC /scannow: no integrity violations.
- No forced Hyper-V VM resets during patching; transient console/heartbeat interruptions documented separately.

Read-only diagnostic examples (run only on the authorised guest):
```powershell
Get-Content C:\Windows\Logs\CBS\CBS.log -Tail 15
Get-Process TiWorker,TrustedInstaller -ErrorAction SilentlyContinue
Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' | Select-Object CurrentBuild,UBR
```
State-changing scripts require positive guest identity checks (hostname, OS product type/build and virtual machine manufacturer/model), stop-on-error, busy/reboot checks as appropriate and independent verification. Do not copy live identifiers into public scripts. Observed results are not a controlled VirtualBox/Hyper-V speed comparison.
