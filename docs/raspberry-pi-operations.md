# Raspberry Pi Operations and Recovery

## Purpose and status

This workstream documents practical Linux and infrastructure operations on the personal Astra Raspberry Pi 5. It is a learning record, not a complete deployment package or a claim that every service is currently healthy. The existing [operations overview](operations.md) covers the broader principles; this page provides a more focused Pi runbook and evidence plan.

**Current baseline — 30 December 2026:** the Pi is a dedicated core network-services node. Docker runs five retained containers: AdGuard Home, NGINX Proxy Manager, Portainer, Homepage and Uptime Kuma. Host-installed Tailscale remains the private management boundary. Authentik, the Grafana/Prometheus/Node Exporter monitoring stack, NetAlertX and the RustDesk server containers have been decommissioned; their persistent data and private backups are retained. DNS response and native AdGuard administration over HTTPS were validated during the change; full DHCP lease-renewal and broader retained-service validation are not claimed. See [CHG-001: service decommissioning and capacity optimisation](engineering-journal/entries/2026-12-30-pi-service-decommissioning.md) for measured results, recovery controls and remaining assurance follow-up. The operator confirmed four Portainer-managed stacks, internal Portainer authentication and five working initial Uptime Kuma monitors; the final off-device backup checksum matched.

The [PowerShell infrastructure console](engineering-journal/entries/2026-12-30-powershell-infrastructure-console.md) now provides a tested SSH alias and read-only remote memory, filesystem and container inventory from Windows without an interactive SSH session. Agent persistence after restart remains to be checked.

Historical backup scheduling, retention and disposable-file recovery exercises remain relevant. The repository integrity check and complete application recovery remain outstanding. Historical RustDesk validation below describes an earlier architecture, not a running service.

## Illustrative service architecture

This diagram is a conceptual representation using fictional labels. It is not an export of the actual home network.

```mermaid
flowchart TB
    M[MacBook Neo / Tailscale endpoint] --> B[Private Tailscale access]
    A[Other authorised administrator device] --> B
    B --> P[Raspberry Pi 5 / Linux]
    P --> D[Docker Engine]
    D --> C[Portainer]
    D --> U[Uptime Kuma]
    D --> H[Homepage]
    D --> N[NGINX Proxy Manager]
    D --> G[AdGuard Home]
    P -. Historical backup workstream .-> R[Restic backup repository]
    P -. Historical backup workstream .-> S[systemd backup / retention / check units]
    R --> T[Isolated disposable-file restore]
```

The arrows do not imply that all components are currently running or that every path has been tested. MacBook Neo Tailscale endpoint configuration is complete, but service-specific access from that endpoint should be recorded separately when validated. The restore path has been validated for a small disposable dataset, not for a complete application recovery.

## Read-only baseline collection

Run the following commands only on your own Pi. They inspect the current state and do not install packages, restart services, change firewall rules or modify network settings. Review output privately before sharing it; it can contain real hostnames, addresses, mounts and service details.

```bash
hostnamectl
cat /etc/os-release
uname -r
uptime
ip -br address
ip route

docker version
docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'

df -h
lsblk -f

systemctl list-timers --all --no-pager
systemctl status docker --no-pager
systemctl status tailscaled --no-pager
```

For the existing Astra backup workstream, inspect the unit definitions before assuming that a timer is operating correctly:

```bash
systemctl cat astra-backup.service astra-backup.timer
systemctl cat astra-retention.service astra-retention.timer
systemctl cat astra-repository-check.service astra-repository-check.timer
```

If a unit has a different name or is not installed, record that rather than creating or changing it during evidence collection. Service definitions and status output may expose private paths, environment-file locations, repository endpoints or command arguments. Do not publish raw output.

## Evidence register

