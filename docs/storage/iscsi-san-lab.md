# Hyper-V iSCSI SAN lab — build and operating runbook

**Date:** 27 December 2026  
**Scope:** Personal ASTRA Generation 4 Hyper-V lab, isolated disposable storage only.  
**Status:** Implemented and validated for a single authenticated Windows initiator, read/write integrity and manual reconnect with retained data after shutdown/reboot (SAN-12). Independent negative-access, backup/restore, performance and failover tests remain outstanding. See [dated evidence](../../evidence/2026-12-27-iscsi-san-validation.md).

## Purpose and architecture

Build an IP storage-area network (SAN) to develop practical block-storage administration skills. An iSCSI initiator sends SCSI commands over TCP/IP, so a presented LUN appears in Windows as a disk rather than as an SMB file share. NAS presents files at the network service boundary; a SAN presents blocks and leaves the client to manage the filesystem. This is a software iSCSI implementation, not a physical Fibre Channel fabric. Hyper-V Virtual SAN Manager is intended for virtual Fibre Channel and physical HBA connectivity; a menu entry alone does not provide a SAN.

The existing Windows directory/client environment stays separate. Add a single dedicated private virtual switch for storage. The Windows test client retains its original AD/DNS network adapter and gains a second storage adapter; the Linux storage server has a dedicated adapter on the private switch. Neither storage adapter needs a default gateway or DNS. Do not bridge, route, NAT or publish the storage network.

~~~mermaid
flowchart LR
  D["Existing lab AD/DNS"] --- G["Existing domain virtual switch"]
  G --- C["Windows 11 lab client"]
  C --- N["Dedicated storage NIC (example client IP)"]
  N --- S["Hyper-V private storage switch"]
  S --- L["Ubuntu 24.04 LTS / LIO iSCSI target"]
  L --- B["Separate 10 GiB virtual disk"]
  B --- U["Block backstore lun01 / LUN 0"]
  C -. "TCP 3260, explicit IQN + CHAP" .-> L
~~~

**Public-safe examples:** The following hostnames, IQNs, subnet and paths are illustrative substitutions, not the maintainer's live identifiers. Replace them only with confirmed values from your own isolated lab. Example addresses use RFC 5737 documentation space. Do not use these as routed production endpoints.

| Component | Design / example |
| --- | --- |
| Virtualisation | Hyper-V Generation 2, Ubuntu Server 24.04 LTS (24.04.5 observed) |
| Storage server | Two vCPUs, 2 GiB RAM, approximately 25 GiB dynamic OS VHDX |
| LUN capacity | Separate 10 GiB dynamic VHDX; no Linux filesystem |
| Storage server address | 192.0.2.10/24 (illustrative) |
| Windows storage NIC | 192.0.2.20/24 (illustrative), no gateway/DNS registration |
| Portal | Explicit storage IP, TCP 3260 |
| Target | iqn.2026-12.com.example:lab-san01 (illustrative) |
| Authorisation | One explicit Windows initiator IQN ACL, LUN 0 mapping, one-way CHAP |
| Filesystem | Windows GPT + NTFS on the presented LUN |

## 1. Deploy and isolate the storage server

1. Create the Generation 2 Ubuntu Server VM, use a compatible Microsoft UEFI CA Secure Boot configuration, and install the server edition. During package installation only, the VM can temporarily use an authorised Internet-connected lab network. Install the initial iSCSI tooling:
   
   ~~~bash
   sudo apt update
   sudo apt install targetcli-fb
   sudo targetcli ls
   ~~~

2. Cleanly shut down the VM. Add a new **separate** 10 GiB dynamic VHDX as another SCSI disk; do not replace the OS disk or checkpoint/differencing chain. Create a **Private** virtual switch and attach the storage adapter. Do not attach the SAN to the existing domain or external switch.
3. Start the guest and verify that the OS disk, separate new disk and network adapter are present:

   ~~~bash
   lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
   ip -br addr
   sudo netplan get
   ~~~

4. Identify the new unformatted 10 GiB disk by size, absence of mount points and stable identifier. The observed lab had the 25 GiB partitioned OS disk separate from the new 10 GiB disk. Run the following only after independently verifying the actual new device:

   ~~~bash
   ls -l /dev/disk/by-id/
   # Example only: substitute the verified new disk path.
   sudo wipefs -n /dev/disk/by-id/<verified-new-disk-wwn>
   ~~~

   No signatures should be listed. Never run wipefs without the no-action flag in this check. Do not format the Linux backing device; Windows will own the LUN filesystem. Keep the stable identifier private and verify that it resolves to the intended disk after reboot.

