# Generation 4 — Hyper-V foundation
**Checkpoint:** 16 December 2026. Personal lab; identifiers and addresses below are fictional reference values, not live inventory.

## Decision and implementation
The earlier VirtualBox build experienced prolonged Windows servicing and shutdowns. Host hypervisor and virtualisation-based security were active; VirtualBox used a compatibility execution path. This is a plausible contributing factor, not an established root cause. Retain the earlier VM in saved state (resume untested); build a fresh Hyper-V guest rather than convert its disk. Preserve VBS, WSL and Docker compatibility.

| Change | Implementation and acceptance |
|---|---|
| ASTRA-CR-007 | Hyper-V enabled on Windows 11 Pro; host restarted; management tools available; VBS remained enabled. |
| ASTRA-CR-008 | Dedicated SSD folders for VM configuration, VHDX, checkpoints, ISO and exports; host defaults verified. |
| ASTRA-CR-009 | Internal virtual switch, static host gateway and WinNAT; separate subnet from historical VirtualBox network; NAT persisted after host restart. |
| ASTRA-CR-010 | Generation 2 VM, Secure Boot, 2 vCPU, 4 GiB static RAM, 64 GiB dynamic VHDX; Windows Server 2022 Standard Evaluation Desktop Experience installed. Automatic checkpoints disabled; production-only policy. |

Docker container outbound ICMP and DNS were validated during coexistence testing; repeat after later host restart remains outstanding. No controlled hypervisor benchmark was performed.

## Illustrative network
```mermaid
flowchart TD
 H[Lab host / WinNAT] --> S[Internal Hyper-V switch]
 S --> D[LAB-DC01 / 192.0.2.10]
 S -. planned .-> C[LAB-PC01 / 192.0.2.100]
 H --> I[External network]
```
Example subnet 192.0.2.0/24; gateway 192.0.2.1. No DHCP on this lab switch; static guest addressing. These documentation-only addresses must not be copied into a live deployment. Temporary external DNS was used before AD deployment. Gateway ICMP, external ICMP, DNS and HTTPS TCP 443 passed. NAT does not constitute a complete security boundary; no inbound publication is required.

## Acceptance
Hostname, static networking and UK time zone verified. Windows servicing and integrity results are recorded in [patch management](gen4-patch-management.md). AD DS/DNS not installed. Before promotion recheck guest identity, networking, time, administrator credential recovery and backup. See [directory design](gen4-directory-design.md).

## Implementation follow-up — 17 December 2026

The acceptance section above describes the 16 December checkpoint. AD DS and DNS have since been deployed; see [directory implementation](gen4-directory-implementation.md). Host storage mapping established that the live VHDX resides on USB-attached storage, with a second 64 GiB dynamic backup VHDX on the internal NVMe device, attached at SCSI location 2. Hyper-V time synchronization was disabled for the DC after configuring external NTP. See [system-state backup](gen4-system-state-backup.md) and [time incident](incidents/ASTRA-INC-006.md). Both disks share the same host failure domain; independent offline protection and restoration testing remain outstanding.

## Host administration checkpoint — 30 December 2026

The v1.2 [PowerShell infrastructure console](../engineering-journal/entries/2026-12-30-powershell-infrastructure-console.md) adds a read-only `Get-VM` inventory command. The first normal-session attempt failed due to authorisation. The intended lab account was added to the local Hyper-V Administrators group and membership was confirmed. This is a host virtualisation management role with significant privileges, not a read-only role or AD DS delegation. The user must refresh their Windows security token and retest effective access; neither successful inventory nor revocation has yet been demonstrated.
