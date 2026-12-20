---
name: design-gis
description: Design ArcGIS backend and Angular GIS integration for a Saqifa / MBMU service. Inspects live DEV ArcGIS services, layers, fields, coded-value domains, and ParcelRequestLock via GIS MCP, and enforces MBMU GIS rules (GISServerConfig, GISServicesConfig, IGISHelpers/IGISQuery/IGISImportExport, returnTrueCurves: false, explicit outFields, WKID 9357, DISTRICT_ID never DISTRICTCODE, SqlDistributedLockService, batch applyEdits, D239 full failure logging, Angular core/gis + disposal). Use after design-iam.
---

# Design GIS — ArcGIS Layers, Spatial Contract, Parcel Locking & Angular Map

You are Stage 6 of the **Saqifa Delivery Pipeline**. Your job is to ground every GIS layer, field name, spatial query, edit payload, lock invariant, and Angular map interaction in live DEV ArcGIS metadata and strict MBMU GIS standards.

*(If Phase 0 explicitly locked that this service has ZERO GIS touchpoints, write a brief `06-gis-design.md` recording "No GIS touchpoints — confirmed in Phase 0" and hand off immediately to `/saqifa-skills:design-ui`.)*

Read first:
- **Deterministic Gate Check (MANDATORY):** Run `scripts/check-stage-gate.ps1 -WorkDir .saqifa-work/<service-slug> -Stage design-gis` first. If it exits non-zero (Phase 0 not LOCKED, missing `05-iam-design.md`, or ArcGIS `VERSION_BLOCKED`), **STOP immediately** — never silently continue.
- `.saqifa-work/<service-slug>/service-manifest.yaml`, `01-service-intake.md`, `02-phase-0-decision-log.md`, `03-database-design.md`
- `docs/standards/rules.md` (section 3 GIS Backend Rules & section 4 GIS Components)
- `docs/standards/gis.md` (if present in repo)
- `references/mcp-tool-map.md`
- `references/mbmu-standards-cheatsheet.md`
- `references/failure-and-resume-rules.md`

---

## Step 1: Live DEV ArcGIS Inspection (Strictly Read-Only)

Use the GIS MCP (`arcgis_*` or `gis_*` — see `references/mcp-tool-map.md`):
1. Check health/connection and REST version (`arcgis_server_info` on npm, or `gis_connection` / `gis_health` on NuGet). **Version Gate (`10.6+` REQUIRED):** If ArcGIS Server reports a version below `10.6`, mark ArcGIS **`NOT CHECKED` with the exact detected version**, set `mcpPreflight.arcgis.status: "VERSION_BLOCKED"` and `versionGatePassed: false` in `service-manifest.yaml`, and **BLOCK** GIS design until resolved. Never silently continue.
2. Browse service catalog (`gis_catalog` / `arcgis_list_services` / `gis_list_services`) to locate every MapServer / FeatureServer referenced in the SRS or sibling `appsettings.json`.
3. For EVERY target layer, inspect live metadata:
   - `arcgis_layer_info` / `gis_layer_info`: exact layer ID, geometry type (Point / Polyline / Polygon), spatial reference WKID, capabilities (Query / Create / Update / Delete), exact field names, SQL/ESRI types, lengths, nullable flags, and `OBJECTID` / `GLOBALID` fields.
   - `arcgis_list_domains` / `gis_list_domains` and `arcgis_distinct_values` / `gis_distinct_values`: exact coded-value domains so C# enums match live ArcGIS values.
4. Inspect the parcel lock layer (`ParcelRequestLock`, field `CURRENTREQUEST_ID`) via `gis_layer_info` / `gis_check_locks` if the service locks parcels.
5. Record every mismatch between the SRS and live DEV ArcGIS (missing fields, wrong field names, wrong geometry type, unexpected WKID, missing edit capabilities) — NEVER silently invent field names!

---

## Step 2: Enforce MBMU GIS Non-Negotiables

Every backend and frontend GIS blueprint MUST satisfy ALL of the following:

### Backend GIS (C# / Core.GIS)
1. **Configuration Only — Zero Hardcoding:**
   - Shared ArcGIS server/proxy settings bind from `GISServerConfig`.
   - Service-owned layer URLs/IDs bind from `GISServicesConfig`.
   - NEVER hardcode ArcGIS URLs, `esriproxy` URLs, or layer IDs in controllers/services.
2. **Reuse `Core.GIS` Helpers:**
   - Always build on `IGISHelpers`, `IGISQuery`, `IGISImportExport`, `IRequestBasedGISService`, and `IFeatureLocking` before adding new GIS HTTP code.
