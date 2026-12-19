# 06 — GIS & ArcGIS Design — PermitRenewal (تجديد رخصة إنشائية)

- **Generated At**: 2026-12-19 13:45 GMT+3
- **ArcGIS Enterprise Version**: `11.3` (Dev) | **ArcGIS JS API**: `4.23.7`
- **Spatial Reference**: `WKID 9357` (Municipality Projected Coordinate System)
- **District Contract**: `DISTRICT_ID` (zero-padded unique string) — `DISTRICTCODE` explicitly banned (`D-002`)

## 1. Spatial Architecture & Data Flow

```mermaid
flowchart LR
    UI["Employee & Citizen Portals\n(map-calcite + GisConfigurations)"] --> GW["Ocelot Gateway\n/permit-renewal"]
    GW --> SVC["PermitRenewalService\n(IGISQuery + IFeatureLocking)"]
    SVC --> CFG["GISServerConfig &\nGISServicesConfig"]
    SVC --> L1["ArcGIS Layer: Parcels\n(WKID 9357, DISTRICT_ID)"]
    SVC --> L2["ArcGIS Layer: PermitZones\n(WKID 9357, IS_ACTIVE=1)"]
    SVC --> LK["ParcelRequestLock\n(Acquire on Submit, Release on End)"]
    SVC -. "On applyEdits / copy failure (D239)" .-> LOG["Structured Error Log\n(Full REST payload + full response)"]
```

## 2. Configuration Binding (Zero Hardcoded URLs)

- **Shared server settings**: bound from `GISServerConfig` (`ServerBaseUrl`, `TokenUrl`, `PrintTaskUrl`, `ProxyUrl`).
- **Service-owned layer endpoints**: bound from `GISServicesConfig:PermitRenewal`:
  - `ParcelsLayerUrl`: `https://dev-gis.internal.example/arcgis/rest/services/Cadastre/MapServer/0`
  - `PermitZonesLayerUrl`: `https://dev-gis.internal.example/arcgis/rest/services/Permits/MapServer/3`
- **Angular portal**: reads layer URLs and proxy settings solely from `ConfigurationsService.configuration.GisConfigurations`.

## 3. Query & Field Rules (`Core.GIS`)

| Operation | Core.GIS Helper | `returnGeometry` | `returnTrueCurves` | Explicit `outFields` |
| --- | --- | --- | --- | --- |
| Parcel existence check | `IGISQuery.Layer_QueryCountAsync` | `false` | `false` | *(count only)* |
| Read parcel attributes | `IGISQuery.Layer_Query_AsJSON` | `false` | `false` | `OBJECTID,PARCEL_NO,PLAN_NO,DISTRICT_ID,AREA_SQM` |
| Parcel boundary for zone intersection | `IGISQuery.Layer_QueryAsync<Feature>` | `true` | `false` | `OBJECTID,PARCEL_NO,DISTRICT_ID` |
| Active permit zone intersection | `IGISQuery.Layer_QueryAsync<Feature>` | `true` | `false` | `OBJECTID,ZONE_CODE,ZONE_NAME_AR,MAX_RENEWAL_MONTHS,IS_ACTIVE` |

- `outFields: "*"` is forbidden; every query enumerates only consumed columns.
- `returnTrueCurves: false` is mandatory on every `Layer_QueryAsync<Feature>` call so NetTopologySuite (NTS) never crashes on curved parcel edges.
- `DISTRICTCODE` from `inputs/gis-layers.md` is rejected and replaced with `DISTRICT_ID` (`GetAttribute("DISTRICT_ID")`).

## 4. Parcel Locking & Failure Logging (D239)

- **Locking**: Call `IFeatureLocking` to create a `ParcelRequestLock` keyed by `(ParcelNumber, PlanNumber, BusinessKey)` immediately after committing the initial request row. Release the lock on `End_Approved` or `End_Rejected`.
- **D239 Logging Exception**: On any ArcGIS REST failure (`applyEdits` or layer `copy`), log the **full request payload and full response body without truncation** at `Error` level alongside `{Method}` and `{BusinessKey}` so GIS operators can replay the edit manually via REST. Never log ArcGIS credentials or tokens.

## 5. Employee Portal Angular Cleanup (`ngOnDestroy`)

- Reuse shared `map-calcite` (`src/Web/ClientApp/src/app/shared/components/maps`) and `core/gis` helpers.
- In `PermitRenewalMapComponent.ngOnDestroy()`, explicitly remove temporary `GraphicsLayer` instances, cancel active `watchUtils` handles, and call `mapView.destroy()` to prevent WebGL memory leaks.

## Checked vs Assumed

| Item | Source | Status | Evidence |
| --- | --- | --- | --- |
| `Parcels` & `PermitZones` schema & `WKID 9357` | Dev ArcGIS MCP (`11.3`) | CHECKED | Confirmed `DISTRICT_ID` string column and spatial reference `9357` on both layers |
| `DISTRICTCODE` replaced by `DISTRICT_ID` | Phase 0 `D-002` & `rules.md` | CHECKED | Zero references to `DISTRICTCODE` in queries, DTOs, or SQL |
| `returnTrueCurves: false` & explicit `outFields` | `mbmu-gis-arcgis` skill & `rules.md` | CHECKED | Applied to all 4 spatial queries above |
| `ParcelRequestLock` lifecycle | `IFeatureLocking` & `SplitAndMerge` | CHECKED | Acquired post-commit on submission; released on terminal end events |
| D239 full REST error logging & `ngOnDestroy` disposal | `rules.md` Sec 3 & Sec 4 | CHECKED | Documented in both backend service boundary and Angular component contract |
