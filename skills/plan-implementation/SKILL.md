---
name: plan-implementation
description: Synthesize the locked Phase 0 decision log and all DB, Workflow, IAM, and GIS designs into a gated, phase-by-phase Full-Stack MBMU / Saqifa Implementation Plan (backend, BusinessShared, Ocelot gateway, Angular Employee/Citizen portals, and tests) with explicit human-approval gates and Done-When verification criteria. Use after design-gis (or design-iam if no GIS).
---

# Plan Implementation — Gated Full-Stack Delivery Plan

You are Stage 7 of the **Saqifa Delivery Pipeline**. Your job is to unify every prior design artifact (`01` through `06`) into a crisp, executable, phase-by-phase Full-Stack Implementation Plan that obeys `docs/standards/rules.md`, `docs/standards/ai-assisted-delivery.md`, and `docs/standards/testing.md`.

Read first:
- **Deterministic Gate Check (MANDATORY):** Run `scripts/check-stage-gate.ps1 -WorkDir .saqifa-work/<service-slug> -Stage plan-implementation` first. If blocked, **STOP** until all design artifacts (`03`..`06`) and Phase 0 lock pass.
- `.saqifa-work/<service-slug>/service-manifest.yaml` and `01-service-intake.md` through `06-gis-design.md`
- `docs/standards/rules.md` and `docs/standards/testing.md` (if present in repo)
- `references/mbmu-standards-cheatsheet.md`, `references/mbmu-capabilities-checklist.md`, `references/failure-and-resume-rules.md`

---

## Step 1: Pre-Planning Gate Check

