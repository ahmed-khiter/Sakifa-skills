# 09 — Developer Handoff (`AGENTS.md`) & Deployment Runbook — PermitRenewal

- **Generated At**: 2026-12-19 16:00 GMT+3
- **Promoted Target (Part A)**: `docs/services/PermitRenewal/AGENTS.md`
- **Service**: `PermitRenewal` (`تجديد رخصة إنشائية`, ID `142`, key `permit_renewal`)

---

## Part A — Service Guide (`docs/services/PermitRenewal/AGENTS.md`)

### 1. Service Identity & Entry Points
- **Backend**: `src/Services/PermitRenewal/` (Controller -> Service -> Repository; port `5142`; Ocelot prefix `/permit-renewal`).
- **Workflow**: `src/Services/PermitRenewal/PermitRenewal.API/WorkFlow/permit_renewal.bpmn` (`permit_renewal`, strict HB 11 subset — no `parallelGateway`).
- **IAM**: Keycloak root `/Services/permit renewal` (`arabic = تجديد رخصة إنشائية`, `process_definition_key = permit_renewal`); constants in `BusinessShared/Authorization/Groups.cs` (`Groups.PermitRenewal`).
- **Portals**: `src/Web/ClientApp/src/app/features/permit-renewal/` (Employee Portal) and `src/CitizenSPA/src/app/features/permit-renewal/` (Citizen Portal).

### 2. Service-Specific Invariants (Never Violate)
1. **Workflow**: Never introduce `parallelGateway`, timers, or boundary events. Approval gateways must test `${decision == 2}` and validate decisions against `DecisionStatusEnum`. Payment branching uses `hasToPay` and `hasAlreadyPayedInvoice`.
2. **GIS**: Always read/store `DISTRICT_ID` (`nvarchar(20)`, zero-padded) under `WKID 9357`; never use `DISTRICTCODE`. Always pass `returnTrueCurves: false` and explicit `outFields`. Always acquire `ParcelRequestLock` post-commit on submit and release on terminal end events. Keep D239 full REST logging on GIS `applyEdits`/copy errors.
3. **Security**: Keep `[GroupAuthorize]` + `HasReadAccess`/`HasEditAccess` on all employee endpoints, `[UserAuthorize]` on `/payment-callback`, and `HolidayCheckingService` on all Engineering Office submit/resubmit endpoints. Department Managers may submit decision + remarks only.
4. **PDF**: Draft (`مسودة`) previews must omit QR, barcode, signature, invoice number, and approval date; only finalized certificates stamp them.
5. **Transactions**: Use `_context.Database.CreateExecutionStrategy()` with explicit `CommitAsync()` and guarded `Up` + commented `Down` EF migrations.

---

## Part B — Deployment Runbook (Dev -> Stage -> Production)

1. **Database**: Run guarded EF Core migration bundle against target `PermitRenewalDB` before starting the new container image.
2. **Keycloak**: Ensure `/Services/permit renewal` (with attributes `arabic` and `process_definition_key`) and child groups (`TechnicalReviewer`, `DepartmentManager`, `Admin`, `Applicant`) exist in target realm.
3. **Camunda**: Deploy `WorkFlow/permit_renewal.bpmn` via Camunda REST deployment endpoint and confirm version increment.
4. **Ocelot & CoreAPI**: Merge `/permit-renewal/{everything}` route in `ocelot.json` and seed `ServiceId = 142` in `AmanaServiceRecords`.
5. **Configuration**: Verify `GISServerConfig`, `GISServicesConfig:PermitRenewal`, `CamondaSettings`, `PaymentSettings`, and `Serilog:MinimumLevel = Warning` (no secrets in git).
6. **Smoke Test**: Verify `/permit-renewal/health`, submit one test request in Stage, confirm parcel lock + draft PDF + RTL business key, then reject/clean up.

## Part C — Promotion Checklist

- [x] `02-phase-0-decision-log.md` -> `docs/services/PermitRenewal/phase-0-decision-log.md` (Approved: Product, GIS & Security Owners)
- [x] `07-implementation-plan.md` -> `docs/services/PermitRenewal/implementation-prompt-plan.md` (Approved: Tech Lead)
- [x] `09-developer-handoff-and-runbook.md` (Part A) -> `docs/services/PermitRenewal/AGENTS.md` (Approved: Tech Lead)
- [x] `10-user-guide-ar.md` -> `docs/services/PermitRenewal/user-guide-ar.md` (Approved: Product Owner)

## Checked vs Assumed

| Item | Source | Status | Evidence |
| --- | --- | --- | --- |
| Service guide aligns with `docs/standards/rules.md` | `rules.md` & `02-phase-0-decision-log.md` | CHECKED | No rule relaxed; all 3 locked decisions (`D-001`..`D-003`) codified |
| Deployment sequence respects DB-first & zero-downtime | HB 10.2 & `03-database-design.md` | CHECKED | Guarded `Up` migration runs cleanly ahead of app startup |
| All 4 promotion targets follow repository conventions | `docs/services/README.md` | CHECKED | Paths match `docs/services/<ServiceName>/` standard |
| Stage/Prod secrets stored outside repository | `development-handbook.md` | CHECKED | Runbook references config keys only; zero secrets embedded |
