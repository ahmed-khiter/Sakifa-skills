# 01 — Service Intake & Preflight — PermitRenewal (تجديد رخصة إنشائية)

- **Generated At**: 2026-12-19 09:30 GMT+3
- **Service**: `PermitRenewal` (`slug: permit-renewal`, Arabic: `تجديد رخصة إنشائية`)
- **Process Definition Key**: `permit_renewal`
- **Service ID**: `142` | **Gateway Prefix**: `/permit-renewal` | **Dev Port**: `5142`
- **Branch**: `feature/PermitRenewal/4821-initial-service` | **Work Item**: `AB#4821`
- **Reference Sibling**: `SplitAndMerge` | **Mode**: `new-service`

## 1. Preflight — 5-MCP Connectivity & Status

| MCP Server | Status | Variant | Environment | Mode | Detected Version | Min Required | Version Gate |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Camunda | `OK` | `npm` | `dev` | `read-write` | `7.22.0` | `7.15` | PASS |
| Keycloak | `OK` | `npm` | `dev` | `read-write` | `26.1.0` | `21.0` | PASS |
| ArcGIS | `OK` | `npm` | `dev` | `read-only` | `11.3` | `10.6` | PASS |
| SQL Server | `OK` | `nuget` | `dev` | `read-write` | `16.0` | `13.0` | PASS |
| Elasticsearch | `OK` | `npm` | `dev` | `read-only` | `8.15.0` | `7.0` | PASS |

## 2. Environment Safety Check

- **Target Environment**: `dev`
- **Non-Dev Detected**: `false`
- **Read-Write Outside Dev**: `false`
- **Human Confirmation Required**: `false` (all 5 MCP endpoints resolve strictly to Dev instances; no Stage or Production hostnames detected).

## 3. Version Gates Check

- All 5 MCP servers meet or exceed minimum supported versions (`Camunda >= 7.15`, `Keycloak >= 21.0`, `ArcGIS >= 10.6`, `SQL >= 13.0`, `Elasticsearch >= 7.0`).
- **Overall Gate Verdict**: `PASS` — cleared to proceed to `grill-srs`.

## 4. Capability Matrix

- `workflow`: `true` (Camunda 7 BPMN `permit_renewal`)
- `identity`: `true` (Keycloak `/Services/permit renewal`)
- `gis`: `true` (`Parcels`, `PermitZones`, `ParcelRequestLock`)
- `data`: `true` (SQL Server `PermitRenewalDB` via EF Core)
- `integrations`: `true` (Payment, InvoiceCalculator, HolidayCheckingService, SMS)
- `reports`: `true` (Draft `مسودة` & Final signed PDF certificate)
- `jobs`: `false` (no Hangfire recurring or deferred jobs required in Phase 1)

## 5. Promotion Plan

| Source Artifact | Target Repository Path | Approval Gate |
| --- | --- | --- |
| `02-phase-0-decision-log.md` | `docs/services/PermitRenewal/phase-0-decision-log.md` | Phase 0 Lock |
| `07-implementation-plan.md` | `docs/services/PermitRenewal/implementation-prompt-plan.md` | Implementation Plan Approval |
| `09-developer-handoff-and-runbook.md` | `docs/services/PermitRenewal/AGENTS.md` | Verification Sign-off |
| `10-user-guide-ar.md` | `docs/services/PermitRenewal/user-guide-ar.md` | Business & UAT Sign-off |

## Checked vs Assumed

| Item | Source | Status | Evidence |
| --- | --- | --- | --- |
| 5-MCP dev connectivity & versions | Live MCP Preflight probes | CHECKED | All 5 returned `OK` with passing version gates (`7.22.0`, `26.1.0`, `11.3`, `16.0`, `8.15.0`) |
| Environment isolation (`dev` only) | MCP connection metadata | CHECKED | `nonDevDetected: false`, `readWriteOutsideDev: false` |
| Service ID `142` & port `5142` free | `AmanaServiceRecords` & Ocelot dev config | CHECKED | No collision with existing service IDs or local ports |
| Reference sibling `SplitAndMerge` | `docs/services/SplitAndMerge/AGENTS.md` | CHECKED | Matches GIS + parcel lock + PDF + payment pattern |
| No Hangfire background jobs needed | `inputs/srs-excerpt.md` | ASSUMED | SRS describes synchronous fee callback and immediate PDF generation; confirm during `grill-srs` |