| Evidence ID | Check | Expected evidence | Status |
| --- | --- | --- | --- |
| PI-01 | Host and OS baseline | Sanitised hardware/OS summary | Pending current verification |
| PI-02 | Docker and application inventory | Reviewed service list and image inventory | **Passed — 30 December 2026 for the five-container baseline** |
| PI-03 | Private management access | Tailscale subnet route, Split DNS and controlled service-access test | **Passed — 26 September 2026 for the tested iPhone → Pi/service path** |
| PI-04 | Monitoring | Defined checks and a controlled alert test | Pending current verification |
| PI-05 | Backup scheduling | Reviewed unit definitions and actual execution history | **Passed — 9 September 2026** |
| PI-06 | Retention | Dry-run and approved retention outcome | **Passed — 9 September 2026; no deletions** |
| PI-07 | Repository integrity | Actual repository-check result | Pending first verified run |
| PI-08 | Recovery | Isolated restore and checksum comparison | **Passed — 9 September 2026; disposable file** |
| PI-09 | Remote endpoint control | Self-hosted RustDesk server plus endpoint registration | **Historical partial pass — 27 September 2026; server decommissioned 30 December 2026; cross-device control not completed** |
| PI-10 | PKI and device trust | Two-tier CA chain, client certificate validation and mTLS positive/negative test | **Passed — 3 October 2026 for the tested Windows endpoint and private proxy path** |
| PI-11 | Multi-device client trust | Second administrator platform receives a unique client certificate and passes positive/negative mTLS validation | **Passed — 4 October 2026 for the tested macOS endpoint** |
| PI-12 | Selective admin-service mTLS | Portainer protected by mTLS through the reverse proxy while a direct recovery path remains available | **Passed — 4 October 2026** |
| PI-13 | Portainer upgrade | Backup, application/database migration, reverse-proxy recovery, mTLS retest and direct recovery-path validation | **Passed — 4 October 2026; upgraded 2.45.0 → 2.45.1** |
| PI-14 | Controlled decommissioning and capacity optimisation | Before/after resource metrics, dependency migration, backups and integrity comparison | **Closed — 30 December 2026; five retained containers, housekeeping complete and verified backup transfer; full recovery test outstanding** |

The backup, retention and restore results are documented in [Backup and Recovery Validation](../evidence/2026-09-09-raspberry-pi-backup-recovery.md). Historical setup and test notes remain useful context, but they do not replace current validation. Record the date, software version, check performed, expected outcome, actual result and any corrective action for each exercise.

## Backup and recovery approach

Treat backup, retention, repository integrity and restore as separate controls. A successful timer start is not proof that data was backed up; a successful snapshot is not proof that it can be restored; and a repository integrity check is not a substitute for an application-consistent recovery test.

The first recovery exercise used a disposable 36-byte file and an isolated temporary restore directory. The restored file matched the original by SHA-256 and byte-for-byte comparison. No live Docker volumes or application data were overwritten. This establishes recovery of that selected dataset only; application-level recovery remains to be tested.

For subsequent exercises, use disposable files and a separate empty restore directory. Do not restore over live Docker volumes or application data. Confirm the repository and snapshot selection privately, preserve encryption/recovery credentials, compare the restored files with the originals and record the result. Avoid publishing repository URLs, credentials, actual file inventories or backup archives.

Before changing retention, confirm the repository, snapshot scope and policy. Review a dry run first and never copy destructive `forget`, `prune` or deletion commands from a portfolio example into a live service without checking their effects.

## Security and publication boundaries

Keep Tailscale authentication material, private DNS names, home addresses, actual IP ranges, SSH keys, tokens, `.env` files and backup credentials out of Git. Use documentation-only addresses and recreated diagrams. Do not expose Portainer, Uptime Kuma or other management interfaces publicly merely to demonstrate the project. Record only the minimum evidence needed to show the engineering decision and result.

## Remote-access checkpoint — 26 September 2026

The Astra remote-access path is now validated for the tested service portal. The Pi advertises the home LAN through Tailscale subnet routing, the route is approved, and Tailscale Split DNS directs the private home.arpa namespace to AdGuard Home. Nginx Proxy Manager terminates HTTPS using the Astra Root CA and wildcard service certificate. An authorised iPhone successfully loaded the portal over cellular data while Tailscale was enabled.

The exact private DNS names, addresses, certificate material and device identifiers are intentionally excluded from this public repository. Tailscale remains the remote-access boundary; no public port forwarding is required for this path. The travel router is not part of the Tailscale design.

**PI-03 status: Passed for the tested endpoint and service path.**

## PKI and device-trust checkpoint — 3 October 2026

Astra now uses a two-tier internal certificate hierarchy: the Astra Root CA signs the Astra Internal Issuing CA, and the issuing CA is used for endpoint/client certificates. The first Windows test endpoint was issued a client certificate with TLS Web Client Authentication usage and the chain was validated successfully.

Nginx Proxy Manager was configured to validate Astra-issued client certificates on a dedicated private mTLS test proxy. A browser session presenting the device certificate reached the backend successfully. A separate request with automatic client-certificate use disabled was rejected with HTTP 400, providing a negative-control test that confirmed the proxy was enforcing client authentication rather than merely accepting normal HTTPS.

