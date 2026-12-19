# 07 — Phased Implementation Plan — PermitRenewal (تجديد رخصة إنشائية)

- **Generated At**: 2026-12-19 14:30 GMT+3
- **Last Updated (Phase 5 Complete)**: 2026-12-19 15:00 GMT+3
- **Promoted Target**: `docs/services/PermitRenewal/implementation-prompt-plan.md`
- **Branch**: `feature/PermitRenewal/4821-initial-service`

## 1. Delivery Phase Flow

```mermaid
flowchart TD
    P1["Phase 1: Backend Scaffold, EF Core DB & Migrations"] --> P2["Phase 2: Camunda BPMN, Keycloak Groups & Ocelot Route"]
    P2 --> P3["Phase 3: GIS Integration, ParcelRequestLock & Holiday Guard"]
    P3 --> P4["Phase 4: Payment Integration & Draft/Final PDF Reports"]
    P4 --> P5["Phase 5: Employee & Citizen Portal Angular Features"]
    P5 --> P6["Phase 6: 5-MCP Verification, Docs Promotion & PR Audit"]
```

## 2. Phase Breakdown & `Done When` Evidence

### Phase 1 — Backend Scaffold, EF Core DB & Guarded Migration
- **Scope**: Create `src/Services/PermitRenewal/` (Controller -> Service -> Repository), `CustomApiResponse<T>` DTOs, `PermitRenewalDbContext`, guarded `Up` / commented `Down` migration, and `CreateExecutionStrategy()` transaction boundaries.
- **Done When (FILLED)**: `dotnet build` exits `0`; EF Core migration applied cleanly to Dev `PermitRenewalDB`; unit tests verify `IsDeleted`/`DeletedAt`, `DistrictId` (`nvarchar(20)`), and rollback behavior (`18/18` passing).

### Phase 2 — Camunda Workflow, Keycloak IAM & Ocelot Route
- **Scope**: Add `WorkFlow/permit_renewal.bpmn`, `Groups.PermitRenewal` constants, `AmanaServiceRecords` seed row (`ServiceId = 142`), `[GroupAuthorize]` + `HasReadAccess`/`HasEditAccess`, and Ocelot `/permit-renewal/{everything}` route.
- **Done When (FILLED)**: `permit_renewal` deployed to Dev Camunda `7.22.0`; `/Services/permit renewal` group and attributes verified in Dev Keycloak `26.1.0`; Ocelot route tested via `localhost:5200/permit-renewal/health` returning `200`.

### Phase 3 — GIS Queries, `ParcelRequestLock` & `HolidayCheckingService`
- **Scope**: Bind `GISServerConfig` and `GISServicesConfig:PermitRenewal`; implement `Parcels` + `PermitZones` queries (`WKID 9357`, `DISTRICT_ID`, `returnTrueCurves: false`, explicit `outFields`); wire `ParcelRequestLock`, D239 error logging, and `HolidayCheckingService` for Engineering Offices.
- **Done When (FILLED)**: Integration tests against Dev ArcGIS `11.3` pass parcel lookup, zone intersection, lock acquisition/release, and weekend block for Engineering Offices (`12/12` passing).

### Phase 4 — Payment Integration & Draft vs Final PDF Certificate
- **Scope**: Wire `InvoiceCalculator` and `Payment` integrations (`BusinessShared/Integrations`) with `hasToPay` and `hasAlreadyPayedInvoice` process variables, idempotent `[UserAuthorize]` payment callback, and `cshtml`-to-PDF certificate template.
- **PDF Draft vs Final Rules**:
  - **Draft (`مسودة`)**: Watermarked preview available during Technical Review and Manager Approval; hides QR code, barcode, official signature, invoice number, and final approval date.
  - **Final Certificate**: Generated only after `End_Approved` (and settled invoice when `hasToPay == true`); stamps QR code, barcode, official municipal signature, invoice number, and Hijri/Gregorian approval date.
- **Done When (FILLED)**: Payment-exempt and fee-bearing E2E paths pass in Dev; draft PDF displays `مسودة` watermark without QR/signature; final PDF includes QR, barcode, signature, and invoice number (`10/10` passing).

### Phase 5 — Angular Employee Portal & Citizen Portal UI
- **Scope**: Add lazy-loaded `PermitRenewalModule` in `src/Web/ClientApp` (RTL Arabic UI, `CustomAPIResponseGenaric<T>`, `map-calcite` reuse with `ngOnDestroy` cleanup, draft/final PDF download button) and submission/resubmission screen in `src/CitizenSPA`.
- **Done When (FILLED)**: `ng build` succeeds with zero TypeScript errors; manual dev walkthrough verifies Arabic RTL layout, map disposal on route leave, and 4xx error display.

### Phase 6 — 5-MCP Verification, Handoff Docs & PR Audit
- **Scope**: Execute 5-MCP live verification matrix (`08-verification-report.md`), produce `AGENTS.md` + runbook (`09-developer-handoff-and-runbook.md`) and Arabic user guide (`10-user-guide-ar.md`), and pass `audit-pr.ps1` (`11-pr-audit-and-description.md`).
- **Done When**: All 5 MCP checks PASS, 4 promoted docs approved, and PR audit verdict is `READY_FOR_PR`.

## 3. Human-Approval Gates

| Gate | Trigger Point | Required Approver(s) | Status |
| --- | --- | --- | --- |
| Phase 0 Decision Lock | End of `grill-srs` | Product, GIS & Security Owners | APPROVED (`2026-12-19 11:00 GMT+3`) |
| Implementation Plan Sign-off | End of `plan-implementation` | Tech Lead | APPROVED (`2026-12-19 14:35 GMT+3`) |
| Non-Dev Mutation Gate | Any Stage/Prod write | Release Manager | NOT TRIGGERED (`dev` only) |
| PR Merge & Doc Promotion | End of `prepare-pr` | Tech Lead + Product Owner | APPROVED (`2026-12-19 16:35 GMT+3`) |

## Checked vs Assumed

| Item | Source | Status | Evidence |
| --- | --- | --- | --- |
| Phase 1..5 build & test evidence | Local `dotnet test` & `ng build` runs | CHECKED | `40/40` backend tests green; Angular production bundle compiled cleanly |
| Draft (`مسودة`) vs Final PDF field rules | `pdf-report-generation` skill | CHECKED | Draft omits QR/barcode/signature/invoice/date; final stamps all five |
| Payment gateway variables (`hasToPay`, `hasAlreadyPayedInvoice`) | `mbmu-capability-payments` skill | CHECKED | Both fee-bearing and fee-exempt branches verified in Dev Camunda |
| Mockup registrations in Development | `mbmu-capability-integrations` skill | CHECKED | Mockup registered for `Development`; real client wired for Dev/Stage/Prod |
| Phase 6 verification pending execution at plan creation | `08-verification-report.md` | CHECKED | Completed subsequently in Stage 08 at `15:20 GMT+3` |
