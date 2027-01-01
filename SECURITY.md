# Security Policy

## Reporting a Vulnerability

Please **do not** report security vulnerabilities through public GitHub issues, discussions, or pull requests.

1. **Primary Channel — GitHub Private Vulnerability Reporting:**
   Open the **Security** tab on `EnhancedHeuristics/Eh-synology` and select **Report a vulnerability** to submit a private advisory directly to maintainers.
2. **Secondary Channel — Email:**
   If Private Vulnerability Reporting is unavailable, email **security@enhancedheuristics.ca** with:
   - Affected file, script, or commit SHA (64-character SHA-256)
   - Clear description of the issue and potential impact
   - Minimal steps or synthetic/mock reproduction (`scripts/syno_mock_server.py`) — never include live credentials, `_sid`, `SynoToken`, OTP codes, `.dss` backups, or NAS serial numbers
3. **Direct Messaging:**
   Message **+1 (437) 332-1211** via **Signal** or **Telegram**.

## Security Boundaries & Response Expectations

- **Read-only by default:** `SynologyClient` enforces an explicit `(api, method)` allowlist; CLI mutations require `--allow-writes`, and MCP writes require dual-lock (`SYNO_MCP_ALLOW_WRITES=1` + `confirm_write: true`).
- **TLS & credential hygiene:** Certificate verification is enabled by default (`SYNO_CA_BUNDLE` preferred over `--insecure-local`), `_sid` is never passed over `GET`, and secrets are redacted in logs and errors.
- **Acknowledgement target:** Within **72 hours**.
- **Provenance:** This repository uses 64-character SHA-256 Git object IDs (`Git 2.41+`).
