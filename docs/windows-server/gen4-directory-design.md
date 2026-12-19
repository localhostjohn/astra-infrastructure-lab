# Generation 4 — enterprise directory design

**Status:** OU hierarchy validated 2026-12-17; RBAC and scoped delegation configuration verified 2026-12-18; effective access and policy acceptance remain outstanding. Core forest deployment is now recorded in [implementation and acceptance](gen4-directory-implementation.md). All identifiers are fictional public examples.

New single-domain forest: ad.astra.example.test; NetBIOS LAB; alternative UPN suffix to be selected privately and verified before cloud integration. Windows Server 2022 supports Windows Server 2016 domain and forest functional levels. First DC hosts DNS, global catalog and initial five FSMO roles. After promotion, point domain members and the DC at internal AD DNS; configure approved external forwarders instead of public resolvers on domain-member adapters.

```text
ad.astra.example.test
├── Builtin (default container)
├── Computers (default container)
├── Users (default container, CN=Users)
├── Managed Service Accounts (default container)
├── Domain Controllers (default OU)
├── Accounts (custom OU, OU=Accounts)
│   ├── Executive
│   ├── Finance
│   ├── Human Resources
│   ├── Operations
│   └── Digital and Technology
│       ├── Service Desk
│       ├── End User Computing
│       ├── Infrastructure
│       ├── Network Engineering
│       ├── Cyber Security
│       └── Cloud Engineering
├── Devices
│   ├── Desktops
│   ├── Laptops
│   ├── Pilot Devices
│   └── Build and Staging
├── Servers
│   ├── File and Storage
│   ├── Application Servers
│   ├── Management Servers
│   ├── Identity Synchronisation
│   └── Monitoring and Backup
├── Groups
│   ├── Role-Based Access
│   ├── Resource Access
│   ├── Application Access
│   ├── Remote Access
│   ├── GPO Assignment
│   └── Distribution Groups
├── Administration
│   ├── Privileged Accounts
│   ├── Delegated Administrators
│   └── Service Accounts
├── Cloud Identity
│   ├── Cloud Pilot Users
│   └── Cloud Pilot Groups
├── Disabled Accounts
│   ├── Disabled Users
│   └── Retired Computers
└── Testing and Development
    ├── Test Users
    ├── Test Computers
    └── Test Groups
```

This public reference tree reflects the validated custom hierarchy, not a raw directory export or exhaustive list of default objects. Custom OUs are directly beneath the domain root; no redundant ASTRA wrapper OU is required. ADUC rejected the proposed Users OU name at the root; Accounts was adopted instead and the built-in CN=Users preserved. For example:

```text
CN=Users,DC=ad,DC=astra,DC=example,DC=test
OU=Accounts,DC=ad,DC=astra,DC=example,DC=test
```

Use explicit OU distinguished names in provisioning, delegation and policy tooling. Do not move built-in privileged groups or domain controllers into custom departmental OUs. Default containers cannot have GPOs linked directly. A user being placed into an OU does not itself grant permissions. Protect custom OUs against accidental deletion; add the core OUs first and expand as requirements arise. Keep gMSA placement and permissions explicit; no managed service account is deployed.

## Proposed change sequence

| Reference | Scope | Status |
|---|---|---|
| ASTRA-CR-013 | Core enterprise OU structure | Implemented and accepted; 44 custom OUs, 45 protected total; see [CR-013 evidence](gen4-ou-implementation.md) |
| ASTRA-CR-014 | RBAC and delegated administration | Provisioned; structural checks passed; effective access and revocation tests pending ([evidence](gen4-rbac-implementation.md)) |
| ASTRA-CR-015 | Group Policy and client validation | Pilot accepted 19 December; domain join, secure channel, positive and negative user GPO tests and account cleanup verified ([evidence](gen4-client-policy-implementation.md)) |
| ASTRA-CR-016 | Tailscale Hyper-V subnet routing | Deferred |
| ASTRA-CR-017 | Tailscale least-privilege access policies | Deferred |
| ASTRA-CR-018 | Internal DNS over VPN / split DNS | Deferred |
| ASTRA-CR-019 | Remote access security validation | Deferred |

## Remote access design — future work

Tailscale is the preferred private VPN for the lab. Proposed Windows host subnet router for the Hyper-V network; retain the existing Pi remote access workstream. No Tailscale installation on the domain controller is required for subnet routing. Review route overlap, forwarding, firewall, route approval, Grants and split DNS dependencies before implementation. Do not advertise the subnet until access policies are reviewed. Test allowed and denied access, DNS resolution, route withdrawal and recovery; retain local console access. Example groups under Groups/Remote Access: GG-VPN-Staff, GG-VPN-ServiceDesk, GG-VPN-EUC, GG-VPN-Infrastructure, GG-VPN-NetworkEngineering and GG-VPN-Administrators. AD membership does not automatically confer Tailscale entitlement; initially policies are separately managed, with future identity integration subject to capability and licensing validation. VPN changes, secondary DC, dedicated always-on hardware and hybrid identity are parked until DC01 foundations are stable. No new VPN route or policy has been deployed.

## Deployment approach — Hyper-V

The fresh Hyper-V server is patched and integrity-validated; local offline export completed. Independent backup and restore testing remain outstanding. First DC deployment was manual through Server Manager, followed by command-line health validation. CR-005/006 implemented; internal DNS and forwarders, external NTP and AD site configuration verified. Confirm administrator recovery and unique DSRM secret in a private vault before further changes. Post-promotion system-state backup is catalogue-verified; restore remains untested. See [implementation](gen4-directory-implementation.md) and [system-state backup](gen4-system-state-backup.md). See [foundation](gen4-hyperv-architecture.md) and [recovery baseline](gen4-recovery-baseline.md).

## Access and policy design

AGDLP: test account → global role group → domain local resource group → share/NTFS permission. Finance and HR group nesting is implemented; the final share/NTFS permission and permitted/denied access tests are not. The Service Desk pilot now has two user-specific inherited rights scoped to the Test Users OU, with effective allowed/denied tests pending. Reserve Domain Admins for required privileged work. See [CR-014 implementation](gen4-rbac-implementation.md).

Recreate staff user baseline (linked to the custom Accounts OU; desktop background restriction) and workstation baseline (logon notice) as historical design intent; validate actual scope and effective policy. Proposed additional policies: domain password/lockout settings, member server baseline, drive mapping, audit, Windows LAPS and firewall. Domain account policy applies at domain scope; do not apply member-server policies blindly to DCs. Document inheritance, filtering, rollback and gpresult evidence.

## Roadmap (flexible)

December 2026: directory/DNS, OUs, groups, GPOs, client, file services and backup. January 2027: Azure/AZ-104 reinforcement and separately scoped Entra Connect Sync, after identity baseline and recovery are validated. February: enterprise storage, SAN/NAS, RAID/iSCSI/LUNs. March: failover clustering. April onward: monitoring, backup, disaster recovery and operations. Storage and clustering are gated on completed AD foundations. No hybrid synchronisation is currently verified.

This is a personal learning architecture, not an employer configuration or production directory export.

## Pilot acceptance update — 19 December 2026

One Windows 11 member workstation was joined directly to Devices / Pilot Devices. The user-session security pilot is linked to Testing and Development / Test Users; the in-scope standard user received the policy and password-required resume was observed, while the Operations control user did not receive it. Both test accounts are disabled. This validates only the pilot, not the proposed broad staff/device baseline. CR-014 effective delegated access, file permissions and revocation remain untested. See [CR-015](gen4-client-policy-implementation.md).
