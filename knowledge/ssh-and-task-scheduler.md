# SSH & Task Scheduler (BusyBox `ash`)

Synology DSM's default `/bin/sh` is **BusyBox `ash`**, not GNU Bash. Always write scripts with `#!/bin/sh`, test with `shellcheck -s sh`, and avoid Bashisms:

- No `[[ ... ]]` (use `[ ... ]`)
- No Bash arrays (`arr=(...)`)
- No `source file` (use `. file`)
- No `set -o pipefail` (use `set -eu`)
- Quote all variable expansions and check command availability with `command -v <tool> >/dev/null 2>&1`

## Useful Read-Only DSM CLI Commands

- `cat /etc.defaults/VERSION` — DSM version & build metadata
- `cat /proc/mdstat` — software RAID status
- `smartctl -H /dev/sata1` — drive SMART health (may require `root`)
- `synopkg status <PkgId>` — Package Center package status
- `docker ps -a` — Container Manager status (when installed; may require `root`)
- `ss -tln` / `netstat -tln` — listening TCP sockets
- `sshd -T` — effective OpenSSH daemon configuration (including `KexAlgorithms` and `HostKey`; requires `root`)
- `ssh -Q kex` — KEX algorithms supported by the installed OpenSSH binary

## OpenSSH PQC & `>= P-384` Keygen Standard

Per the Dec 30, 2026 USG/NIST post-quantum transition baseline, `Ed25519` (`id_ed25519`), `ECDSA P-256`, and standalone classical `X25519` (`curve25519-sha256`) are deprecated for new keys and preferred KEX:

- **Operator & Host Keys (`ecdsa-sha2-nistp521` / `ecdsa-sha2-nistp384`)**:
  - Generate operator SSH keys with `P-521` (or `P-384`):
    ```sh
    ssh-keygen -t ecdsa -b 521 -f ~/.ssh/id_ecdsa_p521 -C "operator@workstation"
    ```
  - For DSM host keys, inspect `/etc/ssh/ssh_host_*_key.pub` types (with `ssh-keygen -l -f` or `sshd -T | grep -i hostkey`) and prefer `ecdsa-sha2-nistp521` / `ecdsa-sha2-nistp384` (`ssh-keygen -t ecdsa -b 521`) over `Ed25519` or `P-256`.
- **OpenSSH Key Exchange Priority (OpenSSH 9.9+ Clients & Hardened Hosts)**:
  - Prioritize FIPS 203 hybrid `mlkem768x25519-sha256` first, with `sntrup761x25519-sha512` (or `sntrup761x25519-sha512@openssh.com` on OpenSSH 8.5–9.8), `ecdh-sha2-nistp521`, and `ecdh-sha2-nistp384` as fallbacks, dropping standalone `curve25519-sha256` and `ecdh-sha2-nistp256` where supported:
    ```sshconfig
    Host nas-synology
      IdentityFile ~/.ssh/id_ecdsa_p521
      KexAlgorithms mlkem768x25519-sha256,sntrup761x25519-sha512,ecdh-sha2-nistp521,ecdh-sha2-nistp384
      HostKeyAlgorithms ecdsa-sha2-nistp521,ecdsa-sha2-nistp384,rsa-sha2-512,rsa-sha2-256
      PubkeyAcceptedAlgorithms ecdsa-sha2-nistp521,ecdsa-sha2-nistp384,rsa-sha2-512,rsa-sha2-256
    ```
- **Synology DSM OpenSSH & BusyBox Realities**:
  - DSM 7.x ships vendor-maintained OpenSSH builds (commonly OpenSSH 8.2p1 on DSM 7.1–7.3) alongside BusyBox `ash` and custom PAM integration. Pre-9.9 `sshd` binaries do **not** recognize `mlkem768x25519-sha256` or `sntrup761x25519-sha512`; putting unsupported algorithms in `/etc/ssh/sshd_config` causes `sshd -t` and daemon startup to fail.
  - Always probe `ssh -Q kex` on the NAS first: on DSM builds without PQC KEX support, configure `ecdh-sha2-nistp521,ecdh-sha2-nistp384` as the acceptable `>= P-384` classical interim bridge, test with `sshd -t`, and re-verify after DSM updates or toggling SSH in **Control Panel > Terminal & SNMP** (which can rewrite `/etc/ssh/sshd_config`).
  - Use `scripts/dsm/security/check_dsm_exposure.sh` for non-destructive read-only inspection of listening TCP sockets, `PermitRootLogin`, `KexAlgorithms`, and `HostKey` posture.

## Task Scheduler Notes

- Prefer dedicated scripts under `scripts/dsm/` paired with `.meta.json`.
- Enable "Send run details only when the script terminates abnormally" and exit explicitly (`exit 0` vs non-zero).
- Never print secrets in Task Scheduler scripts; `SYNO.Core.TaskScheduler.get_output` can return script stdout/stderr into API responses, logs, or LLM context.
