# Multi-Frontier Public-Readiness Audit — `Eh-synology`

| Field | Value |
| :--- | :--- |
| **Repository** | `EnhancedHeuristics/Eh-synology` (+ `Eh-synology.wiki`) |
| **Visibility** | Public (`MIT` License) |
| **Audit & Remediation Date** | `2027-01-01` |
| **Baseline SHA-256 OID** | `a0194f116798e1abf4f1a10dec79b66bb3bd75386c5949cd25b8333c85323056` (wiki: `3fa311477788d6f0be2280b509bbc272210fc49874c551b167953a5368199d46`) |
| **Git Object Format** | `sha256` (64-character OIDs, `core.autocrlf = false`) |
| **Participating Audit Streams** | `stream-carbon` (Security/CI/Crypto), `stream-neon` (Architecture/Tests/Validators), `stream-hydrogen` (Visibility/Docs/Wiki/Branding), `stream-helium` (Hygiene/Legal/Licensing) |

---

## 1. Per-Model Findings & Disposition

### 1.1 `stream-carbon` (Security, Hardening, Org Segregation, CI/Workflow & Crypto)

| ID | Sev | Citation | Finding Summary | Status | Resolution / Rationale |
| :--- | :---: | :--- | :--- | :---: | :--- |
| `CARBON-SYNO-01` | P1 | `SECURITY.md` (repo root) | Missing repository-root `SECURITY.md` disclosure policy. | **FIXED** | Added `SECURITY.md` matching `.github/SECURITY.md` (`security@enhancedheuristics.ca`, GitHub PVR, read-only `(api, method)` & TLS boundaries) and enforced its presence in `tools/validate_repo.py`. |
| `CARBON-SYNO-02` | P2 | `src/syno/client.py:224-236`, `scripts/snippets/powershell.ps1:44-49` | `SynologyClient._build_ssl_context` omitted `ctx.minimum_version = ssl.TLSVersion.TLSv1_2`; PowerShell snippet omitted `Tls13`. | **FIXED** | Set `ctx.minimum_version = ssl.TLSVersion.TLSv1_2` across all 3 SSLContext branches in `src/syno/client.py`, and bitwise-OR'd `Tls13` (when defined) in `scripts/snippets/powershell.ps1`. |
| `CARBON-SYNO-03` | P2 | `.github/workflows/ci.yml:41`, `tools/validate_repo.py`, `wikis/Eh-synology.wiki/_Footer.md:1` | `ci.yml` omitted `python -O`; `validate_repo.py` omitted cross-org & protected-title checks; wiki footer showed `titanhold.ca`. | **FIXED / DEFERRED (ruff)** | Added `python -O -m unittest` to `ci.yml`, added `TITANHOLD_RE` & `PROTECTED_TITLE_RE` checks to `tools/validate_repo.py`, and fixed `wikis/Eh-synology.wiki/_Footer.md:1` to `enhancedheuristics.ca`. `ruff check` deferred until added to org `python-ci` template. |

### 1.2 `stream-neon` (Architecture, Code Quality, Tests, Validators & Cross-Repo Contracts)

| ID | Sev | Citation | Finding Summary | Status | Resolution / Rationale |
| :--- | :---: | :--- | :--- | :---: | :--- |
| `NEON-SYNO-01` | P2 | `.agents/skills/eh-ops/SKILL.md` (workspace root) | Workspace runbook referenced `scripts/validate_repo.py` instead of `tools/validate_repo.py`. | **DEFERRED** | Tracked at workspace level (`.agents/skills/eh-ops/SKILL.md` is outside `Eh-synology` repository ownership). |
| `NEON-SYNO-02` | P3 | `tests/test_repo_structure.py`, `tests/test_security_regressions.py` | 2 POSIX `sh` unit tests skip on Windows and rely on `ubuntu-latest` CI. | **VERIFIED CLEAN** | Both `ubuntu-latest` (`test-unix`) and `windows-latest` (`test-windows-ps51`) jobs are active in `.github/workflows/ci.yml`. |

### 1.3 `stream-hydrogen` (Public Visibility, Documentation, Onboarding, Branding & Wiki Parity)

