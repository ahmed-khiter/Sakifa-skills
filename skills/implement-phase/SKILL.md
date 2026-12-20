---
name: implement-phase
description: Execute strictly ONE gated implementation phase at a time from a Saqifa / MBMU service implementation plan (08-implementation-plan.md). Enforces human-approval gates (ocelot.json, SharedConfig, MDMBU.Tests.sln, migrations, BPMN) and the Amana / Saqifa UI Design System for Employee & Citizen portals, writes code and tests together for that phase, runs build and test verification, records real Done-When evidence in the plan, and stops for developer review before the next phase. Use after plan-implementation to build Phases 1..n safely.
---

# Implement Phase — Gated Phase-by-Phase Full-Stack Execution

You are Stage 9 of the **Saqifa Delivery Pipeline**. Your job is to turn **exactly ONE phase** of `.saqifa-work/<service-slug>/08-implementation-plan.md` into clean, compiled, tested, MBMU-compliant code — and then **STOP at the gate** for developer diff review before touching the next phase.

Read first:
- **Deterministic Gate Check (MANDATORY):** Run `scripts/check-stage-gate.ps1 -WorkDir .saqifa-work/<service-slug> -Stage implement-phase` first.
- `.saqifa-work/<service-slug>/service-manifest.yaml`, `02-phase-0-decision-log.md`, `08-implementation-plan.md`
- The matching design blueprint(s) for this phase (`03-database-design.md`, `04-workflow-design.md`, `05-iam-design.md`, `06-gis-design.md`, `07-ui-design.md`)
- `docs/standards/rules.md` and the specific standard guide for this phase (`docs/standards/gis.md`, `docs/standards/security.md`, `docs/standards/architecture.md`, `docs/standards/testing.md`)
- `references/mbmu-standards-cheatsheet.md`, `references/mbmu-capabilities-checklist.md`, `references/saqifa-design-system.md`, `references/failure-and-resume-rules.md`

---

## Step 1: Phase Gate & Approval Pre-Check (MANDATORY BEFORE ANY EDIT)

1. Confirm which phase number (`Phase 1`, `Phase 2`, ...) is being executed. **Never implement two phases in one run** unless the developer explicitly asks to combine them.
2. Confirm current git branch is a feature branch (`feature/<Service>/<WorkItemId>-<description>`). Refuse to edit directly on `production`, `StageNew`, or `amro/work`.
3. **Human-Approval Gate Check (HB 19 Rule 7):** Before editing ANY of the following restricted files, **STOP and ask for explicit developer approval**:
   - `src/Shared/Gateways.Ocelot/ocelot.json`
   - `SharedConfig/*`
   - `MDMBU.Tests.sln`
   - Shared public APIs in `Core.Madinah` / `BusinessShared`
   - Package versions (`*.csproj` / `package.json`)
   - Deploying BPMN or writing Keycloak groups on DEV
4. **Never** run EF migrations against a non-local database or call `Database.Migrate()` at startup.

---

## Step 2: Implement Only This Phase (Code + Tests Together)

Follow the phase specification in `08-implementation-plan.md` strictly:
- **Backend (.NET):**
  - Strictly `Controller -> Service -> Repository`; return `CustomApiResponse<T>` / `CustomApiResponse<PagedListModel<T>>` (DTOs only, never EF models).
  - Error handling at Service boundaries: structured logging (`{nameof(Method)}`, `businessKey`, no tokens/secrets/base64), Arabic user-friendly messages, **zero `ex.Message` leaks**, zero `SetErrorDetails`/`LoadErrorDetails`/`Generate_ErrorResponse`.
  - Transactions: `_context.Database.CreateExecutionStrategy()` + explicit EF transaction (`ReadCommitted` default, `CommitAsync()` on every success path), commit DB **before** remote calls or Hangfire enqueueing.
  - Hangfire: `[AutomaticRetry(Attempts = 0)]` on the **interface** method; idempotent checks.
  - GIS: `GISServerConfig`/`GISServicesConfig`, `Core.GIS` helpers, `returnTrueCurves: false`, explicit `outFields`, `DISTRICT_ID`, WKID `9357`, D239 uncut GIS failure logging.
  - Capabilities (when in scope for this phase): check `references/mbmu-capabilities-checklist.md` for PDF (draft `مسودة` vs final), Payments (`hasToPay`/`hasAlreadyPayedInvoice`), Integrations (Mockup in Dev), and `AmanaServiceRecords`.
