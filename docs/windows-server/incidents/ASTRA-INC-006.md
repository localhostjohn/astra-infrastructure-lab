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
