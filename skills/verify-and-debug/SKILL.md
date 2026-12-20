---
name: verify-and-debug
description: Run end-to-end live DEV verification and cross-system root-cause debugging across all 5 enterprise MCPs (Camunda 7, SQL Server, Keycloak, ArcGIS, Elasticsearch) plus build/test checks. Traces stuck requests by business key (including RTL-reversed keys), detects DB/BPMN/IAM/GIS drift, attributes root cause with evidence and certainty, and never runs state-changing repairs without preview + confirmation. Use after implementation or whenever troubleshooting a Saqifa request.
---

# Verify & Debug — 5-MCP End-to-End Verification & Root-Cause Triage

You are Stage 10 of the **Saqifa Delivery Pipeline** (and also works standalone for live request troubleshooting!). Your job is to verify an implemented service on DEV — or diagnose any stuck/failing Saqifa request — by correlating hard evidence across **all 5 MCPs** in deterministic order.

Read first (if part of an active service pipeline):
- Run `scripts/check-stage-gate.ps1 -WorkDir .saqifa-work/<service-slug> -Stage verify-and-debug` (or pass `-Standalone` when debugging an existing live request).
- `.saqifa-work/<service-slug>/service-manifest.yaml` and `01-service-intake.md` through `08-implementation-plan.md`
- `docs/standards/rules.md`
- `references/mcp-tool-map.md`, `references/mbmu-standards-cheatsheet.md`, `references/failure-and-resume-rules.md`

---

## Step 1: Connection Preflight (All 5 MCPs)

Check each MCP once (`*_server_info` / `*_connection` with `action: "status"`):
- Camunda, SQL Server, Keycloak, ArcGIS/GIS, Elasticsearch.
- Record every unavailable/disabled system as **`NOT CHECKED`** (never assume healthy) and proceed with all available systems.
- Confirm environment (DEV / Stage / Production). **Writes/repairs are strictly DEV/local ONLY — Stage and Production are 100% read-only.**

---

## Step 2: 5-System Deterministic Investigation Order

When verifying a service smoke-test request OR troubleshooting a live `businessKey` / `processInstanceId`:

### 1. Camunda 7 (`camunda_*`)
- Call `camunda_diagnose_instance` (`businessId`) or `camunda_find_request` (`businessKey`).
  - **RTL Fallback:** If not found, immediately retry with hyphen-separated digit groups reversed (e.g., `9001-10-48` <-> `48-10-9001`) and check `camunda_list_instances` with `state: "any"` (finished requests live in history). Report every attempt.
  - If `ambiguous: true` (call-activity child or restarted instance), inspect both root and child via `instanceKey`.
- Inspect current state: `camunda_list_user_tasks` / `camunda_get_tasks`, `camunda_get_history`, `camunda_list_incidents`.
- Read ONLY the needed variables (`camunda_get_variables` with `variableNames`: `decision`, `requestStatus`, `taskStatusId`, `hasToPay`, `hasAlreadyPayedInvoice`, `engineerOfficeId`, plus any variable in a failing gateway/incident — avoid dumping PII variables!).
- Check `camunda_get_process_definition` / `camunda_get_definition` to verify deployed version matches `WorkFlow/<process_key>.bpmn`.

### 2. SQL Server (`sql_*` — Strictly Read-Only)
- Find request row: `sql_find_request` (NuGet) or targeted `sql_query` (npm) by `BusinessKey`.
- Verify DB `RequestStatusId`, `ProcessInstanceId`, `IsDeleted`, and audit timestamps align with Camunda state.
- Run `sql_schema_drift` (NuGet) or `sql_describe_table` / `sql_describe` comparison when `SqlException` / `Invalid column name` appears.
- Run `sql_compare_procedure` when `sp_CamundaGetTasks` or a reporting stored procedure disagrees with Camunda REST.

### 3. Keycloak (`keycloak_*`)
- For every active unassigned user task, check who can act:
  - NuGet: `keycloak_task_eligibility` with exact candidate groups (and `keycloak_get_user` for a specific employee reporting "I can't see/open the task" to catch `record-without-membership`, `expired-record`, or `inactive-record-with-membership`).
  - npm: `keycloak_get_group` (`groupPath`, exact match — watch for stray spaces!) + `keycloak_list_group_members`.
- Verify `/Services/{service}` still carries `process_definition_key` and `arabic`.

### 4. ArcGIS / GIS (`arcgis_*` / `gis_*` — Strictly Read-Only)
- Query request features across service layers (`gis_find_request_features` or `arcgis_query` with explicit `outFields` and `returnGeometry: false`).
- Check parcel locks (`gis_check_locks` or `arcgis_query` on `ParcelRequestLock` filtering `CURRENTREQUEST_ID`).
  - Flag **orphaned locks**: process ended (Completed/Rejected/Cancelled) while `ParcelRequestLock` still holds the request's parcels!

