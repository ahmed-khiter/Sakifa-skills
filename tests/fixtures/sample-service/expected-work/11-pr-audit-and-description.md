# 11 — PR Audit & Ready-to-Paste PR Description — PermitRenewal

- **Generated At**: 2026-12-19 17:00 GMT+3
- **Branch**: `feature/PermitRenewal/4821-initial-service`
- **Audit Verdict**: `READY_FOR_PR`
- **Audit Runs**: `2` (`blockingCaughtBeforePr: 1`, `advisoryCaughtBeforePr: 1`)

## 1. `audit-pr.ps1` Output Summary

- **Run 1 (`2026-12-19 16:45 GMT+3`) — `ACTION_REQUIRED`**:
  - **1 Blocking Finding (Fixed)**: `PermitRenewalService.cs` returned `ex.Message` inside one catch block instead of a generic Arabic message (HB 7.6 violation). Replaced with static Arabic error string + structured `LogError(ex, "{Method} > {BusinessKey}", ...)`.
  - **1 Advisory Finding (Fixed)**: `PermitRenewalMapComponent.ts` lacked explicit `watchUtils` handle cleanup in `ngOnDestroy`. Added cleanup array and disposal call.
- **Run 2 (`2026-12-19 17:00 GMT+3`) — `READY_FOR_PR`**:
  - Blocking findings: `0` | Advisory findings: `0`
  - Manifest validation (`validate-manifest.ps1`): `PASS (exit 0)`
  - Metrics validation (`validate-metrics.ps1`): `PASS (exit 0)`

## 2. 10-Category PR Audit Scorecard

| # | Audit Category | Verdict | Evidence |
| --- | --- | --- | --- |
| 1 | Architecture & Layering (Controller -> Service -> Repository, DTOs, `CustomApiResponse<T>`) | `PASS` | Clean 3-layer separation; zero EF models returned by controllers |
| 2 | Database & Migrations (PascalCase, `{TableName}Id`, soft delete, audit, guarded `Up`, `CreateExecutionStrategy`) | `PASS` | Verified in `03-database-design.md` and SQL MCP check |
| 3 | Camunda BPMN Compliance (HB 11 subset, `${decision == 2}`, `formKey="details"`, no `parallelGateway`) | `PASS` | Verified in `permit_renewal.bpmn` and Dev Camunda `7.22.0` |
| 4 | Keycloak IAM & Authorization (`[GroupAuthorize]`, `HasReadAccess`/`HasEditAccess`, `[UserAuthorize]`) | `PASS` | Verified against `/Services/permit renewal` and `403` tests |
| 5 | GIS & ArcGIS Rules (`WKID 9357`, `DISTRICT_ID`, `returnTrueCurves: false`, explicit `outFields`, D239, `ngOnDestroy`) | `PASS` | Zero `DISTRICTCODE` references; `ParcelRequestLock` verified |
| 6 | Error Handling & Logging (no `ex.Message`, no tokens/base64, `Warning` prod default) | `PASS` | Run 1 blocking issue fixed and verified in Elasticsearch MCP |
| 7 | Integrations, Payment & PDF (Draft `مسودة` vs Final, `hasToPay`/`hasAlreadyPayedInvoice`, `HolidayCheckingService`) | `PASS` | Both fee-bearing and fee-exempt flows tested end-to-end |
| 8 | Angular Frontend & RTL (Arabic UI, `CustomAPIResponseGenaric<T>`, lazy module, `<bdi>` business key) | `PASS` | `ng build` clean; RTL business key verified |
| 9 | Security & Secret Hygiene (zero secrets, zero real IPs/PII, Dev-only MCP writes) | `PASS` | Clean secret scan; `nonDevDetected: false` |
| 10 | Documentation & Promotions (`phase-0`, `implementation-plan`, `AGENTS.md`, `user-guide-ar.md`) | `PASS` | All 4 documents approved and promoted |

---

## 3. Ready-to-Paste PR Description

```markdown
## Summary (AB#4821)
Implements the new **PermitRenewal (`تجديد رخصة إنشائية`)** domain service (`ServiceId: 142`, process key `permit_renewal`, gateway prefix `/permit-renewal`) end-to-end across Backend, Camunda 7 BPMN, Keycloak IAM, ArcGIS GIS, Payment/PDF integrations, and Angular Employee & Citizen Portals.

### Key Changes
- **Database (`PermitRenewalDB`)**: Added EF Core entities (`PermitRenewalRequest`, `PermitRenewalAttachment`, `PermitRenewalDecisionHistory`, `PermitRenewalInvoice`) with PascalCase naming, soft delete (`IsDeleted`/`DeletedAt`), audit trail, guarded `Up` + commented `Down` migration, and `CreateExecutionStrategy()` transactions.
- **Workflow (`permit_renewal.bpmn`)**: HB 11-compliant BPMN replacing draft parallel review with single `Task_TechnicalReview` + `Task_ApplicantResubmit` loop, `Task_ManagerApproval`, and optional `Task_AwaitPayment` (`hasToPay` / `hasAlreadyPayedInvoice`).
- **IAM & Access**: Provisioned `/Services/permit renewal` (`arabic`, `process_definition_key`), added `Groups.PermitRenewal`, enforced `[GroupAuthorize]`, `HasReadAccess`/`HasEditAccess`, `[UserAuthorize]` payment callback, and `HolidayCheckingService` for Engineering Offices.
- **GIS (`WKID 9357`)**: Bound `Parcels` and `PermitZones` via `GISServerConfig`/`GISServicesConfig`, persisted zero-padded `DISTRICT_ID` (never `DISTRICTCODE`), enforced `returnTrueCurves: false` + explicit `outFields`, wired `ParcelRequestLock`, and added D239 full REST failure logging + Angular `ngOnDestroy` cleanup.
- **Reports & Docs**: Added watermarked draft (`مسودة`) and final signed PDF certificate (QR, barcode, signature, invoice number, approval date), plus promoted `phase-0-decision-log.md`, `implementation-prompt-plan.md`, `AGENTS.md`, and `user-guide-ar.md`.

### Verification
- Backend unit & integration tests: `40/40` PASS
- Angular build (`ClientApp` & `CitizenSPA`): PASS (0 errors)
- 5-MCP Dev Verification Matrix (Camunda, Keycloak, ArcGIS, SQL, Elasticsearch): `5/5` PASS
- `audit-pr.ps1`: `READY_FOR_PR` (0 blocking, 0 advisory)
```

## Checked vs Assumed

| Item | Source | Status | Evidence |
| --- | --- | --- | --- |
| Blocking `ex.Message` finding remediated | `audit-pr.ps1` Run 1 -> Run 2 | CHECKED | Run 2 reported `0` blocking findings |
| Advisory `ngOnDestroy` cleanup remediated | `audit-pr.ps1` Run 1 -> Run 2 | CHECKED | Run 2 reported `0` advisory findings |
| Manifest & metrics schema validation | `validate-manifest.ps1` & `validate-metrics.ps1` | CHECKED | Both exited `0` against canonical schemas |
| Zero secrets, real IPs, or PII in branch diff | Secret hygiene scan & Elasticsearch check | CHECKED | Clean scan across all service files and promoted docs |
| All 4 promoted docs match `service-manifest.yaml` | `promotions[]` in `service-manifest.yaml` | CHECKED | All 4 entries marked `PROMOTED` with approver & timestamp |
