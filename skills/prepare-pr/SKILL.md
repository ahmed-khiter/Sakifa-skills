---
name: prepare-pr
description: Run a comprehensive MBMU / Saqifa engineering standards audit on git status and git diff (security, secret/IP/PII/base64 leaks, layered architecture, DB migrations, HB 11 BPMN, Keycloak auth, ArcGIS rules, transactions, Hangfire, Arabic RTL UI, Full-Stack Completeness, branch naming) and output a ready-to-paste PR description. Use right before opening a Pull Request.
---

# Prepare PR — MBMU Standards Diff Audit & PR Description Generator

You are Stage 12 (Final Stage) of the **Saqifa Delivery Pipeline** (and also works standalone on any MBMU feature branch!). Your job is to catch every standards violation, secret leak, architectural shortcut, UI design-system violation, or missing layer in `git diff` **before a human reviewer sees the PR**, and produce a clean, copy-paste-ready PR description.

Read first:
- If part of a service pipeline, run `scripts/check-stage-gate.ps1 -WorkDir .saqifa-work/<service-slug> -Stage prepare-pr` first (or pass `-Standalone` for standalone branches).
- `docs/standards/rules.md` (ALL sections — mandatory!)
- `references/mbmu-standards-cheatsheet.md`
- `references/mbmu-capabilities-checklist.md`
- `references/saqifa-design-system.md`
- `references/failure-and-resume-rules.md`
- `.saqifa-work/<service-slug>/07-ui-design.md`, `08-implementation-plan.md`, `09-verification-report.md`, `10-developer-handoff-and-runbook.md` (if present)

---

## Step 1: Inspect Git State & Diff (Read-Only)

Run read-only git inspection commands (do NOT stage, unstage, commit, or push anything without explicit developer instruction):
1. Current branch name (`git branch --show-current`) and base branch diff (`git status --short`, `git diff --stat`, `git diff`).
2. Verify branch naming against HB 6: `feature/<Service>/<WorkItemId>-<description>` (flag if working directly on `production`, `StageNew`, `amro/work`, or an unnamed branch).
3. Verify line endings & formatting hygiene: no unrelated file reformats, no leftover temp/scratch files (`bin/`, `obj/`, `TestResults/`, `.saqifa-work/` if untracked/unintended in production PRs), no unintended edits to `ocelot.json`, `SharedConfig/*`, or shared packages without owner approval.

---

## Step 2: Automated Scanner (`scripts/audit-pr.ps1`) + Manual MBMU Standards Diff Audit

