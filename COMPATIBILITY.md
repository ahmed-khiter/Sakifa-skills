# Compatibility Matrix (`saqifa-skills` v1.3.0)

**Last Reviewed:** 2026-12-20  
**Owner:** Platform Engineering / Skills Maintainers

---

## 1. AI Coding Agents & Installers

| Agent / Tool | Supported Method | Slash Command / Invocation | Notes |
|---|---|---|---|
| **Claude Code** | Plugin Marketplace (`/plugin marketplace add ahmed-khiter/Sakifa-skills` + `/plugin install saqifa-skills@saqifa-skills`) | `/saqifa-skills:<skill>` | Full support for all 13 skills, templates, and `.mcp.json` |
| **Antigravity** | Local plugin (`scripts/install-local.ps1 -Target antigravity`) or workspace `.agents/plugins/saqifa-skills` | Skill name + always-on `rules/AGENTS.md` | Reads `plugin.json`, `mcp_config.json`, `rules/AGENTS.md`, and `skills/` |
| **Cursor / Codex / Windsurf / Multi-Agent** | `npx skills add ahmed-khiter/Sakifa-skills` | Skill name (`start-service`, `grill-srs`, ...) | Every skill carries self-contained `skills/<name>/references/` (zero broken relative links) |

---

## 2. Runtime Toolchains (Local Scripts & CI)

| Runtime | Minimum Supported | Tested Version | Required For |
|---|---|---|---|
| **PowerShell** | Windows PowerShell `5.1` OR PowerShell `7.2+` (`pwsh`) | `5.1` (Windows) & `7.4` (Ubuntu CI) | `audit-pr.ps1`, `check-stage-gate.ps1`, `validate-manifest.ps1`, `validate-metrics.ps1`, `validate-eval-fixture.ps1`, `sync-skill-refs.ps1`, `install-local.ps1` |
| **Git** | `2.30+` | `2.47+` | `audit-pr.ps1`, `test-audit-pr.ps1`, branch hygiene |
| **Node.js** *(npm MCP variant)* | `20.0+` | `24.24.0 LTS` | Running the 5 npm MCP packages via `npx -y` |
| **.NET SDK** *(NuGet MCP variant)* | `.NET 10.0+` | `10.0` / `11.0` | Running the 5 NuGet MCP tools via `dnx --yes` or `dotnet tool` |

---

## 3. MCP Servers & Target Platform Version Gates

Skills enforce strict version gates during `/saqifa-skills:start-service` and in `scripts/check-stage-gate.ps1`. If a target system reports a version below the minimum below, that system is marked **`VERSION_BLOCKED` / `NOT CHECKED`** with the exact detected version, and dependent design/write stages are blocked until resolved.

| Domain | npm Package (`npx -y`) | NuGet Package (`dnx --yes`) | Target Server Min Version | Write Policy |
|---|---|---|---|---|
| **Camunda Workflow** | `@ahmed-khiter/camunda-workflow-mcp` (`>= 1.0.0`) | `GenericMcp.Camunda` (`>= 1.0.0`) | Camunda **`7.15+`** (or **`8.5+`**; MBMU targets `7.x`) | `read-only` default; guarded `preview -> confirm -> execute` on DEV only |
| **Keycloak IAM** | `@ahmed-khiter/keycloak-iam-mcp` (`>= 1.0.0`) | `GenericMcp.Keycloak` (`>= 1.0.0`) | Keycloak **`21.0+`** *(lower versions blocked)* | `read-only` default; guarded `preview -> confirm -> execute` on DEV only |
| **ArcGIS Server** | `arcgis-server-mcp` (`>= 1.0.0`) | `GenericMcp.ArcGis` (`>= 1.0.0`) | ArcGIS Server REST **`10.6+`** | Strictly read-only |
| **SQL Server** | `sqlserver-readonly-mcp` (`>= 1.0.0`) | `GenericMcp.SqlServer` (`>= 1.0.0`) | SQL Server **`2016+`** (`13.0+`) | Strictly read-only (AST/lexer-validated `SELECT` in rolled-back `READ UNCOMMITTED` tx) |
| **Elasticsearch** | `elasticsearch-logs-mcp` (`>= 1.0.0`) | `GenericMcp.Elasticsearch` (`>= 1.0.0`) | Elasticsearch **`7.0+`** / **`8.x`** | Strictly read-only (allowlisted targets, bounded UTC window, redaction) |