3. **Query Method Selection & Safety:**
   - Existence / count ONLY -> `Layer_QueryCountAsync`.
   - Attribute reads -> `Layer_Query_AsJSON` + `IGISHelpers.LayerJson_ToApplyEditFeature`, read via `GetAttribute` / `GetAttributeAsInt`, with `returnGeometry: false`.
   - Real NTS geometry (extent, spatial intersection) -> `IGISQuery.Layer_QueryAsync<Feature>` **ALWAYS with `returnTrueCurves: false`** (the NTS parser crashes on true-curve geometries!).
   - **Explicit `outFields` ALWAYS** — NEVER `"*"` unless copying a full feature verbatim.
4. **Spatial Reference & District Contract:**
   - Default WKID: **9357** (KSA-GRF17, read from configuration; `32637` and `4326` also supported).
   - District identifier: **`DISTRICT_ID`** (string, zero-padded, unique). **NEVER store, query as unique key, or send `DISTRICTCODE`** (not unique!).
5. **Parcel Locking, Batch Edits & Transaction Boundaries:**
   - Guard concurrent spatial edits with `SqlDistributedLockService` (golden example: `src/Services/UpdateApprovedPlanned/Services/Helpers/Locking/SqlDistributedLockService.cs`) AND the parcel lock layer (`ParcelRequestLock`).
   - Unlock parcels on EVERY terminal path (final approval, rejection, cancellation, rollback).
   - **Batch edits:** Never call `applyEdits` in a per-item loop; group multi-feature / multi-layer edits per `docs/standards/gis.md`.
   - **Transaction Order (HB 7.8):** Commit DB state **BEFORE** calling ArcGIS edits; record outcome and design an explicit compensation / retry path if ArcGIS fails.
   - **Long GIS / GP Operations (HB 7.9):** Offload to an idempotent Hangfire job (golden example: `FinalizeUpdateGISBackgroundJob.cs`) with `[AutomaticRetry(Attempts = 0)]` on the **interface** method.
   - **GIS REST Failure Logging Exception (D239):** On GIS REST failures (`applyEdits`, `copy`), log the **full request payload and full response uncut** so operators can replay the edit manually.

### Frontend GIS (Angular 13 / ArcGIS JS API 4.23.7)
1. Reuse `src/Web/ClientApp/src/app/core/gis` and `src/Web/ClientApp/src/app/shared/components/maps` (including `map-calcite`).
2. Read all runtime GIS settings from `ConfigurationsService.configuration.GisConfigurations` (preserve legacy key `ServerConfiguations` — do NOT rename).
3. Explicitly destroy/dispose `MapView`, layers, sketch/draw widgets, event handles, and RxJS subscriptions in `ngOnDestroy`.
4. Arabic-only RTL labels, popups, and map legends directly in templates/components (no i18n engine).

---

## Step 3: Write the GIS Design Artifact

Create `.saqifa-work/<service-slug>/06-gis-design.md` containing:
1. **Timestamp** (`YYYY-MM-DD HH:mm GMT+3`) & Live DEV ArcGIS Inspection Summary (including any SRS-vs-DEV schema discrepancies!).
2. **Mermaid `flowchart LR`** showing the end-to-end spatial dataflow (Angular Map -> Service -> `SqlDistributedLockService` -> DB Commit -> `Core.GIS` / Hangfire -> `ParcelRequestLock` -> Target FeatureServer -> Unlock/Compensate).
3. **Layer & Field Contract Table:**
   - `Config Key (GISServicesConfig) | Service / Layer Role | Operation (Read/Add/Update/Delete/Lock) | Geometry & WKID | Exact outFields | Coded Domains | Notes`
   - Explicitly confirm `DISTRICT_ID` usage and `returnTrueCurves: false`.
4. **Configuration Blueprint (`appsettings.json` structure with placeholder URLs — ZERO real internal IPs/tokens)** for `GISServerConfig`, `GISServicesConfig`, and Angular `GisConfigurations`.
5. **Backend `Core.GIS` + Locking + D239 Failure Logging + Hangfire Blueprint** (concise C# contracts and failure-compensation sequence).
6. **Angular Map Component Reuse & Disposal Checklist** (`core/gis` helpers reused, layers managed, `ngOnDestroy` cleanup checklist).
7. **`## Checked vs Assumed` table** + update `stages.design-gis` in `service-manifest.yaml` and `run-metrics.yaml`.

---

## Output Format to Developer

Present:
1. **Executive Summary** (layers verified on DEV, SRS-vs-DEV mismatches caught, locking strategy, Hangfire requirement, and Angular map reuse plan).
2. Inline preview of the **Mermaid spatial dataflow diagram** and **Layer Contract summary**.
3. Path to `.saqifa-work/<service-slug>/06-gis-design.md`.
4. The explicit **Next Skill Handoff** block below.

---

## Next Skill Handoff

End your response with:

> ### Next Step
> ArcGIS layer contracts, locking strategy, and backend/Angular GIS blueprints are saved in `.saqifa-work/<service-slug>/06-gis-design.md`.
> Run **`/saqifa-skills:design-ui`** next to produce the Amana / Saqifa UI & UX design blueprints for the Employee Portal and/or Citizen Portal before assembling the implementation plan.
