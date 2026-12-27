# 2026-12-27 — Build and troubleshoot an iSCSI SAN

**Type:** Engineering entry  
**Status:** Validated within a bounded single-client read/write and manual post-shutdown reconnect pilot; independent negative-access and wider resilience testing remain outstanding.  
**Tags:** storage, networking, Linux, Windows, Hyper-V, operations, security

## Problem and decision

SAN administration was a gap in the personal infrastructure development portfolio, compared with existing NAS experience. The aim was to demonstrate network-presented block storage, access control and actual file integrity without a cloud bill or enterprise equipment. Hyper-V's Virtual SAN Manager relates to Fibre Channel hardware and is not itself a software SAN. A Linux LIO iSCSI target on a separate, small local VM offered a controlled, understandable alternative. Experimental VPN development was paused in favour of this work; existing Tailscale connectivity was retained.

## Implementation and troubleshooting

The maintainer built the Ubuntu target and added a separate 10 GiB VHDX, verified it was blank, configured a private storage network, created a stable-identifier backing store, target portal, LUN and explicit Windows initiator ACL. The Windows client retained its domain NIC and acquired a dedicated storage NIC. CHAP authenticated the single initiator.

Three practical difficulties provided useful engineering evidence: insufficient Hyper-V host memory prevented the domain controller starting with its initial RAM setting; the iSCSI portal used a mistyped TCP port although IP reachability succeeded; and incompatible CHAP secret length plus a stale login attempt blocked authentication. The troubleshooting approach was to gather evidence at each layer, correct only the relevant setting, and retest. The SAN configuration also survived an earlier graceful restart. Final Windows disk enumeration, GPT/NTFS provisioning and matching SHA-256 hashes proved the storage path.

## Follow-up: SAN-12 data persistence

After a full orderly lab shutdown and subsequently restarting the three VMs, the Windows initiator reported no active iSCSI session. The private target portal still responded on TCP 3260, and the maintainer manually re-established the existing authorised CHAP connection. The original healthy NTFS LUN returned without formatting and its stored test file produced exactly the original SHA-256 hash. This proved that the selected test data persisted across shutdown/restart and manual reconnection. Automatic reconnect and continuous availability were not demonstrated.

A separate small Ubuntu VM was created to test access using an independent unapproved initiator (SAN-13). Host memory constraints led to shutting down the Windows and directory VMs, and the initial PXE boot was resolved by switching the test guest to the compatible UEFI CA Secure Boot template. The installer reached account setup before the session was paused. No negative-access test result is claimed yet.

Read the [runbook](../../storage/iscsi-san-lab.md) for design and commands and [dated evidence](../../../evidence/2026-12-27-iscsi-san-validation.md) for actual outcomes, timestamps and outstanding tests.

## Reflection and interview discussion prompts

- Explain the difference between block storage and NAS file shares, why the storage network is separated, and how the target, initiator, LUN, ACL and CHAP interact.
- Describe the layered diagnosis: successful ICMP but failed TCP 3260; server-side listener inspection exposed the wrong port; retest from the correct source interface confirmed recovery.
- Describe how disk identity and RAW state were checked before formatting so the operating-system disk was not affected. Compare hashes to demonstrate actual data integrity rather than just a Connected indicator; explain why a second matching hash after restart provides additional evidence and why it is not a backup or failover test.
- Explain the constraints: one virtual host, one initiator, no physical SAN/Fibre Channel, no enterprise production data or Windows clustering. This shows practical lab learning and troubleshooting, not production SAN ownership or a completed resilience programme.
- Next: complete independent negative authorisation check, then plan bounded backup/restore and performance tests; consider clustering only with an appropriate separate design. Career development and AZ-104 remain priorities; the lab can be paused without displacing them.

This entry is a technical reflection, not a pre-written job-application answer. The maintainer should use their own words and honestly distinguish personal lab work from workplace experience.
