# Worked Example Run: `PermitRenewal` (End-to-End Walkthrough)

This walkthrough shows a complete, real-world run of the 12-step `saqifa-skills` pipeline using the repository's CI-verified fixture scenario (`tests/fixtures/sample-service/`).

---

## 0. Starting Inputs (From Business Analyst)

The developer receives 3 files (see [`tests/fixtures/sample-service/inputs/`](../tests/fixtures/sample-service/inputs/)):
1. **`srs-excerpt.md`** — Citizen/Engineering Office submits a construction permit renewal (`تجديد رخصة إنشائية`), reviewed by Technical Reviewer and Department Manager, with optional fee payment and final PDF certificate.
2. **`gis-layers.md`** — Lists `Parcels` and `PermitZones` plus parcel locking, and accidentally requests storing `DISTRICTCODE`.
3. **`business-draft.bpmn`** — Business flow draft that accidentally includes two `bpmn:parallelGateway` elements (forbidden by HB 11).

---

## 1. Stage 1 — `/saqifa-skills:start-service`

- Probes all 5 DEV MCPs (`camunda: 7.22.0`, `keycloak: 26.1.0`, `arcgis: 11.3`, `sql: 16.0`, `elasticsearch: 8.15.0`).
- Confirms `targetEnvironment: "dev"`, `nonDevDetected: false`, `readWriteOutsideDev: false`, and all version gates `PASS`.
- Creates:
  - [`01-service-intake.md`](../tests/fixtures/sample-service/expected-work/01-service-intake.md)
  - [`service-manifest.yaml`](../tests/fixtures/sample-service/expected-work/service-manifest.yaml) (validated via `scripts/validate-manifest.ps1`)
  - [`run-metrics.yaml`](../tests/fixtures/sample-service/expected-work/run-metrics.yaml) (validated via `scripts/validate-metrics.ps1`)
- Initializes `promotions[]` with `PENDING` entries for `phase-0-decision-log.md`, `implementation-prompt-plan.md`, `AGENTS.md`, and `user-guide-ar.md`.

---

## 2. Stage 2 — `/saqifa-skills:grill-srs` (Phase 0 Gate)

- **Gate check:** `scripts/check-stage-gate.ps1 -Stage grill-srs` -> `PASS`.
- **Silent DEV cross-check BEFORE asking:**
  - Catches `bpmn:parallelGateway` violation against HB 11 in `business-draft.bpmn`.
  - Catches `DISTRICTCODE` violation in `gis-layers.md` (must use zero-padded `DISTRICT_ID`).
  - Verifies `/Services/permit renewal` does not exist yet on DEV Keycloak.
- **Grills one question at a time** and generates:
  - [`02-ba-clarification-brief.md`](../tests/fixtures/sample-service/expected-work/02-ba-clarification-brief.md) (`Q-001` BA on parallel review -> sequential/looping task, `Q-002` GIS on `DISTRICT_ID` & lock release, `Q-003` Security on engineering-office read scope).
- Once stakeholders reply:
  - Records `D-001`, `D-002`, `D-003` in `service-manifest.yaml` and sets `phase0.status: "LOCKED"`.
  - Writes [`02-phase-0-decision-log.md`](../tests/fixtures/sample-service/expected-work/02-phase-0-decision-log.md) and **promotes** it to `docs/services/PermitRenewal/phase-0-decision-log.md`.

> *Proof of deterministic enforcement:* Attempting to run `design-db` while `phase0.status` is still `DRAFT` is deterministically rejected by `check-stage-gate.ps1` with exit code `2`.

---

## 3. Stages 3–7 — Architecture & UI Design Blueprints

