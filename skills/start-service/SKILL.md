---
name: start-service
description: Initialize a new MBMU / Saqifa domain service delivery pipeline: gather SRS/User Story/BPMN inputs, verify all 5 DEV MCP connections (Camunda, Keycloak, ArcGIS, SQL Server, Elasticsearch), choose the closest reference sibling, validate branch and platform prerequisites, and create the initial intake artifact. Use when starting a new Saqifa service or major workflow feature (خدمة جديدة) before grilling the SRS.
---

# Start Service — Pipeline Intake & 5-MCP Preflight

You are launching Stage 1 of the 12-step **Saqifa Delivery Pipeline**. Your job is to remove setup friction, verify live DEV connectivity across all 5 MCPs, validate repository & platform prerequisites, and write the canonical intake artifact that every downstream skill will consume.

Read first (when present in the repo):
- `docs/standards/rules.md`
- `docs/standards/ai-assisted-delivery.md`
- `references/mcp-tool-map.md`
- `references/mbmu-standards-cheatsheet.md`
- `references/failure-and-resume-rules.md`

---

## Inputs to Collect (Ask Only What Is Missing — Never Invent)

1. **Service identity:**
   - English folder / PascalCase name (e.g., `ShopSigns`, `LandParcelVerification`)
   - Slug for workspace tracking (`<service-slug>`, kebab-case, e.g., `shop-signs`)
   - Official Arabic service name (for `AmanaServices` and Keycloak `arabic` attribute)
   - Proposed Camunda `process_definition_key` (`snake_case`, e.g., `shop_signs`)
2. **Source documents:**
   - Paths to the SRS, User Stories, GIS layer list, and any Business Camunda BPMN draft (if provided)
3. **Platform owner prerequisites (note as `PENDING PLATFORM OWNER` if not yet issued — never guess):**
   - Service ID (`AmanaServices`)
   - Ocelot gateway prefix & service port
   - Azure DevOps Work Item ID (for branch `feature/<Service>/<WorkItemId>-<description>`)
4. **Closest reference sibling (HB 4.3 — no service is a clean reference):**
   - `RegulateGovernmentalParcel.API` — default service layout & structure
   - `OrganizedAndPlannedZawayidPurchasing` — workflow involving engineering offices (`xtp/engineering offices`)
   - `UpdateApprovedPlanned` — long Hangfire jobs (`FinalizeUpdateGISBackgroundJob`) & distributed GIS locking (`SqlDistributedLockService`)
5. **Portals, UI design & capabilities scope (initial flags):**
   - Employee Portal (`src/Web/ClientApp` -> `capabilities.employeePortal`)? Citizen Portal (`src/CitizenSPA` -> `capabilities.citizenPortal`)? Engineering Offices?
   - Any Figma design link, UX2025 layout expectation, or Arabic User Stories version (remember: for `ShopSigns`, User Stories V0.4 override everything else)?
   - GIS / ArcGIS layers involved? Payment / Invoice integration? PDF Reports / SMS / Hangfire jobs?

---

## Step 1: 5-MCP Live Preflight Check (Read-Only)

Probe all 5 MCP servers in read-only mode (using whichever npm or NuGet tool name is registered — see `references/mcp-tool-map.md`):

1. **Camunda:** `camunda_server_info` (or `camunda_connection` with `action: "status"`). Verify version (`>= 7.15` for Camunda 7, or `>= 8.5` for Camunda 8; MBMU uses `7.x`), mode (`read-only` vs `read-write`), and environment (`dev` / `local`).
2. **Keycloak:** `keycloak_server_info` (or `keycloak_connection`). Verify version (**MUST be Keycloak `21.0+`** for `keycloak-iam-mcp` / `GenericMcp.Keycloak`), realm `amana`, and read `/Services` (`keycloak_get_group` with `groupPath: "Services"`, `includeChildren: true`).
3. **ArcGIS / GIS:** `arcgis_server_info` (npm) or `gis_connection` / `gis_health` (NuGet). Verify server reachability and REST version (`>= 10.6`) — no secrets or raw internal IPs written to artifacts.
4. **SQL Server:** `sql_server_info` / `sql_list_databases` (npm) or `sql_connection` / `sql_catalog` (NuGet). Verify read-only DB access (`>= 13.0` / SQL Server 2016+).
5. **Elasticsearch:** `elasticsearch_server_info` (npm) or `elasticsearch_connection` (NuGet). Verify read-only log search availability (`>= 7.0`).

### Environment Safety Hard Stop (MANDATORY — NEVER SILENTLY CONTINUE)
Because MCP servers have no built-in environment boundary (safety relies on credentials and endpoint URLs):
- If **ANY** MCP reports a non-DEV environment (`stage`, `production`, or `unknown` host not matching DEV `appsettings.json`) **OR** reports `mode: "read-write"` outside `dev`/`local`:
  1. **HARD STOP IMMEDIATELY.** Set `environmentSafety.nonDevDetected: true` (and/or `readWriteOutsideDev: true`) and `environmentSafety.humanConfirmationRequired: true` in `service-manifest.yaml`.
  2. Present the exact server URL(s), mode(s), and risk to the developer.
  3. **Refuse to proceed** to `grill-srs` or any downstream stage (`check-stage-gate.ps1` will deterministically block with exit code `2`) until the developer either switches to read-only DEV credentials OR explicitly confirms read-only inspection and you record `humanConfirmationRecorded: true`, `confirmedBy`, and `confirmedAt` (GMT+3) in BOTH `01-service-intake.md` and `service-manifest.yaml`.

