# 02 — Phase 0 Decision Log — PermitRenewal (تجديد رخصة إنشائية)

- **Generated At**: 2026-12-19 11:00 GMT+3
- **Phase 0 Status**: `LOCKED`
- **Locked At**: `2026-12-19 11:00 GMT+3`
- **Approved By**: `Product, GIS & Security Owners`
- **Promoted Target**: `docs/services/PermitRenewal/phase-0-decision-log.md`

## 1. Resolved Clarification Summary

| ID | Owner | Status | Resolution Summary |
| --- | --- | --- | --- |
| `Q-001` | BA | `RESOLVED` | Replaced prohibited `parallelGateway` with single `Technical Review` user task + compliance checklist + looping `Applicant Resubmit` task. |
| `Q-002` | GIS | `RESOLVED` | Replaced non-unique `DISTRICTCODE` with zero-padded unique string `DISTRICT_ID` under `WKID 9357`. |
| `Q-003` | Security | `RESOLVED` | Enforced `HolidayCheckingService` on all Engineering Office submit/resubmit endpoints; restricted Department Manager to decision-only edits. |

## 2. Locked Decisions

### `D-001` — Workflow Pattern (HB 11 Parallel-Gateway -> Looping-Task Resolution)
- **Domain**: `workflow` | **Owner**: `Product Owner` | **Decided At**: `2026-12-19 11:00 GMT+3`
- **Decision**: Eliminate `bpmn:parallelGateway` from `permit_renewal.bpmn`. Use an HB 11-compliant sequential flow: `Start` -> `TechnicalReview` (with compliance checklist) -> exclusive gateway on `decision` (`${decision == 2}` Approve -> `ManagerApproval`; Return -> `ApplicantResubmit` looping back to `TechnicalReview`; Reject `100` -> `End_Rejected`). After `ManagerApproval` (`${decision == 2}`), evaluate `hasToPay` / `hasAlreadyPayedInvoice` to branch to `AwaitPayment` or directly to `End_Approved`.
- **Rationale**: HB 11 bans parallel/inclusive gateways, sub-processes, and timer/boundary events; deterministic exclusive gateways keep Camunda state simple and recoverable.

### `D-002` — GIS District & Spatial Contract (`DISTRICTCODE` -> `DISTRICT_ID` Resolution)
- **Domain**: `gis` | **Owner**: `GIS Owner` | **Decided At**: `2026-12-19 11:00 GMT+3`
- **Decision**: Read and store `DISTRICT_ID` (`nvarchar(20)`, zero-padded unique string) from `Parcels` under `WKID 9357`; ban `DISTRICTCODE` everywhere. All ArcGIS feature queries use `returnTrueCurves: false` and explicit `outFields`. Lock parcels using `ParcelRequestLock` via `IFeatureLocking`. Log full GIS REST request/response payloads on `applyEdits`/copy failure per D239.
- **Rationale**: `DISTRICTCODE` collides across municipalities; NTS geometry parsing fails on true curves; D239 requires lossless payloads for manual REST replay.

### `D-003` — IAM Group Hierarchy & Access Enforcement
- **Domain**: `security` | **Owner**: `Security Owner` | **Decided At**: `2026-12-19 11:00 GMT+3`
- **Decision**: Create Keycloak group `/Services/permit renewal` with attributes `arabic = تجديد رخصة إنشائية` and `process_definition_key = permit_renewal` and child roles (`TechnicalReviewer`, `DepartmentManager`, `Admin`). Protect endpoints with `[GroupAuthorize]` and check `HasReadAccess`/`HasEditAccess` per request. Enforce `HolidayCheckingService` for Engineering Office submissions and resubmissions; block parcel edits during Manager approval.
- **Rationale**: Enforces least privilege, prevents cross-request IDOR, and maintains consistent working-hours controls for engineering offices.

## Checked vs Assumed

| Item | Source | Status | Evidence |
| --- | --- | --- | --- |
| `Q-001` resolution & `D-001` sign-off | Product Owner approval (`2026-12-19 10:55 GMT+3`) | CHECKED | Recorded in `service-manifest.yaml` under `openQuestions` and `lockedDecisions` |
| `Q-002` resolution & `D-002` sign-off | GIS Owner approval (`2026-12-19 10:58 GMT+3`) | CHECKED | Verified `DISTRICT_ID` field and `WKID 9357` via Dev ArcGIS MCP |
| `Q-003` resolution & `D-003` sign-off | Security Owner approval (`2026-12-19 11:00 GMT+3`) | CHECKED | Confirmed group attributes and `HolidayCheckingService` scope |
| Remaining open blocking questions | `service-manifest.yaml` | CHECKED | `0` open blocking questions; `phase0.status = LOCKED` |
