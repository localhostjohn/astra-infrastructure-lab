# ASTRA-INF-002 — Generation 4 enterprise directory foundation

**Historical checkpoint:** 2026-12-12 | **Status:** Superseded as active platform on 2026-12-16 | Personal lab only.

Current Gen 4 is a clean Hyper-V build, not a conversion. See [Hyper-V foundation](gen4-hyperv-architecture.md), [patching](gen4-patch-management.md) and [recovery baseline](gen4-recovery-baseline.md). The record below is preserved as the historical VirtualBox checkpoint; its incomplete patching gate is not the current Hyper-V status.

This clean build recreates the earlier departmental directory design after loss of administrative credentials. It does not restore the previous forest or its security identifiers. The earlier Azure environment is separate; no hybrid sync or replication is claimed.

## Asset and capacity assessment

Host: 8 physical cores / 16 logical processors, approximately 16 GiB RAM. Dedicated SSD: approximately 224 GiB usable, 213 GiB free at initial assessment. VirtualBox 7.2.4. New VM configured and Windows Server 2022 Standard Evaluation Desktop Experience installed; planned allocation 2 vCPU, 4 GiB RAM and 64 GiB dynamically allocated VDI (allocation to be independently verified). Guest Additions installed. Evaluation expires 10 June 2027. Monitor actual disk consumption and host memory; backups must be on separate storage.

## Network design (sanitised reference)

All names and addresses below are illustrative, not live inventory.

| Component | Reference |
|---|---|
| Shared NAT network | LAB-GEN4-NET |
| Subnet | 192.0.2.0/24 |
| Gateway | 192.0.2.1 |
| Primary DC | LAB-DC01 / 192.0.2.10 |
| Future secondary DC | 192.0.2.11 |
| Member file server | 192.0.2.20 |
| Future sync server | 192.0.2.30 |
| Windows client | 192.0.2.100 |

Host route review found no overlap with the selected live lab subnet. NAT network created with DHCP and NAT IPv6 disabled, no port forwarding configured in the recorded steps. Windows IPv6 is not deliberately disabled. NAT is not a complete outbound security boundary. Static guest addressing avoids dependency on DHCP; temporary external DNS used before local DNS deployment.

## Verified implementation log

- Created separate Generation 4 storage directory; prior VM folders left untouched.
- Created and inspected NAT network; attached new VM and installed Windows.
- Initial guest assessment: standalone workgroup server, adapter up, APIPA address due to absent DHCP.
- Set hostname, static address, default gateway and temporary DNS. Gateway ICMP, external DNS and TCP 443 tests passed.
- UK time zone and external NTP synchronisation confirmed. Evaluation expiry recorded.
- Initial patching encountered prolonged shutdown; recovered via hard reset and passed DISM ScanHealth and SFC checks. See [incident record](incidents/ASTRA-INC-001.md).
- Defender platform update KB4052623 downloaded and installed with result 2, HRESULT 0, no reboot required.
- December cumulative update KB5143584 reported outstanding by local WUA; CBS logs show cabinet extraction and applicability evaluation. Final result not yet known. KB references are recorded from guest output, not independently verified against the update catalog.

## Change register

| Ref | Scope | State |
|---|---|---|
| ASTRA-CR-001 | NAT network | Configuration and guest connectivity validated |
| ASTRA-CR-002 | Windows installation | Desktop and administrative access observed |
| ASTRA-CR-003 | Hostname, network and time | Validated before patching |
| ASTRA-CR-004 | OS patching | In progress; final restart and validation pending |
| ASTRA-CR-005 | AD DS and DNS roles | Planned |
| ASTRA-CR-006 | New forest promotion | Planned |

## Acceptance gates

- [ ] Cumulative update result, clean restart and fresh update search.
- [ ] Revalidate static networking, DNS, time and OS health.
- [ ] Confirm administrator vault and recoverability; store unique DSRM secret separately.
- [ ] Install AD DS/DNS and confirm role installation.
- [ ] Promote new forest, validate DNS SRV, SYSVOL/NETLOGON, dcdiag and FSMO roles.
- [ ] Complete directory design, client join, member file server, positive/negative permissions tests.
- [ ] Test supported AD system-state backup and recovery; snapshots are not a substitute.
- [ ] Publish sanitised evidence and close changes.

Do not install roles or restart while active servicing is in progress. No Generation 4 AD DS deployment, OU creation or hybrid sync is claimed at this checkpoint.

See [directory design](gen4-directory-design.md) and [historical recovery assessment](gen4-recovery-assessment.md).
