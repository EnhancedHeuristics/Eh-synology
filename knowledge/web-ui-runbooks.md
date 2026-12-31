# DSM Web UI Runbooks (Manual / High-Impact Tasks)

Tasks best performed directly in the DSM web UI with an operator verifying prompts:

1. **Create a dedicated least-privilege monitoring account**: `Control Panel > User & Group > Create` (avoid sharing personal admin credentials).
2. **Enable 2FA / Passkeys**: `Personal > Security > 2-Factor Authentication` (enforce for administrators under `Control Panel > Security > Account`).
3. **DSM major/minor upgrades**: `Control Panel > Update & Restore > DSM Update` (back up `.dss` config offline and verify Hyper Backup status first).
4. **Immutable snapshots (DSM 7.2+)**: `Snapshot Replication > Snapshots > Settings > Enable immutable snapshots`.
5. **QuickConnect / Tailscale / VPN**: Evaluate exposure carefully; prefer Tailscale/WireGuard VPN or LAN-only firewall profiles over exposing DSM ports publicly.
6. **Auto Block & Firewall**: `Control Panel > Security > Protection` and `Control Panel > Security > Firewall`.
7. **Terminal & SNMP (SSH)**: `Control Panel > Terminal & SNMP > Enable SSH service` — restrict SSH to management LAN/VPN subnets, keep `PermitRootLogin` disabled, prefer `ecdsa-sha2-nistp521` / `ecdsa-sha2-nistp384` (`ssh-keygen -t ecdsa -b 521`) keys and OpenSSH PQC KEX (`mlkem768x25519-sha256` with `sntrup761x25519-sha512` / `>= P-384` fallback where supported), and audit with `scripts/dsm/security/check_dsm_exposure.sh`.
