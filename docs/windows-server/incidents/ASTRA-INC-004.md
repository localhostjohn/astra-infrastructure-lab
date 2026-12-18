# ASTRA-INC-004 — Transient Hyper-V console connectivity
**16 December 2026 | Recovered; root cause unknown.**
VMConnect failed temporarily during post-update restarts. After September CU the VM reported Running and heartbeat OK; console access recovered. After December CU the VM reported Running / Operating normally, but heartbeat temporarily reported No Contact. Guest subsequently displayed Working on updates and returned to administrative desktop. Build 20348.6019, installed KB and cleared reboot flag verified. No forced reset performed.

Distinguish hypervisor state from guest health; host VM uptime is not guest boot time. Inspect integration services and guest connectivity; use basic console mode if appropriate. Do not force power-off solely because VMConnect fails during servicing. Exact console failure mechanism remains unconfirmed.