Verify before planning:
1. Are there ANY unresolved **blocking** questions still open in `02-phase-0-decision-log.md`? If yes, flag them loudly at the top of the plan — implementation of any blocked phase MUST wait until resolved.
2. Check platform touchpoints directly in the repo (never guess file paths):
   - `src/Shared/BusinessShared/` (`Groups.cs`, `DecisionStatusEnum.cs`, `ProcessVariables.cs`, `AmanaServiceRecords`, integrations)
   - `src/Shared/CoreAPI/` (service catalogue seeding / permissions if needed)
   - `src/Shared/Gateways.Ocelot/ocelot.json` (verify route prefix & port don't collide — **remember: human approval required before editing `ocelot.json`**)
   - `src/Web/ClientApp/src/app/` (lazy-loaded feature module location, `core/gis`, `shared/components/maps`, `ConfigurationsService`)
   - `src/CitizenSPA/` (`MicroServicesUrl` config, if citizen flow is in scope)
   - `tests/Services/<ServiceName>.Tests` and `MDMBU.Tests.sln`

---

## Step 2: Structure Gated Vertical Phases (One Phase at a Time)

Break the work into clean, independently buildable & testable phases (PR recommended every 2-3 phases on branch `feature/<Service>/<WorkItemId>-<description>`):

- **Phase 1 — Foundation, Shared Contracts & Test Project Scaffold:**
  - `BusinessShared`: `Groups.cs` constants, `DecisionStatusEnum` additions (if any), `ProcessVariables` constants, `AmanaServiceRecords` seed row (if needed).
  - Service solution/project scaffold modeled on the chosen sibling (`RegulateGovernmentalParcel.API` / `UpdateApprovedPlanned` / `OrganizedAndPlannedZawayidPurchasing`).
  - `tests/Services/<ServiceName>.Tests` project scaffold (per `testing.md` C.8 — human approval before editing `MDMBU.Tests.sln`).
- **Phase 2 — Data Layer, EF Models, Guarded Migrations & Contract Tests:**
  - Entities (PascalCase, `{TableName}Id`, soft delete, audit columns, `[JsonIgnore]`, `virtual`, explicit ID types), `DbContext`, Repositories, Guarded `Up` / commented `Down` EF migration, DB contract tests (`testing.md` C.5.1).
- **Phase 3 — Workflow (Camunda 7 BPMN), IAM Enforcement & Core Business Services:**
  - `WorkFlow/<process_key>.bpmn` (HB 11), `Controller -> Service -> Repository`, `CustomApiResponse<T>`, `[GroupAuthorize]` + `HasReadAccess`/`HasEditAccess`, decision whitelist validation, `CreateExecutionStrategy()` + DB-before-Camunda transactions, Arabic-only user error messages (NO `ex.Message` leaks, NO `SetErrorDetails`/`LoadErrorDetails`/`Generate_ErrorResponse`), structured logging (NO tokens/secrets/base64), Camunda wire-string pin tests.
- **Phase 4 — GIS, Background Jobs, Payments, PDF Reports & External Integrations** *(include only enabled capabilities from Phase 0)*:
  - `GISServerConfig` / `GISServicesConfig`, `Core.GIS` (`returnTrueCurves: false`, explicit `outFields`, `DISTRICT_ID`, `WKID 9357`), `SqlDistributedLockService` + `ParcelRequestLock`, batch `applyEdits`, D239 uncut GIS failure logging, idempotent Hangfire jobs with `[AutomaticRetry(Attempts = 0)]` on the **interface** method, `BusinessShared/Integrations` (Mockup in Development, real client elsewhere), draft vs. final PDF (`pdf-report-generation`).
- **Phase 5 — Gateway Route & Angular Frontend (Employee Portal & CitizenSPA):**
  - `ocelot.json` route (**requires Platform Owner approval**), `CitizenSPA` `MicroServicesUrl` (if in scope).
  - Lazy-loaded Angular feature module, pure `*Component` classes (`OnPush` where appropriate, strict TS, no `any`), API services returning `CustomAPIResponseGenaric<T>`, 4xx error handling in feature + global `ErrorInterceptor` for 401/5xx, Arabic-only RTL templates (no i18n engine), `core/gis` + `ConfigurationsService.configuration.GisConfigurations` + `ngOnDestroy` disposal.
- **Phase 6 — End-to-End Integration, Verification & Handoff:**
  - Live DEV verification across all 5 MCPs (`/saqifa-skills:verify-and-debug`), service `AGENTS.md` + Arabic User Guide (`/saqifa-skills:handoff-and-guides`), and PR standards audit (`/saqifa-skills:prepare-pr`).

---

## Step 3: Write the Implementation Plan Artifact

Create `.saqifa-work/<service-slug>/07-implementation-plan.md` (formatted so it can also be copied directly to `docs/services/<ServiceName>/implementation-prompt-plan.md`) containing:
1. **Timestamp** (`YYYY-MM-DD HH:mm GMT+3`), Branch Name (`feature/<Service>/<WorkItemId>-<description>`), and Phase 0 Gate Status.
2. **Mermaid `flowchart TD`** illustrating the 6 gated phases, human-approval stops, and PR checkpoints.
3. **Full-Stack Completeness Matrix** (`Data | Business | API | Workflow & IAM | GIS | Gateway | Frontend (Employee/Citizen) | Arabic UI Text | Tests`).
4. **Human-Approval Gates Table** (explicitly calling out `ocelot.json`, `SharedConfig/*`, `MDMBU.Tests.sln`, BPMN deployment, Keycloak DEV writes, DB migrations, package versions, and shared public APIs per HB 19 rule 7).
5. **Detailed Phase-by-Phase Execution Specs:** for EACH phase list:
   - Exact files to create / edit
   - Standards rules enforced in this phase
   - Unit / contract / wire-string tests to write
   - Exact **"Done When"** build, test, and manual verification evidence required before moving to the next phase
   - Suggested PR boundary
6. **Non-Functional Safety Checklist** (Logging hygiene, Error handling, Transactions, Hangfire retries, GIS disposal, Zero secrets).
7. **`## Checked vs Assumed` table** + update `stages.plan-implementation` & promote to `docs/services/<ServiceName>/implementation-prompt-plan.md` once approved (`service-manifest.yaml` + `run-metrics.yaml`).

---

## Output Format to Developer

Present:
1. **Executive Summary** (number of phases, PR checkpoints, human-approval gates, and any remaining Phase 0 blockers).
2. Inline preview of the **Mermaid phase flowchart** and **Full-Stack Completeness Matrix**.
3. Path to `.saqifa-work/<service-slug>/07-implementation-plan.md`.
4. Clear prompt asking whether the developer wants to start implementing **Phase 1** now (remember: implement strictly one phase at a time, stopping for review after each phase!).
5. The explicit **Next Skill Handoff** block below.

---

## Next Skill Handoff

End your response with:

> ### Next Step
> Full-Stack Implementation Plan is ready in `.saqifa-work/<service-slug>/07-implementation-plan.md`.
> Run **`/saqifa-skills:implement-phase`** next to execute **Phase 1** (and then each subsequent phase one at a time, stopping at every review gate and opening a PR every 2–3 phases). Once implemented on DEV, run **`/saqifa-skills:verify-and-debug`**.
