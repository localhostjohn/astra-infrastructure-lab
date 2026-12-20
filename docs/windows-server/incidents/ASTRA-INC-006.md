# ASTRA-INC-006 — External time source unavailable after restart

**17 December 2026 | Recovered by rediscovery; startup recovery not yet proven.**

The root PDC was configured with a single external NTP peer in client mode (0x8), manual synchronization and reliable time advertising. Peer became active, but Hyper-V time provider remained selected. After graceful shutdown and disabling only Hyper-V Time synchronization integration, the guest started using Local CMOS Clock; NTP peer pending.

| Time | Evidence |
|---|---|
| 20:03–20:04 | Event 37: valid external time data received; Hyper-V still selected |
| 20:06:42 and 20:06:44 | Event 134: manual peer DNS resolution failed, 0x80072AF9 |
| 20:08:24 | DNS lookup succeeded; guarded w32tm /resync /rediscover successful |
| 20:09:28 | External source selected, stratum 5, leap 0, last sync error 0 |

Final DC locator returned TIMESERV and GTIMESERV; reliable time service reported. No firewall changes or further reboot required. Immediate failure was DNS resolution; likely startup dependency timing, underlying cause not conclusively isolated. Earlier stripchart samples proved reachability but use different source-port behavior from Windows Time; actual external synchronization subsequently confirmed. Do not hard-code a resolved public IP.

Follow-up: verify automatic synchronization after planned restart, monitor offset and time events, configure multiple suitable peers for resilience, verify domain member synchronization when clients exist. AnnounceFlags 5 observed; review reliable advertising behavior during upstream loss. No claim of redundant or production-ready time infrastructure.

## Recurrence — 18 December 2026

At startup (19:15), Event 134 recurred with the same name-resolution failure; peer Pending, Local CMOS Clock and last sync error 1. External name resolution succeeded when checked later. Guarded manual rediscovery at 19:20:57 recovered the external source, active client-mode peer, stratum 5 and last sync error 0. A subsequent source query also confirmed the external peer.

Repeated startup recovery failure is now observed rather than a one-off. DNS readiness is a plausible contributor; root cause is not conclusively established. Automatic recovery after cold start, redundant suitable peers and reliable-time advertising during upstream loss remain open. Do not mark this incident permanently resolved on the basis of manual resynchronization alone.

## Recurrence — 19 December 2026

Following the offline DC export and restart, core service and targeted DCDiag checks passed but the time source was again Local CMOS Clock. The external peer resolved successfully during the later check; guarded manual rediscovery succeeded. At 19:31:15 the external peer was selected, stratum 5, leap indicator 0, last sync error 0, phase offset approximately 1.59 seconds. This is a point-in-time measurement, not a controlled accuracy benchmark. No new Event 134 output was supplied for this recurrence.

Automatic recovery remains unproven. Review startup DNS readiness, appropriate redundant time peers and reliable-source advertising during upstream loss; verify member time synchronization separately. The incident remains open for durable remediation.

## 20 December 2026 — Final Phase 1 point-in-time check

All six checked core services (including W32Time) were running, and basic DNS and DC SRV discovery succeeded. Windows Time reported an externally synchronised secondary source (stratum 5), leap indicator 0, poll interval 256 seconds and last successful sync at 17:05:08. No cold-start recovery test or controlled upstream-loss test was performed today; this healthy checkpoint does not close the recurring-startup incident. Durable automatic recovery, peer resilience and member time checks remain scoped follow-up. See [Phase 1 sign-off](../gen4-phase1-signoff.md).