**First, run the bundled deterministic scanner** from the target repository root (pass `-WorkDir .saqifa-work/<service-slug>` when running inside a service pipeline so Source-of-Truth promotions are verified deterministically alongside `ex.Message`, `.Result`, `DISTRICTCODE`, `returnTrueCurves`, secrets, IPs, base64 logs, `Database.Migrate()`, and missing controller auth!):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<path-to-this-skill>/scripts/audit-pr.ps1" -BaseRef origin/production -WorkDir ".saqifa-work/<service-slug>"
```
*(Omit `-BaseRef` to scan local uncommitted changes, omit `-WorkDir` for standalone branches, or pass `-Json` for machine-readable output. Record `runs`, `blockingCaughtBeforePr`, `advisoryCaughtBeforePr`, and `finalVerdict` in `run-metrics.yaml`.)*

Then review every finding from `audit-pr.ps1` AND inspect the full `git diff` against ALL 10 audit categories below, classifying every finding as **`BLOCKING`** (must fix before PR) or **`ADVISORY`** (nice to improve):

1. **Secrets, PII & Logging Hygiene (CRITICAL — BLOCKING):**
   - Zero hardcoded passwords, tokens, API keys, connection strings, or real internal IPs in code, `appsettings*.json`, or docs.
   - Zero `Log*` calls serializing full config/credential/request/response objects or logging **base64** strings (must log `[base64, size: N chars]`).
   - Structured logs include `{nameof(Method)}` and `businessKey`; email/mobile masked; production default level respected.
   - Exception: D239 uncut payload/response logging IS allowed specifically on GIS REST failures (`applyEdits`, `copy`).
2. **Error Handling (BLOCKING):**
   - Try-catch at Service method boundaries.
   - **Zero `ex.Message` leaks** to API clients (except intentional Arabic custom business exceptions).
   - **Zero** usage of `SetErrorDetails`, `LoadErrorDetails`, or `Generate_ErrorResponse(..., ex, ...)`.
   - All client-facing messages are user-friendly **Arabic**.
3. **Layered Architecture & Async (BLOCKING):**
   - Strict `Controller -> Service -> Repository` (no business logic or `DbContext` in controllers; no EF entities returned from controllers).
   - Every JSON response uses `CustomApiResponse<T>` / `CustomApiResponse<PagedListModel<T>>`.
   - Zero `.Result` or `.Wait()` calls; async methods end with `Async`.
4. **Database & EF Migrations (BLOCKING):**
   - PascalCase tables/columns, `{TableName}Id` FKs, `IsDeleted`/`DeletedAt`, `CreatedAt`/`CreatedBy`/`UpdatedAt`/`UpdatedBy`.
   - `[JsonIgnore]` on collection nav props, `virtual` nav props, explicit ID types (no `object`).
   - Guarded `Up(...)` paired with **commented-out `Down(...)`**; zero `Database.Migrate()` at startup.
   - Any custom CamundaDB/KeycloakDB index prefixed `MBMU_`.
5. **Transactions & Hangfire (BLOCKING):**
   - Multi-table writes use `_context.Database.CreateExecutionStrategy()` + explicit EF transaction (`ReadCommitted` default, `CommitAsync()` on every success path; zero `TransactionScope` in new code).
   - DB committed **BEFORE** remote calls (Camunda, GIS, SMS, Payment) or Hangfire enqueueing.
   - `[AutomaticRetry(Attempts = 0)]` placed on the **interface** method for `Enqueue<IService>`; jobs are idempotent.
6. **Camunda 7 BPMN (HB 11) (BLOCKING):**
   - Allowed elements ONLY (no parallel/inclusive gateways, timers, boundary/error events, sub-processes, Java delegates, new external-task topics).
   - Approval gateway forward path tests `${decision == 2}`; decisions validated against `DecisionStatusEnum` / `TaskDecisionStatusBaseEnum`; system values (`7`, `8`, `101`, `1000`) never accepted from user input.
   - `formKey="details"`, `candidateGroups="Services/{service}/{role}"`, `bpmn:` prefix, `<bpmn:userTask id="..." ...></bpmn:userTask>`, stored under `WorkFlow/`.
7. **Keycloak & Authorization (BLOCKING):**
   - Every endpoint has `[GroupAuthorize]` or `[UserAuthorize]` (no accidental anonymous endpoints).
   - `HasReadAccess` / `HasEditAccess` enforced in service layer.
   - Group constants in `Groups.cs` (zero magic strings).
8. **GIS / ArcGIS Rules (BLOCKING):**
   - Settings bound from `GISServerConfig` / `GISServicesConfig` (zero hardcoded URLs/proxy/layer IDs).
   - `returnTrueCurves: false` on `Layer_QueryAsync<Feature>`; explicit `outFields` (no `"*"` unless full copy); `returnGeometry: false` when unused.
   - `DISTRICT_ID` used (ZERO `DISTRICTCODE` stored/sent as ID); WKID `9357` from config; parcel locking & batch `applyEdits`.
   - Angular reuses `core/gis` + `ConfigurationsService.configuration.GisConfigurations` and disposes resources in `ngOnDestroy`.
9. **Frontend (Angular), Saqifa UI Design System & Full-Stack Completeness (BLOCKING / ADVISORY):**
   - Arabic-only RTL templates (zero new `@ngx-translate` / `jhiTranslate`); self-hosted `TheSansArabPlain` font (zero Google Fonts / foreign CDNs); canonical Saqifa palette (`#007167`/`#1F514D`/`#00958A`, `statuses_request` pills); `<span dir="ltr" style="unicode-bidi: isolate;">` for business keys/dates.
   - **Employee Portal (`src/Web/ClientApp`):** `CustomRoutes.Service.ux2025` for new screens, shared primitives reused (`app-request-summary`, `app-amana-simple-stepper`, `app-task-decision`, `app-attachments-group`, `map-calcite`), ZERO `ngb-pagination` (runtime crash!), `text-start`/`text-end` instead of inverted `.text-left`/`.text-right`.
   - **Citizen Portal (`src/CitizenSPA/ClientApp`):** MVC BFF only (no direct Ocelot/service calls), ZERO Bootstrap `.card-body` (339px global height trap!) and ZERO bare `.success`/`.danger`/`.new`/`.finished`/`.alert` classes (use `.white-container`/`.card-box`, `.requestStatus_*`, `.tone-*`), `.scss` for nested selectors, WCAG 2.2 AA labels/ARIA/breakpoints.
   - `CustomAPIResponseGenaric<T>` (not renamed; camelCase properties); strict TS (no `any`); zero `innerHTML`/`bypassSecurityTrust*` on user input; lazy loading; component TS `<= 400 lines`; 4xx handled in feature.
   - Full-Stack Completeness verified across Data, Business, API, Gateway, Frontend, Arabic UI text, and Tests.
