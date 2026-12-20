---
name: enhance-service
description: Safely modify, enhance, or fix a bug in an EXISTING MBMU / Saqifa service (daily developer workflow). Reads the service guide (AGENTS.md), Saqifa UI Design System reference, and bug register, verifies current DEV state across the 5 MCPs, writes characterization tests first, applies the smallest clean full-stack change without breaking existing contracts or portal design standards, and hands off to verify-and-debug and prepare-pr. Use for any change, new feature, UI update, or bug fix on an existing Saqifa service.
---

# Enhance Service — Daily Workflow for Existing Services & Bug Fixes

Use this skill for **day-to-day tickets on an existing MBMU / Saqifa service** (adding a field/decision/screen, updating UI/GIS/BPMN/permissions, or fixing a production bug) without running the full greenfield 12-step pipeline.

Read first:
- `docs/standards/rules.md` (mandatory!)
- `docs/services/<ServiceName>/AGENTS.md` (if present — if missing, state clearly that no service guide exists and carry on)
  - **Special Authority Rule:** If the service is `ShopSigns`, its **User Stories V0.4** override code, older docs, and earlier answers — read `docs/services/ShopSigns/AGENTS.md` section "Requirements authority" FIRST.
- If fixing a registered production bug: `docs/production-bugs/services/<ServiceName>.md` and `docs/production-bugs/bug-fixing-agent-prompt.md`
- `references/mcp-tool-map.md`, `references/mbmu-standards-cheatsheet.md`, `references/mbmu-capabilities-checklist.md`, `references/saqifa-design-system.md`, and `references/failure-and-resume-rules.md`

> **New Screen or Major UI Redesign?** If this enhancement adds a new portal screen, wizard step, or redesigns existing Employee/Citizen UI, run **`/saqifa-skills:design-ui`** (standalone mode) first to lock the Saqifa layout, tokens, shared components, and portal trap guards before coding.

---

## Step 1: Scope & Live DEV Baseline (Before Touching Any Code)

1. **Clarify the ticket** (ask sharp clarifying questions one at a time ONLY if requirements are genuinely ambiguous — never invent business rules):
   - Service name, Work Item ID (or Bug Register code e.g. `RID-014`), exact expected behavior vs. current behavior.
   - Affected layers: Data, Business/DTOs, API, Camunda BPMN, Keycloak IAM, GIS, Ocelot Gateway, Employee Portal, CitizenSPA, PDF/Payments/Integrations.
2. **Verify branch hygiene:** Must be on a feature/fix branch (`feature/<Service>/<WorkItemId>-<description>` or fix branch from `origin/production` per bug-fixing flow — never commit directly on `production` or `StageNew`).
3. **Probe Live DEV via the 5 MCPs (Read-Only):**
   - **Camunda:** Check deployed process version & task IDs (`camunda_get_process_definition` / `camunda_get_definition`) so code doesn't drift from the live BPMN.
   - **SQL Server:** Check live table columns/indexes/procedures (`sql_describe_table` / `sql_describe`, `sql_schema_drift`) before altering EF models or queries.
   - **Keycloak:** Check existing `/Services/{service}` groups & attributes (`keycloak_get_group`) before adding/changing `[GroupAuthorize]` constants.
   - **ArcGIS / GIS:** Check live layer fields & coded domains (`arcgis_layer_info` / `gis_layer_info`, `arcgis_list_domains`) before touching GIS queries/edits.
   - **Elasticsearch:** If fixing a live bug/exception, trace a failing `businessKey` (`elasticsearch_search_logs` / `elasticsearch_search_request`) to confirm the exact failing line.
   - Record unavailable MCPs as `NOT CHECKED` and continue.

---

## Step 2: Safety Net First (Characterization Tests)

Before changing or refactoring an existing flow:
1. Check existing tests in `tests/Services/<ServiceName>.Tests`.
2. Write or extend focused **characterization / reproduction tests**:
   - For a **bug fix**: write a failing test that reproduces the exact defect first.
   - For a **feature change / refactor**: pin current behavior before modifying shared methods.
   - **Never mix a refactor with a behavior change in the same PR.**

---

## Step 3: Implement the Smallest Clean Full-Stack Change

Apply the change across EVERY affected layer (`rules.md` §6 Full-Stack Completeness):
- Favor the **smallest, most readable diff**; do NOT reformat untouched lines in old files.
- Never rename preserved legacy names (`CustomAPIResponseGenaric<T>`, `RequsterFile`, `ServerConfiguations`, `ArchivesDocsAndDesgin`).
- Respect all Human-Approval Gates (`ocelot.json`, `SharedConfig/*`, `MDMBU.Tests.sln`, BPMN deploy, shared public APIs).
- If fixing a registered production bug (`docs/production-bugs/`):
  - Add `// FIX(<BUG-CODE>)` comment on the fix line(s) and include `Register: <BUG-CODE>` in the commit message (do NOT edit the register itself from a developer fix branch).
- Enforce all MBMU guardrails (no `ex.Message` leaks, Arabic user messages, guarded `Up` + commented `Down` migration if DB changes, `CreateExecutionStrategy()` DB-before-remote transactions, `returnTrueCurves: false`, `DISTRICT_ID`, `[AutomaticRetry(Attempts = 0)]` on interface).
- **UI & Saqifa Design System Compliance (`references/saqifa-design-system.md`):** Whenever touching `src/Web/ClientApp` or `src/CitizenSPA`:
  - Use canonical Saqifa palette (`#007167`/`#1F514D`/`#00958A`), `TheSansArabPlain` font (zero Google Fonts), `.btn-alpha`/`.btn-beta`/`.btn-prev`, `.requestStatus_*` pills, and `<span dir="ltr" style="unicode-bidi: isolate;">` for business keys/dates.
  - **Employee Portal:** Reuse shared primitives (`app-request-summary`, `app-amana-simple-stepper`, `app-task-decision`, `app-attachments-group`, `map-calcite`), use `text-start`/`text-end` (NEVER inverted `.text-left`/`.text-right`), NEVER add `ngb-pagination`.
  - **Citizen Portal:** Route calls through MVC BFF controllers only; NEVER use `.card-body` (339px global height trap!) or bare `.success`/`.danger`/`.new`/`.finished`/`.alert` (use `.white-container`/`.card-box` and `.tone-*`); use `.scss` for nested CSS; verify WCAG 2.2 AA labels/ARIA/breakpoints.

---

## Step 4: Verify Build, Tests & Save Mini Change Brief

1. Run `dotnet build` and `dotnet test` (and Angular build/typecheck if frontend changed).
2. Save a concise change summary in `.saqifa-work/<service-slug>/enhance-<work-item-or-slug>.md` (timestamp in GMT+3, layers changed, files modified & why, live DEV MCP checks, test proof, risks/manual checks, and mandatory `## Checked vs Assumed` table).
3. If you learned a new service-specific invariant worth keeping, note the exact lines to add to `docs/services/<ServiceName>/AGENTS.md`.

---

## Output Format to Developer

Present:
1. **Executive Summary:** root cause / scope, layers touched, files changed (with why), and build/test pass proof.
2. **Manual Verification Checklist:** migrations, gateway, Camunda, Keycloak, or GIS items to verify on DEV.
3. The explicit **Next Skill Handoff** block below.

---

## Next Skill Handoff

End your response with:

> ### Next Step
> - Need to test or trace the updated flow live on DEV? Run **`/saqifa-skills:verify-and-debug`**.
> - Ready to audit your diff and open a Pull Request? Run **`/saqifa-skills:prepare-pr`** next to run the automated `audit-pr.ps1` scanner and generate a ready-to-paste PR description.
