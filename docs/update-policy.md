# Update Policy (When MBMU Standards or MCP Servers Change)

**Last Reviewed:** 2026-12-20  
**Owner:** Platform Owner & Skills Maintainers

---

## 1. Ownership Matrix

| Area Changed Upstream | Responsible Owner | Files to Update in `saqifa-skills` |
|---|---|---|
| `docs/standards/rules.md`, `development-handbook.md`, `gis.md`, `security.md`, `testing.md` | Platform Owner & Architecture Leads | `references/mbmu-standards-cheatsheet.md`, `rules/AGENTS.md`, `skills/prepare-pr/scripts/audit-pr.ps1` (if automatable), affected `skills/*/SKILL.md` |
| `src/Web/ClientApp/src/app/layout/css/*`, `src/CitizenSPA/ClientApp/src/assets/{sakifa-style,style-ar,statuses_request}.css`, `docs/standards/development-handbook.md` §8 | UI/UX & Frontend Architecture Leads | `references/saqifa-design-system.md`, `skills/design-ui/SKILL.md`, `skills/prepare-pr/scripts/audit-pr.ps1`, `rules/AGENTS.md` |
| `BusinessShared/Integrations`, `Invoices`, `AmanaServiceRecords`, PDF adapter, Ocelot conventions | Domain Service Leads | `references/mbmu-capabilities-checklist.md` |
| Any of the 5 npm or NuGet MCP servers (tool rename, new version floor, auth/env change) | MCP Maintainers | `references/mcp-tool-map.md`, `COMPATIBILITY.md`, `mcp_config.json`, `mcp-templates/.mcp.*.json`, `.env.example`, `scripts/check-stage-gate.ps1` |
| Stage gate logic, manifest schema, metrics schema, promotion rules | Skills Maintainers | `schemas/*.schema.json`, `templates/*.yaml`, `scripts/validate-*.ps1`, `scripts/check-stage-gate.ps1`, `tests/fixtures/sample-service/` |

---

## 2. Mandatory Update Procedure (Zero-Drift Checklist)

Whenever an upstream MBMU standard or MCP server release changes:

1. **Edit the canonical file(s) ONLY** under `references/`, `schemas/`, `scripts/`, or `skills/*/SKILL.md` (NEVER hand-edit `skills/*/references/*` copies directly).
2. **Update `**Last Reviewed:** YYYY-MM-DD`** at the top of every modified canonical file in `references/`.
3. **Sync self-contained skill copies:**
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\sync-skill-refs.ps1
   ```
4. **Update fixtures & tests** if a new rule, gate, or scanner check was added:
   - Update `tests/fixtures/sample-service/` if a required artifact section or manifest field changed.
   - Add a positive + negative test case in `tests/test-audit-pr.ps1` for any new `audit-pr.ps1` rule.
5. **Run the full local validation suite before opening a PR:**
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\sync-skill-refs.ps1 -Check
   powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\validate-eval-fixture.ps1
   powershell -NoProfile -ExecutionPolicy Bypass -File .\tests\test-audit-pr.ps1
   ```
6. **Bump semantic version** in `.claude-plugin/marketplace.json`, `.claude-plugin/plugin.json`, `plugin.json`, and add a dated entry to `CHANGELOG.md`:
   - **PATCH (`x.y.Z`):** wording clarifications, typo fixes, non-breaking reference syncs.
   - **MINOR (`x.Y.0`):** new checks, new manifest optional fields, new capabilities, non-breaking enhancements.
   - **MAJOR (`X.0.0`):** breaking schema changes, renamed skill/gate contracts, raised minimum MCP server version floors.

---

## 3. Review Cadence

- **Event-driven:** Within **5 business days** of any merged change to `docs/standards/rules.md` or a new major/minor release of the 5 MCP servers.
- **Scheduled quarterly audit:** Review `**Last Reviewed:**` dates on all canonical files under `references/` and re-run `scripts/scan-public-hygiene.ps1` before any visibility or distribution change.