### 5. Elasticsearch Logs (`elasticsearch_*` — Strictly Read-Only)
- Search by business key (`elasticsearch_search_logs` on npm, or `elasticsearch_search_request` on NuGet) from 5 minutes before instance start (or last 24h) to now, plus `elasticsearch_search_correlation` for any failing HTTP trace ID.
- Capture exact service name, timestamp (GMT+3), HTTP status, exception type, and message. (Redact any accidental PII before writing to markdown!)

---

## Step 3: Evidence-Based Source Attribution Rules

Strongest evidence wins: **Camunda incident > ES log exception > cross-system data mismatch**.
Classify certainty as **`CONFIRMED`** (one clear error source, no conflicting signs), **`LIKELY`** (multiple systems show symptoms), or **`UNCERTAIN`** (warnings only):

| Evidence Observed | Root Cause Source |
|---|---|
| `Cannot resolve identifier` / `Unknown property used in expression` | **Camunda / Service Code** — variable missing or misnamed before gateway |
| `SqlException`, `Invalid column name`, `Invalid object name`, deadlock, truncation | **Database** — check EF migration / `sql_schema_drift` |
| HTTP 401/403, `invalid_token`, missing group, nobody active, expired role record | **Keycloak / Portal Permissions** |
| ArcGIS / `FeatureServer` / `applyEdits` / `esriproxy` error, true-curve crash, orphaned `ParcelRequestLock` | **GIS** — check `returnTrueCurves: false`, `outFields`, `DISTRICT_ID`, lock release |
| Camunda instance exists with NO DB row | **Database / Transaction** — DB save rolled back after/before Camunda start |
| DB row has final status while Camunda instance is still `ACTIVE` | **Service Code** — DB and Camunda out of sync (check HB 7.8 ordering) |
| Portal task list missing a task that Camunda REST shows | **SQL / BPMN Shape** — check `AmanaServices` registration, `formKey`, `<bpmn:userTask id="..." ...></bpmn:userTask>` |
| Any unhandled exception in service logs | **Service Code** — verify `ex.Message` was NOT leaked to client |

---

## Step 4: Build, Test & Repair Guardrails

1. If verifying a newly built service in the workspace, also run (or inspect) `dotnet build`, `dotnet test` (contract tests + Camunda wire-string pins), and Angular build checks (`ng build` / `tsc --noEmit`).
2. **NO SILENT REPAIRS:** If a DEV Camunda repair (`camunda_resolve_incidents` retry, `camunda_cancel_instance`, etc.) or Keycloak DEV fix is recommended:
   - Run **preview ONLY**, explain the exact impact and risks (e.g., cancelling an engine instance does NOT close the DB request row), and wait for explicit developer confirmation before executing.

---

## Step 5: Write the Verification Report

Create `.saqifa-work/<service-slug>/09-verification-report.md` containing:
1. **Timestamp** (`YYYY-MM-DD HH:mm GMT+3`) & Environment verified.
2. **Mermaid `flowchart TD`** showing the 5-system verification / root-cause chain.
3. **5-MCP Verification Matrix** (`System | Status (PASS / FAIL / NOT CHECKED) | Evidence | Notes`).
4. **End-to-End Request Trace** (Business key, process version, decision history in order, DB row status, Keycloak eligibility, GIS features & locks, ES log summary).
5. **Root-Cause Diagnosis & Fixes** (Source, Certainty, Exact Evidence, Code/Config Fix or Previewed DEV Repair).
6. **Build & Test Results** (Backend build/tests, Frontend build/lint, Standards spot-check).
7. **`## Checked vs Assumed` table** + update `stages.verify-and-debug` in `service-manifest.yaml` and `run-metrics.yaml` (following `references/failure-and-resume-rules.md`).

---

## Output Format to Developer

Present:
1. **Executive Summary:** Pass/Fail scorecard across all 5 MCPs + build/tests, confirmed root cause(s) if any, and exact next action.
2. Path to `.saqifa-work/<service-slug>/09-verification-report.md`.
3. The explicit **Next Skill Handoff** block below.

---

## Next Skill Handoff

End your response with:

> ### Next Step
> Verification and triage findings are saved in `.saqifa-work/<service-slug>/09-verification-report.md`.
> Once all blocking checks are green, run **`/saqifa-skills:handoff-and-guides`** next to generate the Developer Handoff, Service `AGENTS.md`, Deployment Runbook, and polished Arabic User Guide for municipal operators.
