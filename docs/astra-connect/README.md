# ASTRA Connect — VPN engineering workstream

**Status: In progress — v0.22.0 isolated pilot candidate (21 December 2026).** ASTRA Connect is an independently designed personal-lab VPN control-plane project using the official WireGuard data plane. It is not a clone of Tailscale or GlobalProtect, not a production deployment, and not yet a verified replacement for an existing VPN.

## Objective

Explore identity-aware private remote access from Windows, macOS, iOS and Linux/Raspberry Pi to explicitly approved lab resources. Learn the engineering behind device enrolment, scoped routing, authentication, gateway reconciliation, revocation, diagnostics, failure handling and eventual cloud integration. Build and verify a simple gateway-based model before considering direct peer discovery, NAT traversal or relays. Do not invent a new cryptographic protocol.

The initial design is inspired by requirements common to enterprise remote access and mesh VPNs: user/device identity, controlled onboarding and offboarding, and reliable private connectivity. It uses its own design and implementation and does not claim affiliation with or endorsement by other vendors.

## Conceptual architecture

This diagram is a design, not an inventory of deployed components. All labels are generic.

```mermaid
flowchart LR
  U[Authorised user] --> I[Identity provider - planned live integration]
  I -. Validated identity and roles .-> C[ASTRA management control plane]
  C --> R[Desired device registry and reviewed peer policy]
  R --> G[Linux WireGuard gateway]
  W[Windows test client] <-->|Encrypted data plane| G
  A[macOS and iOS official WireGuard test clients] <-->|Encrypted data plane| G
  G -. Future scoped subnet routing .-> L[Authorised lab resources]
  G --> D[Local diagnostic and acceptance evidence]
```

The management API is separate from encrypted application traffic and must not be exposed to the public internet in the pilot. Endpoint private keys remain on their owning devices. A gateway reconciles reviewed peer state; revocation must remove the peer from running and persistent configurations. Live identity integration and routing policy enforcement remain acceptance gates, not claims inferred from the diagram.

## Current engineering evidence

| Component | Implemented / observed | Remaining |
| --- | --- | --- |
| Local controller and desired peer registry | Python/SQLite prototype and offline public provisioning, read-only diagnostics, reviewed reconciliation and durable startup workflows; local file and simulated topology tests | Real gateway operations and reboot |
| Secure management | Local TLS 1.3/mTLS, roles and certificate-bound enrolment prototype; real local TLS and synthetic-token tests | Reviewed deployment, production hardening, actual platform authentication |
| Microsoft identity | Entra-shaped token validation and optional Microsoft sign-in adapter; fixtures and local integration tests | Live Entra tenant, app registration/enterprise application, token/discovery, Conditional Access and actual VPN authorisation |
| Windows | Desktop/onboarding/diagnostic prototype and dedicated WireGuard service adapter | Native UI, service, ACL, routing and tunnel tests |
| Apple | Manual public-only field sheet with official WireGuard app path; gateway-side browser challenge | Physical Mac/iPhone key handling, actual tunnel, routes, disconnect/roaming and eventual native signed applications |
| Linux data-plane pilot | Isolated kernel-runner code for ICMP, correlated TCP, two approved peers, one revoked-peer denial with a working positive control, interface restart and cleanup | Actual WireGuard kernel execution; current workspace cannot perform it |
| Hyper-V pilot preparation | Read-only readiness collector, categorical offline reviewer, proposed disconnected guest configuration, verified nonbootable transfer ISO | Windows PowerShell execution, actual VM creation and Linux package/namespace readiness |
| Azure | Offline private network and gateway infrastructure templates and identity checklist | Approved provider validation, private access, budget, deployment and live acceptance |
| Raspberry Pi access | Future scoped subnet-routing requirement | No ASTRA Connect subnet router has been deployed or tested |

### Release progression

| Candidate group | Primary focus |
| --- | --- |
| v0.1–v0.5 | Controller, local client/management interfaces and secure control-plane foundations |
| v0.6–v0.10 | Identity fixtures, desired/runtime peer reconciliation, durable state, paired acceptance and isolated kernel runner |
| v0.11–v0.14 | Reviewed provisioning, onboarding, support diagnostics and private Azure design |
| v0.15–v0.18 | Entra validation, sign-in prototype, Apple public provisioning and browser traffic evidence |
| v0.19–v0.21 | Release evidence inventory, TCP application challenge and revoked-peer TCP denial with same-listener approved-peer control |
| v0.22 | Read-only Hyper-V host preparation and offline project transfer media |

The v0.22 release passed **624 local Python tests** from the extracted release; dashboard and legacy JavaScript checks also passed (stubbed DOM / mocked HTTP, not native browser rendering). The suite includes fixture-based tests and real local loopback TLS/TCP exchanges. It does not demonstrate encrypted WireGuard traffic, native-device connectivity, actual Entra login or Azure deployment. The new PowerShell collector has not been executed or parsed on a Windows runtime. The ISO is an ordinary nonbootable data disc containing the release ZIP and checksum; Ubuntu installation media and official guest packages are separate.

This repository contains **sanitised portfolio documentation only** for this workstream. The source/release artefacts remain separate for review; no public downloadable release is claimed. The private v0.22 ZIP digest is recorded for reproducibility, not as a cryptographic signature: `46189a7e095053f597f334876853eef54ea37ca471c6aa87f344ad3996b769a5`.

## Next steps

1. Collect the real read-only host readiness report on a personal Hyper-V host.
2. After approval, create one fresh disposable Linux guest, stage official dependencies, disconnect from the external network and run the isolated data-plane harness. See the [pilot acceptance plan](pilot-acceptance.md).
3. After the first real Linux result, test the dedicated Windows service and split-tunnel paths, disconnect/reconnect and durable revocation after a real gateway reboot.
4. Exercise macOS and iOS using separate approved peers and official WireGuard applications; gateway-side browser evidence alone cannot establish native or client-side behaviour.
5. Independently evaluate identity integration, private Azure hosting, routing/DNS, Raspberry Pi subnet access, authenticated endpoint discovery/relay and mobile/native deployment.

The existing remote-access setup must remain available until a separate migration plan, security review, device acceptance and tested recovery have been completed. See the [engineering journal entry](../engineering-journal/entries/2026-12-21-astra-connect-pilot-preparation.md).

## Security and scope

Use only owned and explicitly authorised isolated systems. Do not test against employer infrastructure or expose privileged interfaces publicly. Record failures and limitations rather than inferring success from mock tests, unsigned reports or a green UI. Keep raw reports, internal addresses, tenant/subscription IDs, endpoint identifiers, keys, tokens, certificates containing secrets and deployment configurations private. Follow the repository's [security and disclosure policy](../../SECURITY.md).
