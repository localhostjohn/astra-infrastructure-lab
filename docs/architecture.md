# Reference Architecture

## Scope and assumptions

This document describes an illustrative infrastructure lab. It is not a live network inventory, and its addresses, hostnames and domain are fictional. The Windows and Pi workstreams have been developed through separate lab exercises; their integration must not be assumed to be complete.

## Example addressing

| Segment | Example range | Purpose | Status |
| --- | --- | --- | --- |
| Management | `192.0.2.0/27` | Administrative access | Reference design only |
| Servers | `192.0.2.32/27` | Directory and application servers | Reference design only |
| Clients | `192.0.2.64/26` | Lab workstations | Reference design only |
| Container services | `192.0.2.128/27` | Linux/container workloads | Reference design only |
| Lab directory | `ad.astra.example.test` | Illustrative AD DNS namespace | Fictional |

The `192.0.2.0/24` range is reserved for documentation and must not be copied into a real routing design. Allocate actual non-overlapping RFC1918 ranges when implementing an isolated network. Do not reuse an existing home or enterprise subnet without checking for conflicts.

## Identity and management

A Windows Server lab provides AD DS and DNS services for directory administration exercises. Normal user identities, privileged accounts and service accounts should have separate purposes and permissions. Administrative access is limited to authorised management paths; standard users should not receive domain-wide privileges.

The cloud VM is part of a personal Azure lab. An eventual connection to Microsoft Entra ID is a separate, planned workstream requiring verified DNS, identity scope, synchronisation prerequisites, licensing and rollback considerations. No completed hybrid synchronisation is asserted here.

## Linux and container services

Following [CHG-001](engineering-journal/entries/2026-12-30-pi-service-decommissioning.md), the Raspberry Pi runs five core containers: Portainer, Homepage, Uptime Kuma, AdGuard Home and NGINX Proxy Manager. Authentik, the resource-metrics stack, NetAlertX and RustDesk server were retired; recovery data was retained. Tailscale is installed on the Pi host, providing a private remote-access path and an approved subnet route to the home LAN. A MacBook Neo and iPhone have also been configured as Tailscale endpoints on the Astra tailnet. The iPhone has been used to validate remote access to the private service portal over cellular data. Private DNS uses Tailscale Split DNS with AdGuard Home, while Nginx Proxy Manager provides trusted HTTPS using the Astra Root CA.

The [PowerShell infrastructure console](engineering-journal/entries/2026-12-30-powershell-infrastructure-console.md) provides private SSH administration and a read-only remote health check from the Windows workstation. Hyper-V inventory is a separate host-role operation; membership was verified, but effective access after security-token refresh remains to be tested. Service-specific access remains independently scoped and should not be inferred for services that have not been tested.

Container management interfaces should remain accessible only through appropriately restricted management networks or private access controls. Publishing a port is not the same as authorising access; both host/network filtering and application authentication must be considered.

## Internal PKI and device trust

Astra now uses a two-tier internal PKI for the private lab: an offline/tightly protected **Astra Root CA** signs an **Astra Internal Issuing CA**, which in turn issues service and client certificates. The existing private wildcard service certificate continues to provide server-side TLS for the internal service namespace, while device certificates can be issued separately for TLS client authentication.

A first Windows test workstation has been issued a client certificate with the `TLS Web Client Authentication` extended key usage. Nginx Proxy Manager was configured with a CA trust bundle for client-certificate validation, and a dedicated private test proxy was used to validate mutual TLS (mTLS). The positive test succeeded when the browser presented the Astra-issued client certificate; a request made without a client certificate was rejected with HTTP 400 before the backend application was reached.

Phase 2 extended the same trust model to a macOS administrator endpoint. The MacBook uses the Astra Root CA as its system trust anchor and a separate device certificate, issued by the Astra Internal Issuing CA, for client authentication. Positive browser access and a negative no-client-certificate test were both validated.

Portainer is the first production-like Astra administration endpoint now protected by selective mTLS through Nginx Proxy Manager. The protected hostname requires an Astra-issued client certificate before Portainer authentication is reached, while the direct Portainer management port is intentionally retained as a recovery path that bypasses the reverse proxy.

This establishes **PKI & Device Trust Phase 2A**. mTLS remains selective rather than universal. Future rollout should continue device-by-device and service-by-service, with recovery access designed before additional critical administration endpoints are protected.

DNS filtering and backup services are separate workstreams. The existence of a blocklist or backup snapshot does not establish that DNS filtering is active for every device or that full disaster recovery has been tested.

## Trust boundaries

```mermaid
flowchart LR
    U[Administrator] -->|Authenticated private access| M[Management boundary]
    N[MacBook Neo / Tailscale endpoint] -->|Private tailnet access| M
    M --> W[Windows lab]
    M --> P[Pi management]
    W --> I[Lab directory identities]
    P --> C[Container workloads]
    C --> D[DNS and monitoring services]
    U -->|SSH key and saved host alias| P
    C --> H[Homepage / reverse proxy / container management]
    P --> R[Backup storage]
    W -. Future hybrid identity design .-> E[Entra ID]
    M -. Future routed segmentation .-> V[Lab VLANs]
```

The intended control model is least privilege, separate administrative identities, management-plane restrictions, encryption for remote access, and explicit authorisation before enabling network exposure. Segmentation is a planned learning outcome, not a claim that an existing home router or switch currently enforces these boundaries.

## Dependencies and failure domains

- Directory services depend on reliable DNS, time synchronisation and suitable connectivity.
- A cloud-based directory service may be unavailable to local clients during an internet or VPN outage; clients and services must be designed with that dependency in mind.
- Container services depend on host storage, networking, Docker and their individual application data.
- DNS filtering can disrupt normal browsing if upstream DNS or blocklist policy is misconfigured.
- Monitoring must not be mistaken for a backup, and a backup must not be mistaken for a tested recovery plan.

## Planned validation

Record the actual topology in a private inventory. Test DNS and directory resolution, management access, GPO application, service-account permissions, container health, monitoring alerts and backup restoration as independent exercises. Recreate public diagrams using role-based hostnames and documentation-only addressing rather than publishing a screenshot of the real infrastructure.
