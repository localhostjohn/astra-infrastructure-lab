# ASTRA — Reference Architecture

**Portfolio checkpoint: 19 December 2026.** This is a sanitised logical view of separate personal lab workstreams, not a live inventory. Solid connections show the documented relationship within a workstream; dashed connections show a proposed or only partially validated relationship. No home-to-Azure VPN, Hyper-V-to-Pi routing or hybrid identity integration is assumed.

## 1. Architecture overview

```mermaid
flowchart TB
    subgraph HV["Generation 4 — local Hyper-V (current Windows workstream)"]
        H["Windows host / WinNAT"] --> SW["Internal virtual switch"]
        SW --> DC["LAB-DC01<br/>AD DS · DNS · time"]
        SW --> PC["LAB-W11-01<br/>Domain member"]
        PC -->|"Domain authentication, DNS, pilot GPO"| DC
        DC -->|"System-state backup"| B["Attached backup VHDX"]
        H -->|"Powered-off export"| X["Local cold copy"]
        SW -.->|"Later deployment"| FS["LAB-FS01<br/>SMB / NTFS"]
    end

    subgraph PI["Private services — Pi / home lab (earlier validated checkpoints)"]
        U["Authorised remote endpoint"] --> T["Tailscale private access"]
        T --> P["Pi 5 / subnet router"]
        P --> DNS["AdGuard Home / private DNS"]
        T --> N["Nginx Proxy Manager / TLS"]
        N --> C["Docker services"]
        P --> M["Monitoring / service health"]
        C --> R["RustDesk registration"]
        P --> BK["Encrypted Restic backup"]
    end

    subgraph AZ["Azure — separate cloud learning workstream"]
        AZD["Bicep network foundation"] -.->|"Design / deployment validation"| VNET["VNet / subnets / NSGs"]
        VNET -.->|"Reference placement"| VM["Earlier Windows Server VM<br/>Current state unverified"]
    end

    subgraph HY["Hybrid identity — planned, not deployed"]
        SYNC["Dedicated identity sync service"]
        EN["Microsoft Entra ID"]
        IN["Microsoft Intune"]
        SYNC -.->|"Scoped synchronisation"| EN
        EN -.->|"Device identity / policy design"| IN
    end
    DC -.->|"Future identity integration"| SYNC
    PC -.->|"Future enrolment pilot"| IN
```

The Pi, Windows lab and Azure learning environment have separate operational boundaries. Earlier VirtualBox builds are recorded as historical exercises, not an active part of the Hyper-V topology. The cloud diagram is a reference design, not evidence of a provisioned VNet or live VM. The PC in the local domain diagram is not asserted to be the same Windows endpoint recorded in earlier RustDesk and PKI exercises.

| Workstream | Observed state | Remaining boundary |
| --- | --- | --- |
| Generation 4 Hyper-V | DC and domain workstation validated at 19 December checkpoint | Scoped delegation and recovery gates incomplete |
| Raspberry Pi | Private DNS, TLS, remote access, containers and selected mTLS tests recorded previously | Current uptime and every service path not verified |
| Azure | Separate historical VM and Bicep learning repository | Current cloud resource inventory, topology and repeatability need verification |
| Hybrid identity and Intune | Proposed baseline | No verified sync, enrolment or Conditional Access evaluation |

## 2. Local Windows foundation

### Logical addressing (documentation-only)

The Hyper-V lab uses an isolated internal switch, a host gateway and WinNAT; static guest addressing is used because DHCP is not provided on this switch. The values below are examples representing the topology, not deployable IP assignments.

| Component | Fictional reference | Role |
| --- | --- | --- |
| Lab subnet | 192.0.2.0/24 | Internal virtual network |
| Host gateway | 192.0.2.1 | WinNAT gateway |
| LAB-DC01 | 192.0.2.10 | AD DS, DNS, GC, PDC time and FSMO roles |
| LAB-W11-01 | 192.0.2.100 | Windows 11 pilot domain member; AD DNS |
| Directory DNS namespace | ad.astra.example.test | Fictional AD forest/domain |
| LAB-FS01 | Not allocated | Future domain-member file server |

The 192.0.2.0/24 range is reserved for examples; allocate non-overlapping private ranges for an actual lab. NAT is not a substitute for firewall or identity controls. No inbound publication or VPN into the Generation 4 lab has been validated.

### Identity and policy

The single-DC forest was promoted and DNS, site topology and targeted health checks validated. The custom Accounts, Devices, Servers, Groups and Administration OUs form part of the 44-OU enterprise design; the default Domain Controllers OU is retained and protected. 27 synthetic identities, 15 custom security groups and scoped ACEs were provisioned. Finance and HR group nesting follows the intended account → global group → domain-local group → resource permission model; SMB/NTFS permissions have not yet been assigned or tested.

The Windows 11 client joined Devices / Pilot Devices, and its secure channel passed. The user-session GPO is linked to Testing and Development / Test Users, not the client OU. Positive user-policy results and password-required resume were observed; the Operations control identity did not receive that pilot GPO. Both temporary test identities were disabled afterwards. This is not proof of effective Service Desk delegated password reset/unlock or revocation.

The PDC uses an external time source at successful checkpoints; automatic startup recovery has failed repeatedly and manual rediscovery has recovered synchronization. Client time hierarchy testing and resilient time configuration remain follow-up.

Detailed evidence: [Hyper-V foundation](windows-server/gen4-hyperv-architecture.md), [directory implementation](windows-server/gen4-directory-implementation.md), [OU design](windows-server/gen4-directory-design.md), [RBAC](windows-server/gen4-rbac-implementation.md), [CR-015](windows-server/gen4-client-policy-implementation.md), [NTP incident](windows-server/incidents/ASTRA-INC-006.md).