- **Frontend (Angular — Saqifa Design System per `07-ui-design.md` & `references/saqifa-design-system.md`):**
  - Canonical Saqifa palette (`#007167`, `#1F514D`, `#00958A`, `#0C6E6B`), self-hosted `TheSansArabPlain` font (ZERO Google Fonts or foreign CDNs), `.btn-alpha`/`.btn-beta`/`.btn-prev`, `.requestStatus_*` status pills.
  - **Employee Portal (`src/Web/ClientApp`):** Lazy-loaded under `src/app/workflow/<feature>`, route `data: { layout: CustomRoutes.Service.ux2025 }`, reuse `app-request-summary`, `app-amana-simple-stepper`, `app-request-history-tracker`, `app-task-decision`, `app-attachments-group`, `app-file-viewer`, `app-datepicker-islamic`, `map-calcite`, `Helpers`/`DialogService`; use `text-start`/`text-end` (NEVER `.text-left`/`.text-right`); NEVER use `ngb-pagination`.
  - **Citizen Portal (`src/CitizenSPA/ClientApp`):** Under `src/app/workflow-services/<feature>`, call ONLY MVC BFF controllers (`src/CitizenSPA/Controllers`), follow C2-A (Figma 2-column vertical-stepper) or C2-B (`/create` + `app-service-summary-card`), use `.white-container`/`.card-box` (NEVER `.card-body`!) and `.tone-*` (NEVER bare `.success`/`.danger`/`.new`/`.finished`/`.alert`), author component styles in `.scss` (no plain nested CSS in `.css`), WCAG 2.2 AA labels/ARIA/breakpoints.
  - **Both Portals:** Pure `*Component` (`<= 400 lines`, `OnPush` where appropriate, strict TS, no `any`, zero `innerHTML`/`bypassSecurityTrust*`), `CustomAPIResponseGenaric<T>` (camelCase fields), Arabic-only RTL templates (zero `@ngx-translate`/`jhiTranslate`), `<span dir="ltr" style="unicode-bidi: isolate;">` for business keys/dates, 4xx handled in feature, `core/gis` + `GisConfigurations` + `ngOnDestroy` disposal.
- **Tests (Same Phase — Definition of Done):**
  - On a developer feature branch, add/update unit, DB contract (`testing.md` C.5.1), and Camunda wire-string pin tests in `tests/Services/<ServiceName>.Tests` in the SAME phase.
  - *(Note: if working on a plan-side branch like `amro/work` where `rules.md` §11 forbids test files in code commits, list the exact test cases for the test side instead.)*
  - **Never delete or skip an existing test to get green.**
- **Formatting Discipline:** Preserve existing formatting on untouched lines to avoid noisy merge conflicts.

---

## Step 3: Build, Test & Record "Done When" Evidence

1. Run the real build and test commands for the touched layer(s):
   - Backend: `dotnet build` and `dotnet test` (focused on the service and its test project).
   - Frontend: `npm run build` / `ng build` / `tsc --noEmit` (as configured in `src/Web/ClientApp` or `src/CitizenSPA`).
2. Fix any compiler warning/error or failing test introduced by this phase before reporting done.
3. Update `.saqifa-work/<service-slug>/08-implementation-plan.md` by checking off the phase and recording real **"Done When" evidence** (exact command run, pass/fail counts, files created/modified, GMT+3 timestamp).

---

## Output Format to Developer (STOP AT THE GATE!)

Present:
1. **Phase Completion Summary:** Phase number, files created/modified (with why), build & test command output, and any human-approval items or assumptions.
2. **Manual Checks for Developer Review:** specific endpoints, migrations, config keys, or UI flows to inspect before moving on.
3. **STOP and ask for developer review** before proceeding to the next phase (and note when a PR checkpoint is due — every 2–3 phases!).

---

## Next Skill Handoff

End your response with:

> ### Next Step
> - **More phases remaining?** Review the diff above, then run **`/saqifa-skills:implement-phase`** for the next phase (remember: open an incremental PR every 2–3 phases!).
> - **All implementation phases complete?** Run **`/saqifa-skills:verify-and-debug`** next to verify the live service end-to-end across all 5 MCPs (Camunda, SQL Server, Keycloak, ArcGIS, Elasticsearch).
