# 30 December 2026 — PowerShell infrastructure console

**Status:** v1.1 interactive console demonstrated; v1.2 configured with Hyper-V authorisation and network-diagnostic validation outstanding. Personal lab only.

## Objective

Reduce routine administrative friction without adding another application or storing service credentials in scripts. Use the existing Windows PowerShell profile, OpenSSH client, SSH agent and private network access to launch familiar administrative tasks from one consistent command menu.

## Implementation

- Created a dedicated Ed25519 SSH key protected by a passphrase, registered its public key on the Pi and loaded the private key into the Windows SSH agent. Tested key-based login and a saved host alias. An initial wrong account-name attempt and a configuration named `config.txt` were diagnosed and corrected; the actual OpenSSH configuration filename has no extension.
- Added PowerShell profile functions for interactive SSH, a read-only remote health check, private service interfaces and the public engineering repository. The profile is loaded with `. $PROFILE`; the profile is backed up before changes.
- Corrected an accidental trailing character in the profile that produced a command-not-found error. Reload and remote health check then succeeded.
- Added a numbered interactive menu in v1.1 with a return-to-menu loop and independent named functions. The menu was shown working; selection of the health check was reported successful.
- Added v1.2 functions and menu entries for Hyper-V inventory and read-only connectivity/DNS/Tailscale diagnostics. The first Hyper-V query failed with an authorisation error rather than an absent command. The operator added the intended Windows lab account to the local Hyper-V Administrators group and verified membership. A fresh Windows security token and successful inventory test are still required.

## Command catalogue

The names below are local function names, not live endpoint identifiers. Actual destination addresses, account names and credentials are excluded from this public repository.

| Command | Function | Evidence |
| --- | --- | --- |
| `astra` | Numbered console / menu | v1.1 screen observed; v1.2 options configured |
| `pi` | Open private SSH session using saved host alias | SSH alias login demonstrated |
| `astra-health` | Remote memory, disk and Docker inventory | Successful terminal output captured |
| `astra-home`, `astra-portainer`, `astra-dns`, `astra-uptime` | Open existing private administration interfaces | Functions configured; service access was validated during CHG-001, individual shortcut launches not all independently captured |
| `astra-docs` | Open GitHub documentation | Function configured |
| `astra-lab` | Read-only Hyper-V VM inventory | Initial access denied; local group membership confirmed, retest pending |
| `astra-net` | TCP connectivity, DNS lookup, Tailscale status | Configured; execution and results pending |

Illustrative patterns, not production configuration:

```powershell
function Get-LabPiHealth {
    # Replace lab-pi with a locally configured SSH alias.
    ssh lab-pi 'free -h; df -h /; docker ps'
}
function Get-LabVmInventory {
    Get-VM -ErrorAction Stop |
        Format-Table Name, State, CPUUsage, MemoryAssigned, Uptime -AutoSize
}
```

An SSH host alias should reference a verified private destination, the correct remote username and a local identity file. Verify the host key; retain the private key and its passphrase outside Git. Do not store plaintext passwords or disable host-key verification.

## Measured validation

A remote health check initiated from Windows PowerShell reported 4.0 GiB total RAM, 1.0 GiB used, 2.9 GiB available, 96 MiB swap used, 16 GB available root filesystem space and five running Docker containers. This was a point-in-time measurement subsequent to [CHG-001](2026-12-30-pi-service-decommissioning.md), not a performance benchmark.

## Permission and security boundary

The local Hyper-V Administrators group is a host-level virtualisation management role, not a read-only inventory role, and it is distinct from AD DS delegated administration in the lab domain. The group grants significant management privileges. Use only an authorised personal lab account; avoid granting the broader local Administrators role merely to retrieve inventory. If that entitlement is not needed, remove the relevant membership using an authorised administrative session and refresh the user's security token. Verify that revocation takes effect before claiming a negative-access test.

No private keys, account identifiers, live internal addresses, passwords, raw terminal output or PowerShell profile containing live destinations are published.

## Remaining checks

1. Sign out and sign back in, then execute the v1.2 Hyper-V inventory from a normal PowerShell session; record pass/fail.
2. Execute network diagnostics and record DNS/TCP/Tailscale results with appropriate scope; the LAN DNS test requires a reachable private resolver.
3. Check SSH agent behaviour after a Windows restart and preserve recovery access.
4. Consider future Azure, Mac and development shortcuts only when they serve an actual requirement. AZ-104 remains the primary development priority.

## Reflection

The console reduces repeated command entry with reusable functions and an existing platform rather than introducing another service to maintain. The permission failure was also a practical example of separating tooling availability from authorisation and using a scoped host administrative role. It does not demonstrate enterprise-wide RBAC design or a completed Hyper-V authorisation test until the post-sign-in result is recorded.