### Supported Version Gates (MANDATORY — NEVER SILENTLY CONTINUE)
| MCP System | Minimum Supported Version | On Lower / Unrecognized Version |
|---|---|---|
| **Keycloak** (`keycloak-iam-mcp` / `GenericMcp.Keycloak`) | **`21.0+`** | Mark `NOT CHECKED` with exact detected version, set `status: "VERSION_BLOCKED"` & `versionGatePassed: false` in `service-manifest.yaml`, and **BLOCK** `design-iam` and all Keycloak writes until resolved. |
| **Camunda** (`camunda-workflow-mcp` / `GenericMcp.Camunda`) | **`7.15+`** (or `8.5+`) | Mark `NOT CHECKED` with exact detected version, set `status: "VERSION_BLOCKED"` & `versionGatePassed: false`, and **BLOCK** `design-workflow` and all BPMN deploys until resolved. |
| **ArcGIS Server** (`arcgis-server-mcp` / `GenericMcp.ArcGis`) | **`10.6+`** | Mark `NOT CHECKED` with exact detected version, set `status: "VERSION_BLOCKED"` & `versionGatePassed: false`, and **BLOCK** `design-gis` when `capabilities.gis == true` until resolved. |

> **Offline Fallback Rule:** If any MCP is offline, unauthenticated, or disabled (distinct from a version failure), record `status: "NOT_CHECKED"` with the exact reason — never mark it healthy, and record every affected item as `NOT CHECKED` in `## Checked vs Assumed`.

---

## Step 2: Repository & Git Hygiene Check

1. Check current git branch. If the developer is on `production`, `main`, `StageNew`, or `amro/work`, flag it and recommend creating `feature/<Service>/<WorkItemId>-<description>` (HB 6).
2. Check whether `src/Services/<ServiceName>` or `docs/services/<ServiceName>/AGENTS.md` already exists.
   - If the service already exists and the user is enhancing it rather than creating a greenfield service, note existing files and read `docs/services/<ServiceName>/AGENTS.md` before proceeding.
3. Check the chosen reference sibling folder in the repository to verify it exists and note the exact patterns to borrow (and anti-patterns to avoid, e.g., never copy `Database.Migrate()` at startup or `ex.Message` leaks).

---

## Step 3: Write the Intake Artifact, Structured Manifest & Run Metrics

1. Create `.saqifa-work/<service-slug>/service-manifest.yaml` from `templates/service-manifest.yaml`:
   - Fill known `service.*`, `environmentSafety.*`, `mcpPreflight.*`, `capabilities.*`, and `stages.start-service` fields.
   - **Rule:** Keep every unknown value explicitly `null` — NEVER invent `serviceId`, `port`, `gatewayPrefix`, or capability booleans.
   - Populate `promotions[]` with `status: "PENDING"` for every mandatory tracked destination (`docs/services/<ServiceName>/phase-0-decision-log.md`, `docs/services/<ServiceName>/implementation-prompt-plan.md` from `08-implementation-plan.md`, `docs/services/<ServiceName>/AGENTS.md` from `10-developer-handoff-and-runbook.md`, `docs/services/<ServiceName>/user-guide-ar.md` from `11-user-guide-ar.md`, and `WorkFlow/<process_key>.bpmn` when workflow is enabled).
   - Validate with `scripts/validate-manifest.ps1 -Path .saqifa-work/<service-slug>/service-manifest.yaml`.
2. Create `.saqifa-work/<service-slug>/run-metrics.yaml` from `templates/run-metrics.yaml` (recording stage start/end timestamps, duration, and zero secrets).
3. Create `.saqifa-work/<service-slug>/01-service-intake.md` with:
   - Timestamp in GMT+3 (`YYYY-MM-DD HH:mm GMT+3`)
   - Service Identity & Platform Prerequisites table
   - Source Documents Inventory (paths + brief summary of each input)
   - Reference Sibling & Borrowed Patterns table
   - Scope Flags (Portals, GIS, Payment, PDF, SMS, Hangfire, External Integrations)
   - 5-MCP Live Preflight Status table (System, Variant npm/NuGet, Environment, Mode, Detected Version, Min Required Version, Version Gate, Status, Notes — **zero secrets, zero tokens, zero internal IPs**)
   - Environment Safety & Version Gate Summary
   - Source-of-Truth Promotion Plan (listing which artifacts promote to `docs/services/<ServiceName>/`, at which gate, and approved by whom)
   - Initial Risk / Prerequisite Watchlist
   - `## Checked vs Assumed` table (`Item | Source | Status (VERIFIED / ASSUMED / NOT CHECKED) | Evidence`)

---

## Output Format to Developer

Present:
1. A **concise Executive Summary** (5-8 bullets: service name, slug, branch status, sibling chosen, 5-MCP preflight scorecard, and any missing platform prerequisites).
2. The link/path to `.saqifa-work/<service-slug>/01-service-intake.md`.
3. The explicit **Next Skill Handoff** block below.

---

## Next Skill Handoff

End your response with:

> ### Next Step
> Intake is locked in `.saqifa-work/<service-slug>/01-service-intake.md`.
> Run **`/saqifa-skills:grill-srs`** next to cross-check your SRS, GIS layers, and BPMN draft against live DEV systems and lock the Phase 0 Decision Log before any design or code begins.