## 2. Configure static storage networking

The new private switch has no DHCP service. Check the target interface name and inspect the existing Netplan configuration. Example commands (substitute the confirmed actual interface and storage address):

~~~bash
sudo netplan set ethernets.eth0.dhcp4=false
sudo netplan set 'ethernets.eth0.addresses=[192.0.2.10/24]'
sudo netplan get
sudo netplan apply
ip -br addr
ip route
~~~

Do not add a gateway or name servers on this storage-only interface. Verify that the correct interface has the intended address. A misspelled interface name can create a separate Netplan stanza: inspect and remove only that mistaken stanza (using netplan set with its verified key set to null), then recheck before applying.

## 3. Build the iSCSI target

Use the verified stable backing-device path, not an unverified device letter or wildcard. The following are examples; variable placeholders must be replaced with the actual private inventory values.

~~~bash
sudo targetcli /backstores/block create lun01 /dev/disk/by-id/<verified-new-disk-wwn>
sudo targetcli set global auto_add_default_portal=false
sudo targetcli /iscsi create iqn.2026-12.com.example:lab-san01
sudo targetcli
~~~

Within the interactive targetcli shell, navigate to the actual target's TPG 1. Tab completion helps avoid errors in long IQNs.

~~~text
cd /iscsi/iqn.2026-12.com.example:lab-san01/tpg1
set attribute generate_node_acls=0 authentication=1
cd luns
create /backstores/block/lun01
cd ../portals
create 192.0.2.10 3260
ls
~~~

The portal should be on the dedicated example storage address only, with no wildcard listener. Verify it from the Linux shell with `sudo ss -lnt`. If a portal was created with the wrong port, verify the exact entry and that no client is using it, then remove only that portal and create the correct one; do not delete the LUN/backstore.

Obtain the Windows initiator **actual IQN** from iSCSI Initiator → Configuration. At the targetcli TPG:

~~~text
cd acls
create <actual-authorised-initiator-iqn>
cd <actual-authorised-initiator-iqn>
set auth userid=lab-client01
set auth password=<unique-lab-secret>
cd /
saveconfig
exit
~~~

The ACL should map LUN 0 to the approved initiator. The CHAP secret must be a unique lab-only 12–16 byte value compatible with Windows; in this test a short alphanumeric secret in that range was used. Choose and retain it privately; never use the placeholder literally, never publish credentials or raw target configuration, and never capture screenshots containing the secret. CHAP authenticates the initiator but does **not** encrypt iSCSI data. Discovery, per-ACL authentication, network isolation, encryption and multi-host access are separate controls. The isolated, single-client model is deliberate.

`saveconfig` writes persistent LIO configuration (which may include secrets). Protect that file; do not copy it into this repository. The pre-client configuration survived a controlled reboot; the later SAN-12 test also confirmed the corrected portal and original file survived a full lab shutdown and restart.

## 4. Attach the Windows initiator

1. Confirm the Windows client's original routing table with `route print -4`. Verify the proposed dedicated storage subnet does not overlap any existing route. Keep the domain adapter and domain DNS/default gateway unchanged.
2. Add a second Hyper-V network adapter to the private storage switch. Identify it by matching current adapter descriptions and MACs privately using `Get-NetAdapter`. Rename **only the newly identified storage NIC**. Example:

   ~~~powershell
   Rename-NetAdapter -Name '<verified-new-adapter>' -NewName 'LAB-SAN'
   Set-DnsClient -InterfaceAlias 'LAB-SAN' -RegisterThisConnectionsAddress $false
   New-NetIPAddress -InterfaceAlias 'LAB-SAN' -IPAddress 192.0.2.20 -PrefixLength 24
   Test-NetConnection 192.0.2.10 -Port 3260
   ~~~

3. Confirm TCP success from the storage interface/address. A successful ping alone is not proof that the storage service is listening.
4. Launch `iscsicpl`; start the Microsoft iSCSI service if prompted. Discover the target at the private portal IP and port 3260.
5. In Targets → Connect → Advanced, select the Microsoft iSCSI Initiator, correct source storage IP and target portal; enable CHAP and enter the exact authorised username and secret. Leave mutual CHAP and multipath disabled for this test. Do not add a persistent/favourite target until login and recovery have been validated. Confirm the target is Connected. The initial successful session was made without relying on a stale reconnect.

## 5. Initialise and test the presented disk