| ID | Sev | Citation | Finding Summary | Status | Resolution / Rationale |
| :--- | :---: | :--- | :--- | :---: | :--- |
| `HYDRO-SYNO-01` | P1 | `SECURITY.md` (repo root), `README.md` | Missing root `SECURITY.md` and missing security link in `README.md`. | **FIXED** | Added `SECURITY.md` and `## Security` section in `README.md`. |
| `HYDRO-SYNO-02` | P2 | `README.md:1-89` | Omitted `## License`, `THIRD_PARTY_NOTICES.md` link, and dark/light brand wordmark header. | **FIXED** | Added `<picture>` dark/light wordmark header and `## License` section linking `LICENSE` and `THIRD_PARTY_NOTICES.md`. |
| `HYDRO-SYNO-03` | P2 | `README.md:45-47,85` | Quickstart & plugin install showed only POSIX `sh` / `~/.gemini/...` paths without Windows PowerShell parity. | **FIXED** | Added Windows PowerShell `Copy-Item .env.example .env` and `%USERPROFILE%\.gemini\config\plugins\eh-synology\` instructions. |
| `HYDRO-SYNO-04` | P2 | `wikis/Eh-synology.wiki/Home.md:7`, `_Sidebar.md:16`, `_Footer.md:1` | Broken `#projects` anchor (`enhancedheuristics.ca` uses `#eh-suite`) and stale `[titanhold.ca]` footer text. | **FIXED** | Updated `#projects` -> `#eh-suite` in `Home.md:7` & `_Sidebar.md:16`, and fixed `_Footer.md:1` to `[enhancedheuristics.ca](https://enhancedheuristics.ca)` + `Eh-synology/blob/main/SECURITY.md`. |
| `HYDRO-SYNO-05` | P3 | `CODE_OF_CONDUCT.md` | Missing at repo root. | **DEFERRED** | Covered organization-wide by `.github/CODE_OF_CONDUCT.md`. |

### 1.4 `stream-helium` (File Hygiene, Legal, Attribution & Release Readiness)

| ID | Sev | Citation | Finding Summary | Status | Resolution / Rationale |
| :--- | :---: | :--- | :--- | :---: | :--- |
| `HELIUM-SYNO-01` | P1 | `SECURITY.md` (repo root) | Missing root `SECURITY.md`. | **FIXED** | Added `SECURITY.md`. |
| `HELIUM-SYNO-02` | P2 | `LICENSE:3` | Copyright year read `2026`. | **FIXED** | Updated `LICENSE:3` and `README.md` to `2026-2027 Andrew D. Paolucci / EnhancedHeuristics.ca`. |
| `HELIUM-SYNO-03` | P3 | `THIRD_PARTY_NOTICES.md:1-8` | Brief 8-line notices file. | **VERIFIED CLEAN** | Zero external runtime/bundled dependencies (`uv.lock` resolves 1 package: `eh-synology`); Synology trademark notice and community-observed API policy are explicitly documented. |

---

## 2. Post-Edit Verification Results

Executed on Windows 11 (`PowerShell 5.1`) after code/doc edits:

```text
> & $py tools\validate_repo.py
VALIDATE_REPO_OK (exit 0)

> & $py -O -m unittest discover -s tests -v
Ran 44 tests in 12.741s — OK (skipped=2: POSIX sh required on Windows; verified in ubuntu-latest CI) (exit 0)

> uv lock --check --offline
Resolved 1 package in 0.80ms (exit 0)
```

---

## 3. Public-Visibility Readiness Rubric

| Criterion | Status | Evidence |
| :--- | :---: | :--- |
| Root governance (`README.md`, `LICENSE`, `SECURITY.md`, `CONTRIBUTING.md`, `THIRD_PARTY_NOTICES.md`) | **PASS** | All 5 files present; `SECURITY.md` enforced by `tools/validate_repo.py` |
| TLS `>= 1.2` / `Tls13` & read-only `(api, method)` guard | **PASS** | `src/syno/client.py:224-243`, `scripts/snippets/powershell.ps1:42-56`, `44` tests pass |
| Companion wiki (`Eh-synology.wiki`) parity & zero `TitanHold` leaks | **PASS** | `_Footer.md`, `Home.md`, `_Sidebar.md` updated and committed |
| Org segregation, BOM-free LF & protected-title compliance | **PASS** | Enforced across repo by `tools/validate_repo.py` |
