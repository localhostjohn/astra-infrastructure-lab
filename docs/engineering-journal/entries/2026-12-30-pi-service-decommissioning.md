# CHG-001 — Raspberry Pi service decommissioning and capacity optimisation

**Date:** 30 December 2026  
**Environment:** Personal infrastructure lab; Raspberry Pi 5 (4 GiB RAM), Debian and Docker.  
**Status:** CHG-001 closed for service decommissioning, capacity optimisation, dashboard/stack housekeeping and backup transfer. Internal authentication is confirmed by the operator. Additional assurance checks and full recovery testing remain separate follow-up actions.

## Objective and scope

Reduce unnecessary resource consumption and simplify the always-on network-services node without rebuilding the host. Retain DNS/DHCP, private management connectivity, HTTPS reverse proxying, container administration, a service portal and availability monitoring. Retire workloads that were not actively used: Authentik (server, worker and PostgreSQL), Grafana, Prometheus, Node Exporter, NetAlertX and the two RustDesk server containers. This is a personal-lab change, not a production NHS change.

## Change implementation

1. Established a read-only baseline for running containers, host memory, swap, storage, Compose projects and service-level memory usage.
2. Configured a dedicated passphrase-protected SSH key and a saved Windows SSH host alias. An initial authentication failure was traced to the wrong Linux username; a later alias failure was traced to a configuration file saved with a text extension. Renaming the file and testing key authentication restored convenient private access. No SSH private keys or credentials are published.
3. Inspected persistent mounts and generated NGINX proxy configurations. Authentik forward authentication was still configured on the AdGuard administration proxy, so stopping the identity service at this point would have introduced an avoidable access failure.
4. Re-established AdGuard native administrative access using its documented bcrypt password recovery procedure, with a protected configuration backup and a brief service restart. Verified external DNS resolution and native login.
5. Removed Authentik's forward-authentication configuration from the AdGuard proxy, preserving the SSL settings. Removed the dedicated Authentik proxy host. Verified NGINX syntax, absence of Authentik references in the scanned generated configurations, and successful AdGuard login over HTTPS.
6. Backed up Compose configuration and PostgreSQL using a logical cluster dump; archived Authentik media/templates (empty directories). Stopped Authentik first, then the remaining retired workloads after identifying their dedicated proxy hosts and archiving their persistent data offline. The backups were consolidated, transferred via SSH to the Windows administration device and compared using SHA-256; source and destination hashes matched.
7. Confirmed all nine retired containers were stopped with an unless-stopped policy. Removed those specific containers without force or volume deletion, then selectively removed their images and an old hello-world test container/image. No broad Docker prune was used.

8. Updated the Homepage service configuration, removing retired links and the Prometheus widget while preserving the existing layout category names. Recovered Uptime Kuma access; the dashboard contained no monitors, so five practical checks were created. Initial samples showed all five up: DNS resolution, AdGuard Web, gateway reachability, the HTTPS listener and internet connectivity. No notification delivery or independent out-of-band availability check was validated.
9. Identified a second Authentik dependency inside Portainer: application-level OAuth was still configured despite removal of NGINX forward-auth references. The administrator recovery procedure used the existing Portainer password-reset helper; successful local administrator login was subsequently reported, and a client-certificate selection prompt was observed. The operator later confirmed Portainer was configured for internal authentication, eliminating the configured OAuth dependency. A separate fresh-session login test after switching off OAuth has not been independently evidenced. The operator confirmed the final four managed stacks and five running containers after removing obsolete stack records.

## Measured results

| Metric | Before | After | Improvement |
| --- | ---: | ---: | --- |
| Running Docker containers | 14 | 5 | 9 fewer (~64%) |
| Host RAM used (rounded) | 2.4 GiB | 1.0 GiB | ~58% lower |
| Host RAM available (rounded) | 1.5 GiB | 2.9 GiB | ~1.4 GiB more |
| Swap used | 595 MiB | 154 MiB | ~74% lower |
| Root filesystem utilisation | 71% | 41% | 30 percentage points |
| Available filesystem space (rounded) | 8.1 GB | 17 GB | ~8.9 GB more |
| Docker image footprint | 8.574 GB | 3.618 GB | ~58% lower |

These are point-in-time measurements taken from the lab terminal; memory and filesystem readings are rounded and can fluctuate. The storage result is an observed before/after difference, not a claim that every byte was freed exclusively by container deletion. No additional hardware was purchased.

## Current service inventory

| Service | Role | Observed status after change |
| --- | --- | --- |
| AdGuard Home | DNS and DHCP; native administration | Container running; DNS response and HTTPS login validated during change |
| NGINX Proxy Manager | Private HTTPS reverse proxy | Container running; syntax validation passed |
| Portainer | Docker administration | UI and administrator login restored; four managed stacks and five running containers confirmed; internal authentication confirmed; fresh-session retest outstanding |
| Homepage | Service portal | Container running and healthy; obsolete service links removed |
| Uptime Kuma | Availability monitoring | UI accessible; five configured monitors showed successful initial samples |
| Tailscale (host service) | Private access | Peer connectivity observed after stopping redundant workloads |

## Recovery and residual risk

- Persistent volumes and original bind-mounted data were intentionally retained. No secrets, backup contents, private addresses, environment files, credentials or certificate material are published.
- Private off-device backup copies and matching SHA-256 checksums establish transfer integrity, not full application recoverability. The final consolidated archive was regenerated to include the later Uptime Kuma and Portainer recovery backups and Homepage configuration backup, then copied to Windows. The operator reported matching SHA-256 values on source and destination. A full restoration exercise has not been performed.
- A configuration backup is available for AdGuard, and the former Authentik proxy directives were retained for rollback. Reinstating removed workloads would require restoring or redeploying their saved Compose projects/images and data, and restoring any relevant private proxy configuration.
- Full DHCP lease-renewal testing, negative-control mTLS testing, restart validation, a fresh-session Portainer login after the authentication-mode change and notification delivery remain outstanding. Portainer displayed an available LTS patch update; schedule that independently.
- The existing backup repository integrity and complete application recovery exercises remain separate open workstreams.

## Engineering reflection

The main risk was not container deletion itself but identity dependencies on operational management interfaces. Inspection of NGINX alone did not detect Portainer's application-level OAuth dependency; this is an explicit lesson to include application configuration and break-glass access in future dependency assessments. Dependency inspection changed the implementation order. Establishing a recovery route and validating native authentication before retiring the identity stack reduced that risk. The exercise provides practical evidence of Linux administration, capacity planning, dependency mapping, controlled change, backup handling, SSH authentication, DNS/HTTPS validation and measurable service improvement.
