# TitanHold Synology DSM Safety Rules

- Prefer official DSM WebAPI endpoints (`SYNO.API.*`, `SYNO.FileStation.*`, etc.) over undocumented internal `SYNO.Core.*`/`SYNO.Storage.*`/`SYNO.Backup.*` APIs, and always verify against `SYNO.API.Info` on the target NAS.
- Because DSM routes reads and writes through `/webapi/entry.cgi`, enforce read-only gating on `(api, method)` pairs — never rely on HTTP method alone.
- Keep `SYNO_MCP_ALLOW_WRITES=0` by default; require explicit user confirmation, target NAS, blast radius, and rollback/backup plan before any mutating API call, package stop/start, share/ACL change, snapshot deletion, container recreation, or destructive CLI command.
- Treat DSM passwords, `_sid`, `SynoToken`, OTP codes, `.dss` backups, SSH keys, and QuickConnect IDs as secrets. Never log, echo, or commit them.
- For SSH keygen and transport guidance, standardize on `>= P-384` operator/host keys (`ssh-keygen -t ecdsa -b 521`, `ecdsa-sha2-nistp521` / `ecdsa-sha2-nistp384`) and prioritize OpenSSH 9.9+ PQC KEX (`mlkem768x25519-sha256`, fallback `sntrup761x25519-sha512`, `ecdh-sha2-nistp521`, `ecdh-sha2-nistp384`), noting pre-9.9 DSM `sshd` limits cleanly (`knowledge/ssh-and-task-scheduler.md`).
- Keep TLS verification enabled by default; prefer `--ca-bundle <pem>` over `--insecure-local` for self-signed NAS certificates.
- Write DSM shell scripts for BusyBox `ash` (`#!/bin/sh`, validated with `shellcheck -s sh`), never assuming Bash is installed or needed.
- Never coerce `UNKNOWN` or unavailable audit checks to `PASS` / `HEALTHY`.
