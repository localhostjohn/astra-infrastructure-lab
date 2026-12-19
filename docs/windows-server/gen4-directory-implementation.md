# Generation 4 — Active Directory implementation and acceptance

**Checkpoint:** 17 December 2026. Personal lab. All example identifiers and addresses are fictional; measurements and outcomes are from the actual lab session. Raw evidence is retained privately.

## Change record

| Reference | Scope | Outcome |
|---|---|---|
| ASTRA-CR-005 | Install AD DS and management tools | Succeeded; DNS deferred to promotion |
| ASTRA-CR-006 | Forest promotion, DNS, NTP and site topology | Implemented; core checks passed with recorded exceptions |
| ASTRA-CR-012 follow-up | Post-promotion system-state protection | Backup and catalogue verified; restore untested |
| ASTRA-CR-013 | Custom OU hierarchy | Implemented and accepted; [evidence](gen4-ou-implementation.md) |

Preconditions: patched Windows Server 2022 Standard Evaluation guest, network and time checks passed, no pending update reboot, local pre-AD offline export available. Secure administrator/DSRM credential storage must be confirmed privately; no passwords published.

## Forest deployment

Manual Server Manager installation of AD DS, management tools and Group Policy Management; promotion wizard installed DNS. New single-domain forest (example ad.astra.example.test, NetBIOS LAB); writable first DC LAB-DC01, Windows Server 2016 forest/domain functional levels, DNS and Global Catalog enabled. Default NTDS and SYSVOL paths retained. Prerequisites passed; legacy crypto and DNS delegation warnings reviewed, secure defaults retained, no public delegation. Automatic restart followed by successful domain Administrator sign-in.

All five FSMO roles verified on first DC. ADWS, DFSR, DNS, KDC, Netlogon and NTDS running automatically. SYSVOL and NETLOGON shares present. DCDiag connectivity, advertising, SYSVOL, Netlogon, role holders, RID, services, references, naming contexts and locator tests passed. DFSREvent failed on recent startup events; subsequent normal state verified in [INC-005](incidents/ASTRA-INC-005.md). No inter-DC replication demonstrated.

## DNS implementation

| Reference configuration | Observed outcome |
|---|---|
| Example IPv4 192.0.2.10/24; gateway 192.0.2.1 | Static guest network retained |
| Adapter DNS | IPv4 changed from loopback to own static address; IPv6 loopback retained |
| Domain and forest DNS zones | Primary, AD-integrated |
| External resolution | Existing external forwarders retained; external A lookup succeeded |
| LDAP and Kerberos SRV | Correct DC target and ports 389 / 88 |
| Reverse zone | Example 2.0.192.in-addr.arpa, primary, AD-integrated, domain replication scope, secure dynamic updates |
| PTR | Example 192.0.2.10 resolves to LAB-DC01.ad.astra.example.test |

GUI DNS change initially not reflected in read-only queries; later output confirmed intended configuration. Exact cause and which action made the change persist were not established. DCDiag DNS authentication/basic tests passed; other dedicated DNS subtests not run. Internal/external A, LDAP/Kerberos SRV, PTR and nslookup validated.

## Time services

Forest-root PDC initially used domain hierarchy settings and Hyper-V time integration. Five external NTP stripchart samples succeeded (offset magnitude about 2.16 s). Configured one tested external peer in client mode; peer active but Hyper-V remained selected. Gracefully shut down guest, disabled only Hyper-V time integration, restarted. Startup fell back to local CMOS clock after DNS failures; manual rediscovery succeeded (see [INC-006](incidents/ASTRA-INC-006.md)).

Final status: external NTP selected; stratum 5 (peer stratum 4), leap indicator 0, last sync error 0, reliable time service role and TIMESERV/GTIMESERV discovery flags. Phase offset 0.756 s, Hold state. Single peer and automatic post-boot recovery remain outstanding; stripchart and phase-offset figures are not a controlled benchmark.

## AD Sites and Services

Renamed default site to example LAB-HYPERV and associated example subnet 192.0.2.0/24. Existing DC server object retained. Verified site and subnet association, DC site, local discovery and site-specific LDAP SRV record on port 389.

## Read-only validation examples

Replace fictional identifiers privately; do not run against production.
```powershell
Get-ADDomain
Get-ADForest
Get-ADDomainController -Identity LAB-DC01
netdom query fsmo
Get-Service NTDS,DNS,KDC,Netlogon,ADWS,DFSR
net share
dcdiag /v
dcdiag /test:DNS /DnsBasic /v
Get-DnsServerZone
Resolve-DnsName _ldap._tcp.dc._msdcs.ad.astra.example.test -Type SRV -Server 192.0.2.10
Resolve-DnsName 10.2.0.192.in-addr.arpa -Type PTR -Server 192.0.2.10
w32tm /query /status /verbose
nltest /dsgetdc:ad.astra.example.test /timeserv /force
Get-ADReplicationSite -Filter *
Get-ADReplicationSubnet -Filter *
nltest /dsgetsite
```

## Acceptance and open work

Core service checks accepted at checkpoint, not production readiness. Preserve logs and retest after DFSREvent 24-hour window. Review LDAP signing, channel binding and attribute/owner authorization warnings, guest VBS/Credential Guard, write-cache and WinRM SPN startup warnings. Monitor database/DFSR events. [Post-promotion backup](gen4-system-state-backup.md) verified in catalogue; restore and offline copy outstanding. CR-013 custom OUs implemented and validated; [CR-014 scoped RBAC](gen4-rbac-implementation.md) provisioning and structural delegation verified on 18 December, with effective-access tests outstanding. NTP startup failure recurred and manual rediscovery recovered synchronization ([INC-006](incidents/ASTRA-INC-006.md)). At the 18 December checkpoint the next tasks were CR-014 permission acceptance, GPO pilot and separate client join. No hybrid sync, VPN route or second DC claimed.

## 19 December 2026 — Client and recovery checkpoint

After the DC cold export, all six core services were running and the five targeted DCDiag checks passed. External NTP synchronization was manually recovered after another Local CMOS Clock startup recurrence. System-state backup retry succeeded before the domain join. [CR-015](gen4-client-policy-implementation.md) then validated a Windows 11 member's domain join, computer OU, secure channel, domain user authentication and positive/negative user GPO scope; both pilot users were disabled at cleanup. CR-014 effective permissions and revocation, post-join backup, independent copy, isolated restore, and the historical directory-warning retest remain outstanding.