Each stage runs `check-stage-gate.ps1` first, cross-checks live DEV / codebase standards, writes its Mermaid diagram + blueprint + `## Checked vs Assumed` table, and updates `service-manifest.yaml` & `run-metrics.yaml`:
- **Stage 3 (`design-db`):** [`03-database-design.md`](../tests/fixtures/sample-service/expected-work/03-database-design.md) — Mermaid `erDiagram`, PascalCase tables, `IsDeleted`/`DeletedAt`, audit trail, guarded `Up` + commented `Down`, `CreateExecutionStrategy()`.
- **Stage 4 (`design-workflow`):** [`04-workflow-design.md`](../tests/fixtures/sample-service/expected-work/04-workflow-design.md) — Replaces parallel gateways with HB 11 compliant exclusive gateways (`${decision == 2}`), `DecisionStatusEnum`, `hasToPay`/`hasAlreadyPayedInvoice`, `formKey="details"`, preview-only Camunda validation.
- **Stage 5 (`design-iam`):** [`05-iam-design.md`](../tests/fixtures/sample-service/expected-work/05-iam-design.md) — `/Services/permit renewal` (`arabic`, `process_definition_key`), role children, `Groups.cs`, `[GroupAuthorize]`, `HasReadAccess`/`HasEditAccess`.
- **Stage 6 (`design-gis`):** [`06-gis-design.md`](../tests/fixtures/sample-service/expected-work/06-gis-design.md) — `GISServicesConfig`, `WKID 9357`, `DISTRICT_ID`, `returnTrueCurves: false`, explicit `outFields`, `ParcelRequestLock`, D239 uncut failure logging, Angular `ngOnDestroy` disposal.
- **Stage 7 (`design-ui`):** [`07-ui-design.md`](../tests/fixtures/sample-service/expected-work/07-ui-design.md) — Amana / Saqifa UI & UX blueprints for both Employee Portal (`ux2025` 2-column layout, shared primitives, `text-start`/`text-end`, no `ngb-pagination`) and Citizen Portal (C2-A Figma 2-column vertical stepper, MVC BFF, `statuses_request.css`, no `.card-body` / bare `.success`/`.danger`/`.alert`, self-hosted `TheSansArabPlain`, WCAG 2.2 AA).

---

## 4. Stages 8–9 — Plan & Gated Implementation

- **Stage 8 (`plan-implementation`):** [`08-implementation-plan.md`](../tests/fixtures/sample-service/expected-work/08-implementation-plan.md) — 6 vertical gated phases covering DB, BusinessShared, API, GIS/PDF/Payments, Ocelot + Angular Saqifa RTL UI, and Tests, with explicit Human-Approval Gates. Promoted to `docs/services/PermitRenewal/implementation-prompt-plan.md`.
- **Stage 9 (`implement-phase`):** Executes one phase at a time with tests + build verification, writing real `Done When` evidence into `08-implementation-plan.md` and stopping at each gate.

---

## 5. Stages 10–12 — Verify, Handoff & Automated PR Audit

- **Stage 10 (`verify-and-debug`):** [`09-verification-report.md`](../tests/fixtures/sample-service/expected-work/09-verification-report.md) — Traces smoke-test request across Camunda, SQL, Keycloak, ArcGIS, and Elasticsearch (`5/5 PASS`).
- **Stage 11 (`handoff-and-guides`):** Produces [`10-developer-handoff-and-runbook.md`](../tests/fixtures/sample-service/expected-work/10-developer-handoff-and-runbook.md) (Part A promoted to `docs/services/PermitRenewal/AGENTS.md`) and [`11-user-guide-ar.md`](../tests/fixtures/sample-service/expected-work/11-user-guide-ar.md) (promoted to `docs/services/PermitRenewal/user-guide-ar.md`).
- **Stage 12 (`prepare-pr`):** Runs `audit-pr.ps1 -BaseRef origin/production -WorkDir .saqifa-work/permit-renewal`:
  - First run caught `1` blocking finding (fixed before PR) and `1` advisory finding (recorded in `run-metrics.yaml`).
  - Second run returned `READY_FOR_PR` (exit code `0`) and generated [`12-pr-audit-and-description.md`](../tests/fixtures/sample-service/expected-work/12-pr-audit-and-description.md).

---

## 6. Re-Running This Eval Yourself

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\validate-eval-fixture.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\tests\test-audit-pr.ps1
```
