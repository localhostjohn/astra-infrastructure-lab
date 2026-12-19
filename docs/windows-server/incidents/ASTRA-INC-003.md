# ASTRA-INC-003 — Wrong execution environment
**16 December 2026 | Resolved.**
A guest rename command was accidentally executed on the physical host. The pending host rename was detected before intended guest configuration continued. Attempting to rename directly back to the active name was rejected. Supported rename/restart recovery restored the intended host identity; active and pending hostname registry values were verified consistent. Hyper-V VM and NAT persisted. No employer infrastructure involved.

Corrective control: distinguish host and guest shells explicitly; positively verify expected hostname, OS build/product type, manufacturer and model before guest state changes, and stop on mismatch. Verify host identity and target VM state before export. Use self-contained scripts, fail closed, and never publish actual host identifiers or passwords. The guarded guest rename subsequently succeeded.