No CA private keys, endpoint private keys, PFX files, passwords, live private addresses or exact internal test hostnames are published here. The next phase is controlled rollout to additional trusted administrator devices followed by selective mTLS protection of sensitive administration services, with recovery access retained.

**PI-10 status: Passed for the tested endpoint and proxy path.**


## PKI and device-trust Phase 2A checkpoint — 4 October 2026

A second trusted administrator platform, macOS, was enrolled with its own Astra client certificate rather than reusing the Windows identity. The MacBook trusts the Astra Root CA at the system level while the device certificate remains a separate client-authentication credential. The positive browser path succeeded when the MacBook certificate was selected, and a no-client-certificate request returned HTTP 400.

Portainer was then selected as the first real administration endpoint to move from test-only mTLS validation to production-like enforcement. Nginx Proxy Manager now requires an Astra-issued client certificate before the protected Portainer hostname is proxied to the application. The Windows administrator endpoint successfully presented its device certificate and reached Portainer, while a request without a client certificate returned HTTP 400.

A direct Portainer management path remains available outside Nginx Proxy Manager. This is intentional: a certificate, reverse-proxy or NPM failure must not remove the recovery route to the container-management plane.

**PI-11 status: Passed for the tested macOS endpoint.**

**PI-12 status: Passed for the protected Portainer path and recovery-route check.**


## Portainer upgrade checkpoint — 4 October 2026

Before upgrading Portainer, the persistent data volume was archived to a separate Astra backup location. The running deployment was inspected so the Docker socket bind, persistent `portainer_data` volume, restart policy and published HTTPS port could be recreated without guessing.

The LTS image was updated from 2.45.0 to 2.45.1. Startup logs showed Portainer backing up its database and completing the internal database migration to 2.45.1 before starting the HTTPS service.

The first post-upgrade reverse-proxy test returned HTTP 502. Direct access to Portainer succeeded, and a request from inside the Nginx Proxy Manager container to the host-published Portainer HTTPS port also succeeded. Inspection of the generated NPM configuration showed that the proxy still depended on the Docker container name as its upstream. Recreating Portainer with a standalone `docker run` changed that Docker network relationship, so NPM could no longer reach the service through the old container-name path.

The proxy upstream was changed to the Pi host's stable management address and published Portainer HTTPS port. Nginx configuration validation passed. The protected administration path again requested an Astra client certificate, a request that deliberately supplied no client certificate received HTTP 400, and the direct Portainer management route remained available for recovery.

This incident reinforced that container-name resolution is a Docker-network dependency rather than a stable service-discovery mechanism unless the participating containers are deliberately attached to the same user-defined network.

**PI-13 status: Passed — Portainer 2.45.1 running, mTLS retained, proxy path restored and recovery access retained.**

## RustDesk checkpoint — 27 September 2026 (historical; retired 30 December 2026)

RustDesk OSS has been deployed on the Pi with separate rendezvous/signalling and relay services. The first Windows endpoint has been configured against the Astra server, the Windows RustDesk service is running, and the client reached the Ready state through Tailscale. A packet capture on the Pi confirmed rendezvous traffic on the private tailnet.

No live Tailscale addresses, RustDesk keys, endpoint IDs or unattended-access credentials are published. The next RustDesk validation step is deliberately paused: configure the MacBook Neo client, validate unattended access and complete a remote-control test from an external network before marking end-to-end endpoint control as passed.

## Next practical exercise

For PKI and device trust, issue unique client certificates to additional trusted administrator devices, validate each against the existing mTLS test path, then selectively protect administration endpoints such as container/reverse-proxy management while preserving a direct recovery route. Separately, complete the current host and container baseline, verify the repository integrity check after its scheduled execution, and plan an isolated application-level recovery exercise. Complete the remaining CHG-001 assurance follow-up: fresh-session Portainer login, DHCP lease renewal, private administration paths including negative-control mTLS, restart validation and notification testing. The RustDesk server has been retired; its former cross-device control test is no longer an active task. Do not mark broader recoverability or post-change checks as passed without actual results.

## References

- [Docker Engine documentation](https://docs.docker.com/engine/)
- [Tailscale documentation](https://tailscale.com/kb/)
- [systemd timers](https://www.freedesktop.org/software/systemd/man/latest/systemd.timer.html)
- [Restic documentation](https://restic.readthedocs.io/)
- [Uptime Kuma](https://github.com/louislam/uptime-kuma)
