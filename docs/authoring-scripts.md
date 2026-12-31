# Authoring DSM Task Scheduler & SSH Scripts

1. Copy `scripts/_templates/template.sh` and `scripts/_templates/template.meta.json` to `scripts/dsm/<category>/<snake_name>.sh` and `<snake_name>.meta.json`.
2. Write strict POSIX `sh` compatible with Synology BusyBox `ash`:
   - Start with `#!/bin/sh` and `set -eu`.
   - Avoid `[[ ... ]]`, Bash arrays, `source`, and `set -o pipefail`.
   - Exit explicitly with `exit 0` (success) or non-zero (`exit 1`, `exit 2`, ...).
   - Report unavailable commands/sensors as `UNKNOWN`, never pretending they succeeded cleanly as healthy.
3. Validate locally:
   ```sh
   shellcheck -s sh scripts/dsm/<category>/<snake_name>.sh
   uv run --offline python tools/build_catalog.py
   uv run --offline python tools/validate_repo.py
   ```
4. Paste into **Control Panel > Task Scheduler** (prefer `read_only_user` when root is not required) and verify exit code `0`.

## Running Scripts Over Hardened SSH

When streaming read-only scripts over SSH (for example `ssh user@nas 'sh -s' < scripts/snippets/ssh_diagnostics.sh`):

- **Operator key generation (`>= P-384`)**: Generate operator keys with `ssh-keygen -t ecdsa -b 521` (`ecdsa-sha2-nistp521`, or `-b 384` for `ecdsa-sha2-nistp384`). Do not create new `Ed25519` (`id_ed25519`) or `ECDSA P-256` keys.
- **OpenSSH PQC KEX priority**: On OpenSSH 9.9+ clients, prioritize `mlkem768x25519-sha256`, then `sntrup761x25519-sha512`, `ecdh-sha2-nistp521`, and `ecdh-sha2-nistp384`, dropping standalone `curve25519-sha256` and `ecdh-sha2-nistp256` where the NAS `sshd` supports `>= P-384` or PQC KEX.
- **DSM OpenSSH version reality**: Synology DSM 7.x often ships pre-9.9 vendor OpenSSH builds (e.g., OpenSSH 8.2p1) that lack `mlkem768x25519-sha256` and `sntrup761x25519-sha512`. Always inspect `ssh -Q kex` and `sshd -t` before modifying `/etc/ssh/sshd_config`, and use `ecdh-sha2-nistp521,ecdh-sha2-nistp384` as the classical interim fallback on older DSM releases. See [knowledge/ssh-and-task-scheduler.md](../knowledge/ssh-and-task-scheduler.md).
