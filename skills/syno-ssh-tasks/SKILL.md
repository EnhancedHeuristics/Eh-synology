---
name: syno-ssh-tasks
description: Use when authoring, reviewing, or running Synology DSM Task Scheduler scripts or read-only SSH diagnostics using BusyBox ash (POSIX sh), synopkg, smartctl, mdadm, or btrfs tools.
---

# Synology SSH & Task Scheduler Scripts

## Workflow

1. Start from `scripts/_templates/template.sh` and `template.meta.json`.
2. Write strict POSIX `sh` compatible with BusyBox `ash` (no `[[ ]]`, arrays, `source`, or `set -o pipefail`).
3. Exit explicitly (`exit 0` / non-zero) and validate with `shellcheck -s sh`.
4. For SSH key/KEX guidance, use `ssh-keygen -t ecdsa -b 521` (`ecdsa-sha2-nistp521` / `ecdsa-sha2-nistp384`) and prioritize `mlkem768x25519-sha256` -> `sntrup761x25519-sha512` -> `ecdh-sha2-nistp521` -> `ecdh-sha2-nistp384` (accounting for pre-9.9 DSM `sshd` builds).
5. Regenerate `docs/CATALOG.md` with `tools/build_catalog.py` after adding or changing scripts.

## References

- [SSH & Task Scheduler Guide](../../knowledge/ssh-and-task-scheduler.md)
- [Authoring Scripts Guide](../../docs/authoring-scripts.md)
- [SSH Diagnostics Snippet](../../scripts/snippets/ssh_diagnostics.sh)