Use read-only enumeration first. The system disk and the new iSCSI LUN must be independently distinguishable. In the observed exercise, Windows presented a separate 10 GiB RAW LIO-ORG lun01 disk, online, while the 80 GiB system disk was GPT/SAS. **Never assume disk numbers are stable after reboot or reconnect.**

~~~powershell
Get-Disk | Select Number,FriendlyName,BusType,Size,PartitionStyle,OperationalStatus,IsOffline
~~~

For a **new, verified blank** LUN only, this guard checks bus type, capacity and RAW state before initialising. Replace the placeholder with the confirmed disk number. Never reinitialise an existing LUN.

~~~powershell
$diskNumber = <verified-new-disk-number>
Get-Disk -Number $diskNumber |
  Where-Object { $_.BusType -eq 'iSCSI' -and $_.Size -eq 10GB -and $_.PartitionStyle -eq 'RAW' } |
  Initialize-Disk -PartitionStyle GPT -PassThru
Get-Disk -Number $diskNumber | Select Number,FriendlyName,PartitionStyle,HealthStatus
~~~

After rechecking GPT/Healthy, use New-Partition on the verified disk and assign a drive letter. Verify the returned partition number, disk path and letter before formatting **only that new partition** as NTFS, with a descriptive volume label.

~~~powershell
New-Partition -DiskNumber $diskNumber -UseMaximumSize -AssignDriveLetter
Get-Partition -DiskNumber $diskNumber
# Substitute the new, verified partition number; review the confirmation.
Get-Partition -DiskNumber $diskNumber -PartitionNumber <verified-partition-number> |
  Format-Volume -FileSystem NTFS -NewFileSystemLabel 'LAB-SAN-LUN01' -Confirm
~~~

Copy a disposable reference file from local temporary storage to the verified SAN volume and compare SHA-256 hashes. Do not write personal or employer data. See the [evidence record](../../evidence/2026-12-27-iscsi-san-validation.md) for the actual pass result.

## 6. Operations, recovery and safety

- Start the directory server if needed for domain sign-in, then the SAN, then the Windows client. Verify the target listener, authentication and disk before using the volume.
- Before shutdown or a disconnect test, close all files/applications on the LUN. Gracefully shut down the Windows client first or offline **only the verified SAN disk** and disconnect that specific iSCSI session. Shut down the Ubuntu SAN with sudo poweroff or Hyper-V Shut Down, not force power-off. Shut the directory server down last if the lab is finished.
- On reconnect, re-enumerate the disk and confirm expected iSCSI identity/capacity and existing GPT/NTFS partition before bringing it online if required. **Do not initialise or format again.** Read the existing test file and compare its hash to the original. SAN-12 passed on 27 December: the portal was reachable, no automatic session existed, the authorised initiator manually reconnected with its existing CHAP settings, the original healthy NTFS volume returned and the existing file matched its original SHA-256. Automatic reconnection has not been demonstrated.
- SAN-13: a separate 20 GiB Ubuntu test VM was created and installation started; installation completion, initiator installation, private-switch attachment and negative login are not yet confirmed. Complete installation, install the initiator tooling while on the temporary package network, then move the test VM exclusively to the private storage switch with a distinct static address and initiator IQN. Verify the portal is reachable, attempt login from the unapproved identity without modifying the target ACL or weakening CHAP, and confirm no session or LUN was exposed. Recheck the authorised client separately. A rejected malformed CHAP secret is not by itself proof of complete access-control coverage. Do not mount or format any unexpectedly visible device.
- Avoid mounting a normal NTFS LUN read/write on multiple independent clients. Failover clustering/cluster-aware shared storage, reservation behaviour, multiple paths, replication, backups, throughput, latency, redundancy and encryption are separate exercises, not validated here.
- No production, Fibre Channel, SAN array administration or full clustering competence is claimed by this lab. Retain Tailscale for existing remote access; the experimental VPN workstream is paused.

## References

- [Ubuntu targetcli manual (Noble)](https://manpages.ubuntu.com/manpages/noble/man8/targetcli.8.html)
- [Netplan static addressing](https://netplan.readthedocs.io/en/stable/using-static-ip-addresses/)
- [Microsoft: virtual Fibre Channel for Hyper-V](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/plan/virtual-fibre-channel-for-hyper-v)
- [Microsoft: iSCSI shared secret length](https://learn.microsoft.com/en-us/windows/win32/api/vdshwprv/ns-vdshwprv-vds_iscsi_shared_secret)
- [Security and publication](../../SECURITY.md)
