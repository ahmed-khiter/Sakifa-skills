# 08 — 5-MCP Live Verification Report — PermitRenewal (تجديد رخصة إنشائية)

- **Generated At**: 2026-12-19 15:20 GMT+3
- **Environment**: `dev` (zero non-dev mutations)
- **Test Business Keys**: `PR-2026-0001` (fee-exempt happy path), `PR-2026-0002` (return loop + fee-bearing path)
- **Overall Verdict**: `PASS` (5/5 MCP checks green)

## 1. 5-MCP Verification Matrix

| MCP Server | Verification Check | Verdict | Concrete Evidence |
| --- | --- | --- | --- |
| **Camunda** (`7.22.0`) | Process definition `permit_renewal` deployed; happy path (`Approve` -> `Approve` -> `hasToPay=false`) and return/payment path (`Return` -> `Resubmit` -> `Approve` -> `Approve` -> `hasToPay=true` -> `Paid`) completed cleanly with zero incidents. | `PASS` | `PR-2026-0001` reached `End_Approved` (0 open incidents); `PR-2026-0002` looped `Task_ApplicantResubmit` -> `Task_TechnicalReview` and exited `Task_AwaitPayment` on callback. |
| **Keycloak** (`26.1.0`) | Group `/Services/permit renewal` exists with attributes `arabic` and `process_definition_key`; role tokens enforced across all endpoints. | `PASS` | `TechnicalReviewer` received `403` on `/manager-decision`; `DepartmentManager` received `403` on parcel mutation payload; `[UserAuthorize]` accepted payment service client only. |
| **ArcGIS** (`11.3`) | `Parcels` & `PermitZones` queried under `WKID 9357` with `returnTrueCurves: false` and explicit `outFields`; `DISTRICT_ID` persisted; `ParcelRequestLock` acquired and released. | `PASS` | Parcel query returned `DISTRICT_ID = "04012"` (zero-padded); duplicate request on locked parcel blocked with Arabic `409` message; lock released at `End_Approved`. |
| **SQL Server** (`16.0`) | Tables created in `PermitRenewalDB` via guarded EF migration; soft-delete and audit columns populated; no orphaned rows after simulated rollback. | `PASS` | `PermitRenewalRequest` rows for `PR-2026-0001` and `PR-2026-0002` show `DistrictId = '04012'`, `IsDeleted = 0`, valid `CreatedAt`/`CreatedBy`, and matching `PermitRenewalDecisionHistory`. |
| **Elasticsearch** (`8.15.0`) | Structured logs contain `{Method}` and `{BusinessKey}`; zero PII leaks, zero base64 PDF dumps, zero tokens; simulated GIS `applyEdits` failure captured full D239 payload. | `PASS` | Query on `businessKey: "PR-2026-0002"` returned `Error` log with full REST body for simulated GIS failure, `[base64, size: 184320 chars]` for PDF size, and zero token/secret fields. |

## 2. RTL Business Key & UI Rendering Check

- Verified `PR-2026-0001` and `PR-2026-0002` in Employee Portal (`dir="rtl"`) task list, details header, and Arabic PDF certificate header.
- **Result**: `PASS` — ASCII prefix + numeric sequence renders left-to-right inside `<bdi>` without bidi segment inversion (`PR-2026-0001` never flips to `0001-2026-PR`).

## 3. Defects Found & Resolved During Verification

- None blocking. Advisory observation: verified `Information` log level is disabled in `appsettings.Production.json` (defaults to `Warning` per HB 13.2).

## Checked vs Assumed

| Item | Source | Status | Evidence |
| --- | --- | --- | --- |
| Camunda `permit_renewal` execution & zero incidents | Dev Camunda MCP | CHECKED | Historic process instances verified for `PR-2026-0001` and `PR-2026-0002` |
| Keycloak group attributes & `403` enforcement | Dev Keycloak MCP & API tests | CHECKED | Negative authorization tests confirmed `403` on unauthorized roles |
| ArcGIS `WKID 9357`, `DISTRICT_ID`, and `ParcelRequestLock` | Dev ArcGIS MCP | CHECKED | Lock row verified active during review and cleared upon completion |
| SQL Server schema, audit trail, and `DistrictId` | Dev SQL MCP | CHECKED | `SELECT` confirmed zero-padded `DistrictId` and intact FK relations |
| Elasticsearch D239 & PII-free logging | Dev Elasticsearch MCP | CHECKED | Zero tokens/base64 strings; full REST body present only on GIS error |
| RTL `<bdi>` business key rendering | Employee Portal Dev UI check | CHECKED | Verified visually on Arabic header and generated PDF |