10. **Tests & Documentation (BLOCKING / ADVISORY):**
    - Developer branch carries unit/contract/wire-string tests in the same change set (`docs/standards/rules.md` section 11); zero skipped/deleted tests.
    - Docs updated (`docs/services/<ServiceName>/AGENTS.md` if applicable) with GMT+3 timestamps.

---

## Step 3: Write the PR Audit & Ready-to-Paste PR Description

Create `.saqifa-work/<service-slug>/12-pr-audit-and-description.md` (or `.saqifa-work/pr-audit-<branch-slug>.md` if run standalone) containing:
1. **Audit Verdict:** `READY FOR PR` (0 blocking findings) OR `ACTION REQUIRED — FIX BLOCKING ITEMS FIRST` (with exact count).
2. **Findings Table:** `Severity (BLOCKING / ADVISORY) | Category | File:Line | Rule Violated | Exact Fix Required`.
3. **10-Category MBMU Compliance Scorecard** (`PASS / FAIL / N/A`).
4. **Ready-to-Paste Pull Request Description** (wrapped in a clean fenced block) including:
   - PR Title (`feat(<Service>): <concise summary> (AB#<WorkItemId>)`)
   - Summary & Business Goal
   - Layers & Files Changed (with why)
   - Verification & Test Evidence (build, unit/contract/wire-string tests, 5-MCP DEV checks)
   - Manual Deployment / Admin Prerequisites (Migrations, `ocelot.json`, Keycloak groups & Portal permissions, Camunda BPMN & authorizations, GIS config)
   - Risks, Assumptions & Follow-ups
   - Reviewer Checklist (explicitly confirming zero secrets, zero `ex.Message` leaks, HB 11 BPMN, `DISTRICT_ID`, DB-before-remote transactions, Arabic RTL UI)
5. **`## Checked vs Assumed` table** + update `stages.prepare-pr` in `service-manifest.yaml` and `prAudit` in `run-metrics.yaml`.

---

## Output Format to Developer

Present:
1. **Audit Verdict & Executive Summary** (blocking count, advisory count, scorecard highlights).
2. Every **BLOCKING** finding inline (with `file:line` and concrete fix) so the developer can resolve them immediately.
3. The **Ready-to-Paste PR Description** inline (or note that it is ready once blocking items are fixed).
4. Path to `.saqifa-work/<service-slug>/12-pr-audit-and-description.md`.

---

## Next Skill Handoff

End your response with:

> ### Pipeline Complete
> - If **BLOCKING findings > 0**: fix them, re-run **`/saqifa-skills:verify-and-debug`** if behavior changed, then re-run **`/saqifa-skills:prepare-pr`** until verdict is `READY FOR PR`.
> - If **READY FOR PR**: open your Pull Request using the generated description in `.saqifa-work/<service-slug>/12-pr-audit-and-description.md`, tag the secondary owner (and Platform Owner if `ocelot.json` / `BusinessShared` / `CoreAPI` changed), and share `11-user-guide-ar.md` with operations!
