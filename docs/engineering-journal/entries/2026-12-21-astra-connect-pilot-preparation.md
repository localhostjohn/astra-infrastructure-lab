# 21 December 2026 — ASTRA Connect pilot preparation

**Status:** In progress — application prototype and pilot preparation; no real WireGuard run.  
**Tags:** networking, linux, windows, security, identity, azure, automation, validation

## Problem / opportunity

Develop an original personal-lab VPN control plane to understand the infrastructure behind identity-aware remote access. A working personal VPN should eventually allow approved Windows, macOS, iOS and Linux clients to reach authorised lab resources without relying indefinitely on a third-party control plane. Existing private connectivity is an important recovery dependency and must not be replaced prematurely.

## Requirements and constraints

- Use an established encrypted data plane; avoid custom cryptography.
- Separate management-plane authentication and desired state from tunnel traffic.
- Device-scoped onboarding, explicit authorisation, runtime/persistent revocation, route stability, diagnosis and controlled recovery.
- Use disposable personal test infrastructure, never employer systems.
- Initial implementation is gateway-first; native cross-platform clients, mesh/relay and actual Entra/Azure deployment are follow-on workstreams.
- Development environment has no official WireGuard tools or network-admin capability. Native Windows PowerShell and Hyper-V are unavailable. Development tests cannot resolve those constraints.

## Options considered

1. Use existing managed VPN access unchanged: proven current recovery/access path and lowest operational risk, but less opportunity to learn control-plane engineering.
2. Build a gateway-first lab controller on official WireGuard: supports isolated and measurable incremental testing without inventing cryptography.
3. Start with a full peer-to-peer mesh and native clients: higher implementation, identity, NAT traversal, relay and platform signing burden before a first useful tunnel.

**Decision:** select option 2 as the initial learning project while maintaining option 1 for recovery. Defer option 3 until the simpler tunnel and revocation lifecycle are demonstrated. A later Azure or Entra design must be separately reviewed and tested, not assumed by this decision.

## Implementation to date

v0.22 contains a local device registry/controller, scoped management prototype, reviewed provisioning and reconciliation, durable state, Windows desktop candidate, Apple public-profile workflow, offline cloud/identity plans and a guarded isolated Linux pilot. Recent work strengthened the acceptance criteria from a ping/handshake to correlated application traffic, then an expected revoked-peer TCP timeout with a successful approved peer on the same listener. The release also includes a read-only Hyper-V readiness collector, categorical reviewer and offline data-media workflow.

See the [ASTRA Connect workstream](../../astra-connect/README.md) for the evidence boundary and roadmap.

## Validation and measurements

- v0.22 extracted release: **624 Python automated tests passed**; retained dashboard and legacy JavaScript checks passed.
- Observed local loopback TLS and TCP exchanges; synthetic claims, fixture-based peer/routing/role checks, rejection and report correlation tested. Native browser/window, OS service and real WireGuard data-plane acceptance are still pending.
- New host reviewer: 19 tests covering exact schema, dependencies, contradictory reports, path privacy boundary, ISO mismatch and CLI behaviour. PowerShell source has static cross-language contract checks only, not a native runtime test.
- Offline transfer disc was verified to be nonbootable and to contain the exact reviewed release ZIP, its checksum and instructions.
- Actual development workspace readiness: blocked due to missing WireGuard tools and required capabilities. No real Windows host report, VM creation, encrypted tunnel, live tenant/cloud configuration, user network migration or security certification has occurred.

Raw fixtures are not genuine live test results. No performance or availability measurement is claimed. The repository intentionally records sanitised design and validation boundaries rather than actual private configuration, release source or credentials.

## Reflection and next action

Mock and loopback testing is useful for deterministic logic but cannot prove the kernel path, operating-system routing or real revocation. A successful UI or handshake alone is insufficient; the next measurable milestone should be a genuine encrypted application exchange and a negative test whose positive control establishes service availability.

Use a fresh disposable personal Hyper-V guest with independent console recovery, no connection to the existing lab domain or workplace network, and official distribution packages. Collect real [pilot acceptance evidence](../../astra-connect/pilot-acceptance.md) before considering any deployment or migration. Preserve the existing remote-access setup. Maintain the existing study priorities and treat this as a controlled personal engineering exercise, not a claim of completed production or academic assessment.
