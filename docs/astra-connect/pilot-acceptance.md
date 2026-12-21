# ASTRA Connect — first live pilot and acceptance plan

**Status: Proposed / not run on real WireGuard infrastructure.** The v0.22 candidate includes a real-kernel acceptance runner, local development tests and a non-mutating host readiness reviewer. The purpose of the first pilot is to obtain evidence of genuine encrypted application traffic and safe revocation, not to add more features or replace any existing VPN.

## Stage 1 — Prepare one dedicated Linux guest

Proposed configuration (not an existing server inventory):

| Setting | Proposed value |
| --- | --- |
| Platform | Personal Hyper-V host, fresh Gen 2 guest |
| Operating system | Supported, reviewed Ubuntu Server amd64 installation ISO |
| vCPU | 2 |
| Startup memory | 3 GiB, fixed |
| New dynamic disk | 32 GiB maximum |
| Networking | Not connected initially; no new or modified host switch |
| Startup | Manual only; appropriate Linux Secure Boot template |

The proposed read-only checks cover host inventory access, non-conflicting name and storage destination, CPU/memory/disk headroom and comparison of installer SHA-256 to a trusted distribution-published expected digest. Their results are categorical and preliminary, not resource reservations. The Windows PowerShell collector still requires native validation. The proposed settings are not a universal sizing recommendation.

After explicit approval and source review, stage the official distribution packages in the disposable guest via an approved personal installation path. Disconnect the external network afterwards. Transfer the reviewed ASTRA source using the offline nonbootable data disc. Do not mount or alter an unrelated disk, reuse an existing VM, change personal VPN or workplace routes, or create an internet-facing management endpoint.

## Stage 2 — Isolated real-kernel trial

Preconditions: disposable guest with console recovery, verified root-owned source tree, official WireGuard tools, Linux capabilities and namespace/mount support, approved test. The runner is designed to create its own disposable bridge, gateway and two clients in isolated namespaces, with fresh keys and temporary private state. It uses no real home subnet.

| Check | Required observed result |
| --- | --- |
| Isolation and setup | Distinct namespaces, private transient state, authorised disposable topology, no external interface/default route |
| Positive connectivity | Both approved peers complete ICMP and an independent correlated TCP application challenge on expected overlay interfaces |
| Telemetry | Recent handshake plus increasing RX/TX counters in separate ICMP/TCP observation windows on both endpoints |
| Revocation | Revoked peer absent from active and persistent startup configuration |
| Negative application test | Revoked peer cannot establish TCP within the bounded window while its expected route and underlay are still available; immediate refusal or unrelated route/setup error is not proof |
| Positive control | The remaining approved peer completes the TCP challenge on the same still-running listener, excluding an unavailable application as the explanation for the negative result |
| Restart | Repeat denial and approved-peer connectivity after client and saved-config gateway interface restarts |
| Hygiene | No new default routes; explicit cleanup verified, no residual temporary lab state |

Any blocked prerequisite, unexpected route, missing counter, mismatch or incomplete cleanup is a failure/inconclusive result; stop and review. A valid schema-3 locally produced kernel report is necessary evidence but unsigned and not independently attested. Older positive-only/ICMP-only reports do not satisfy the current gate. The pilot tests an interface restart, not a full host reboot.

## Stage 3 — Separate real-client pilot

After the real isolated Linux trial passes and is manually corroborated, prepare a separate authorised gateway and Windows test client with local recovery access. Capture stopped baseline, correlated positive TCP/traffic evidence, unchanged unrelated default routes, actual Windows service/UI operation, disconnect, durable revoke and negative reconnect after a real gateway reboot while an approved client still works.

Then evaluate the Mac and iPhone using separately enrolled official WireGuard app profiles. Verify actual selected routes, DNS, recovery, reconnect/roaming and revocation independently. A gateway-only browser challenge does not establish the physical platform, full client route table or working native application.

## Evidence collection template

Keep raw files and sensitive topology data in private storage. Publish only a reviewed, sanitised summary.

| Evidence | Record from the real test |
| --- | --- |
| Candidate version and reviewed source fingerprint | Pending |
| Host readiness and guest isolation | Pending |
| Positive ICMP/TCP and both-end transfer observations | Pending |
| Revoked peer denial and approved same-listener positive control | Pending |
| Interface restart recovery and cleanup | Pending |
| Windows split-tunnel, service and real reboot/non-reconnect checks | Pending |
| Unexpected outcomes, failure investigation and rollback | Pending |
| Independent security review and migration decision | Pending |

Report actual timestamps/conditions and pass/fail/blocked/inconclusive status after each run; do not invent performance, availability or security outcomes. The 624 passing development tests are useful implementation evidence but are **not** a successful live tunnel.

## Stop/go decision

- **Stop now:** the current development workspace lacks WireGuard and network administration capability. No live gate is claimed.
- **Go to Windows test:** only after a real, complete, independently reviewed Linux data-plane result.
- **Go to mobile/cloud/routing expansion:** only after positive and negative peer evidence and recovery are understood. Live identity, Azure hosting, subnet routing and native apps are separate projects.
- **Replace existing VPN:** only after security review, independent device/platform and failure/leak testing, staged migration and an exercised rollback path. Do not remove existing recovery access while testing.
