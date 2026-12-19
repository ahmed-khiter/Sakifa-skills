# GIS Layer Request — PermitRenewal (تجديد رخصة إنشائية)

- **Requested By**: Business Analysis Team
- **Target Environment**: Dev ArcGIS Enterprise
- **Date**: 2026-12-19 09:05 GMT+3

## 1. Required Map Layers

| Layer Name | Usage | Requested Fields | Spatial Reference |
| --- | --- | --- | --- |
| `Parcels` | Locate parcel by parcel number/plan number, validate boundary, and read district code | `OBJECTID`, `PARCEL_NO`, `PLAN_NO`, `DISTRICTCODE`, `AREA_SQM` | Municipality projected coordinate system (confirm WKID with GIS team) |
| `PermitZones` | Intersect selected parcel geometry with active permit zoning overlay to determine renewal eligibility | `OBJECTID`, `ZONE_CODE`, `ZONE_NAME_AR`, `MAX_RENEWAL_MONTHS`, `IS_ACTIVE` | Same as `Parcels` |

## 2. Spatial Operations Needed

1. **Parcel Lookup & Validation**:
   - Query `Parcels` to verify parcel existence and read `PARCEL_NO`, `PLAN_NO`, and `DISTRICTCODE` into the renewal request record.
2. **Permit Zone Intersection**:
   - Check intersection of the parcel geometry against `PermitZones` (`IS_ACTIVE = 1`) to retrieve `ZONE_CODE` and `MAX_RENEWAL_MONTHS`.
3. **Parcel Locking**:
   - Lock the selected parcel when a `PermitRenewal` request is submitted so two active renewal requests cannot target the same parcel simultaneously. Release the lock on final approval, rejection, or cancellation.
4. **Map Display**:
   - Show the parcel and overlapping permit zone in the Employee Portal review screen with print support.

## 3. Notes from BA

- Please confirm the exact layer URLs in `GISServicesConfig` and confirm whether `DISTRICTCODE` should be persisted as an integer or string in SQL.
