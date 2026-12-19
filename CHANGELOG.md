# Changelog

All notable changes to `saqifa-skills` are documented in this file.
This project follows [Semantic Versioning](https://semver.org/) and [Keep a Changelog](https://keepachangelog.com/).

---

## [1.2.0] - 2026-12-19

### Added
- **Structured Delivery State (`service-manifest.yaml`):** Added JSON Schema (`schemas/service-manifest.schema.json`), blank template (`templates/service-manifest.yaml`), pure-PowerShell zero-dependency YAML subset parser (`scripts/lib/YamlLite.psm1`), and schema validator (`scripts/validate-manifest.ps1`). Unknown values stay explicitly `null`.
- **Deterministic Stage Gates (`scripts/check-stage-gate.ps1`):** Enforces prerequisite artifacts, required sections, `phase0.status == "LOCKED"` with zero open blocking questions, environment safety confirmations, and MCP version gates before any downstream stage may start (exit code `2` on block).
- **Automated PR Audit Test Suite (`tests/test-audit-pr.ps1`):** Verifies clean feature branch diffs pass (`READY_FOR_PR`, exit `0`), 10 seeded MBMU violations fail (`ACTION_REQUIRED`, exit `1`), protected branches fail, and pending Source-of-Truth promotions fail.
- **Behavior Eval Fixture (`tests/fixtures/sample-service/` + `scripts/validate-eval-fixture.ps1`):** Complete end-to-end `PermitRenewal` scenario (inputs + expected stage outputs `01`..`11` + manifest + metrics) with positive and negative deterministic gate evals wired into CI.
- **Source-of-Truth Promotion Rules (`docs/promotion-rules.md`):** Explicit table of tracked promotion targets, gates, and required approvers enforced in `start-service`, `grill-srs`, `handoff-and-guides`, `prepare-pr`, and `audit-pr.ps1 -WorkDir`.
- **Environment Safety Hard Stops & Version Gates:** Non-DEV or `read-write` outside DEV triggers a hard stop requiring recorded human confirmation; Keycloak `< 21.0`, Camunda `< 7.15`, and ArcGIS `< 10.6` trigger `VERSION_BLOCKED` and block dependent stages. Documented per-environment credential separation in `.env.example` and `README.md`.
- **Failure, Resume & Checked-vs-Assumed Rules (`references/failure-and-resume-rules.md`):** Standardized mid-stage MCP failure handling, idempotent stage re-runs (never duplicating `Q-xxx` / `D-xxx`), and mandatory `## Checked vs Assumed` tables in every artifact.
- **Per-Run Measurement (`schemas/run-metrics.schema.json`, `templates/run-metrics.yaml`, `scripts/validate-metrics.ps1`):** Records stage durations, re-runs, questions opened/closed by owner, and pre-PR audit findings without secrets.
- **Public-Repo Hygiene Scanner & Report (`scripts/scan-public-hygiene.ps1`, `docs/public-repo-hygiene-report.md`):** Report-only inventory of internal details with exact `file:line` locations and proposed generic replacements.
- **Product Maturity Docs:** Added `CHANGELOG.md`, `COMPATIBILITY.md`, `docs/worked-example.md`, and `docs/update-policy.md`.

### Changed
- Added `Last Reviewed`, `Owner`, and `Update Trigger` metadata headers to all canonical files in `references/` and enforced them in `scripts/sync-skill-refs.ps1 -Check`.
- Expanded `.github/workflows/validate.yml` to run schema checks, reference drift checks, behavior evals, negative gate tests, `test-audit-pr.ps1`, and pure-ASCII PowerShell checks on every push and PR.

---

## [1.1.0] - 2026-12-19

### Added
- `/saqifa-skills:implement-phase` skill for gated phase-by-phase execution with build/test proof.
- `/saqifa-skills:enhance-service` skill for daily changes and bug fixes on existing services.
- Deterministic PR diff scanner `skills/prepare-pr/scripts/audit-pr.ps1`.
- Domain capabilities checklist (`references/mbmu-capabilities-checklist.md`) covering PDF reports, payments, external integrations, and `AmanaServiceRecords`.
- Always-on plugin guardrails (`rules/AGENTS.md`) for Antigravity.
- Self-contained `skills/<name>/references/` copies + `scripts/sync-skill-refs.ps1` for full `npx skills add` portability.
- GitHub Actions validation workflow (`.github/workflows/validate.yml`).

### Fixed
- Added `elasticsearch_server_info` alongside `elasticsearch_connection` in `start-service`.
- Fixed Windows PowerShell 5.1 pure-ASCII parsing and safe git stderr handling in `audit-pr.ps1`.

---

## [1.0.0] - 2026-12-19

### Added
- Initial release of `saqifa-skills` plugin with 10 chained skills (`start-service` through `prepare-pr`), Claude Code marketplace/plugin manifests, Antigravity plugin manifests, `.mcp.npm.json` / `.mcp.nuget.json` templates, and `scripts/install-local.ps1`.