### Recovery boundary

The live DC OS VHDX and backup VHDX are on separate physical storage devices attached to the same host. The pre-join cold export and backup VHDX share internal host storage. Neither provides independent off-host protection. The 19 December retry created a successful system-state catalogue entry; the prior partial version remains documented. The latest valid backup predates domain join. Test-VHD proves virtual disk container validity, not a working restore.

See [system-state backup](windows-server/gen4-system-state-backup.md), [cold export](windows-server/gen4-recovery-baseline.md) and [INC-008](windows-server/incidents/ASTRA-INC-008.md).

## 3. Azure and future hybrid connectivity

The [Azure VM runbook](windows-server/azure-vm-deployment.md) documents a historical personal IaaS exercise. It is not an extension of the local domain and its current deployment state, VM sizing, NSG rules and backup state are unknown.

The [Bicep foundation](../infra/bicep/README.md) develops parameterised VNet, subnet and network security group deployment skills. Azure administration is the next cloud study focus: management scope, RBAC, network topology, monitoring, storage, backup, cost controls and teardown. Validate deployments in an isolated resource-group scope before relying on them.

Proposed later design:

- Non-overlapping network segments and explicitly authorised private connectivity.
- Hub-and-spoke routing, private endpoints and DNS resolution as bounded networking experiments.
- A dedicated identity synchronisation service with a limited pilot OU/group scope, least privilege and rollback.
- A separately planned Intune/Entra enrolment, compliance and Conditional Access pilot.
- No broad synchronisation or unrestricted public administration; evaluate licensing, prerequisites and cost before deployment.

See the [Intune baseline](intune/README.md) and [roadmap](roadmap.md). The [AWS EC2 Nextcloud ADR](engineering-journal/decisions/ADR-003-evaluate-aws-ec2-private-nextcloud.md) is a separate proposed feasibility study, not an active AWS deployment.

## 4. Private services, access and certificate trust

The Pi workstream includes Docker, Portainer, Tailscale, AdGuard Home, Nginx Proxy Manager, Uptime Kuma, monitoring and a self-hosted RustDesk OSS server. Tailscale is installed on the Pi host and an approved subnet route was recorded. A cellular iPhone successfully accessed the private service portal in September. Split DNS through AdGuard Home and HTTPS through NPM were validated on that path. RustDesk Windows client registration was observed; a complete off-site remote-control session was not established.

### Two-tier PKI

```mermaid
flowchart LR
    ROOT["Astra Root CA<br/>Protected signing key"] --> ISS["Internal issuing CA"]
    ISS --> DEV["Unique device client certificate"]
    ISS --> SVC["Service certificate"]
    DEV -->|"Client authentication"| NPM["Nginx Proxy Manager<br/>Selective mTLS"]
    SVC -->|"Server authentication"| NPM
    NPM --> PORT["Portainer<br/>Application authentication"]
    ADMIN["Authorised administrator"] -->|"Separate recovery path"| PORT
```

The protected Portainer hostname requires an Astra-issued client certificate before application authentication. Earlier Windows and macOS positive/no-certificate negative tests passed, including the no-client-certificate HTTP 400 response. The direct management path was retained for recovery; it bypasses the proxy and must be restricted independently. Selective mTLS is not universal application authorisation or a claim of current endpoint posture.

See [remote access](remote-access.md), [PKI ADR](engineering-journal/decisions/ADR-002-two-tier-pki-selective-mtls.md) and [Portainer upgrade / mTLS validation](engineering-journal/experiments/EXP-002-validate-portainer-selective-mtls.md).

## 5. Trust boundaries and failure domains

| Boundary / dependency | Design principle | Evidence or limitation |
| --- | --- | --- |
| Directory management | Separate user and privileged roles; narrow task permissions | OU ACE inspection passed; effective delegated access tests pending |
| Windows lab network | Internal switch, static addressing, NAT and explicit management paths | Tested gateway, DNS and member secure channel; no cross-lab route asserted |
| Private Pi access | Tailnet authorisation, DNS and TLS; restrict host management ports | Tested selected service path; each new service needs its own test |
| PKI and proxy | Protect issuing/root keys; authenticate clients selectively | Recorded trust tests; retain restricted recovery path |
| Cloud management | Scoped identity, network controls, cost/teardown checks | Reference architecture; current resource state unverified |
| Storage and recovery | Independent copies and isolated restore | Same-host DC backup/export; selected Pi test-file restore recorded |
| Observability | Availability, latency, logs and alert testing | Monitoring exists in historical records; no assumption of universal alert coverage |

A DC/DNS outage affects discovery and authentication; a home power or ISP outage can affect Pi private access; a proxy or certificate failure may block protected entry points; a common host or storage failure can affect both live and backup data. Monitoring is not backup, and a successful backup is not proof of restoration.

## 6. Next validation gates

1. Complete CR-014 effective delegated reset/unlock, out-of-scope denial and revocation tests.
2. Refresh the recovery baseline after the join; preserve independent copies and plan isolated restore testing.
3. Investigate automatic time-source recovery and review outstanding AD health warnings.
4. Test file services and SMB/NTFS permissions in their own scoped change.
5. Continue AZ-104 practice with bounded deployments; design later network and identity integration independently.

The architecture is intentionally dated. Revisit it when an actual interface, trust relationship or validation result changes. Keep private inventories and raw logs outside this public portfolio; use [safe publishing rules](../SECURITY.md) and the [Windows evidence register](windows-server/validation-and-recovery.md).
