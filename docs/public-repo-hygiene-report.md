# Public-Repo Hygiene Report (Report Only -- No Files Rewritten)

**Generated:** 2026-12-19 GMT+3  
**Mode:** Audit & Report ONLY (no source files were modified).  
**Recommendation:** Keep `ahmed-khiter/Sakifa-skills` **Private** unless and until every `CRITICAL` and `HIGH` finding below is parameterized or replaced with generic placeholders.

---

## Executive Summary

- **Total canonical findings:** 405 across **44** canonical files (excluding 37 auto-synced copies under `skills/*/references/` which inherit canonical `references/` fixes automatically via `scripts/sync-skill-refs.ps1`).
- **Risk HIGH:** 239 finding(s)
- **Risk MEDIUM:** 166 finding(s)

### Findings by Category

| Category | Count |
|---|---:|
| Internal Service / Codebase Name | 147 |
| Internal Handbook / ADR Rule | 93 |
| Keycloak Realm / Org Brand | 92 |
| GIS WKID / Spatial Contract | 65 |
| Internal Branch / Bug Code | 8 |

---

## Recommended Parameterization Strategy (Before Any Public Release)

1. **Keep two layers cleanly separated:**
   - **Generic public core:** Pipeline structure, state manifest schema, stage gates, version gates, environment safety hard stops, and `audit-pr.ps1` framework.
   - **Private organization profile (`org-profile.yaml`):** Realm name, default WKID, district key field, reference siblings, service catalog table names, and handbook citations -- loaded from the consuming private repository rather than committed to a public skills repo.
2. **Zero secrets/IPs confirmed:** Check `CRITICAL` count above (must stay `0` even in a Private repo).

---

## Detailed Findings (`file:line` + Proposed Generic Replacement)

| Location (`file:line`) | Risk | Category | Matched Internal Detail(s) | Proposed Generic Replacement |
|---|---|---|---|---|
| `.claude-plugin/marketplace.json:4` | HIGH | Keycloak Realm / Org Brand | `MBMU, Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `.claude-plugin/marketplace.json:10` | HIGH | Keycloak Realm / Org Brand | `MBMU, Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `.claude-plugin/marketplace.json:15` | HIGH | Keycloak Realm / Org Brand | `MBMU, Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `.claude-plugin/plugin.json:4` | HIGH | Keycloak Realm / Org Brand | `MBMU, Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `.claude-plugin/plugin.json:8` | HIGH | Keycloak Realm / Org Brand | `Sakifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `.claude-plugin/plugin.json:9` | HIGH | Keycloak Realm / Org Brand | `Sakifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `.env.example:2` | HIGH | Keycloak Realm / Org Brand | `Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `.env.example:32` | HIGH | Keycloak Realm / Org Brand | `amana` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `.env.example:36` | HIGH | Keycloak Realm / Org Brand | `amana` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `plugin.json:3` | HIGH | Keycloak Realm / Org Brand | `Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `plugin.json:5` | HIGH | Keycloak Realm / Org Brand | `MBMU, Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `plugin.json:9` | HIGH | Keycloak Realm / Org Brand | `Sakifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `plugin.json:10` | HIGH | Keycloak Realm / Org Brand | `Sakifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `plugin.json:12` | HIGH | Keycloak Realm / Org Brand | `Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `plugin.json:14` | HIGH | Keycloak Realm / Org Brand | `Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `README.md:3` | HIGH | Keycloak Realm / Org Brand | `MBMU, Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `README.md:5` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `README.md:33` | HIGH | Keycloak Realm / Org Brand | `Sakifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `README.md:37` | HIGH | Keycloak Realm / Org Brand | `Sakifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `README.md:42` | HIGH | Keycloak Realm / Org Brand | `Sakifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `README.md:67` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `README.md:68` | HIGH | Keycloak Realm / Org Brand | `amana` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `README.md:69` | MEDIUM | GIS WKID / Spatial Contract | `9357, DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `README.md:75` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `README.md:104` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `README.md:105` | HIGH | Keycloak Realm / Org Brand | `amana` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `README.md:106` | MEDIUM | GIS WKID / Spatial Contract | `9357, DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `README.md:107` | HIGH | Internal Service / Codebase Name | `AmanaServiceRecords` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `README.md:139` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `README.md:148` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICTCODE, DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `README.md:150` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `README.md:158` | HIGH | Internal Service / Codebase Name | `SuspendedDeed` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `README.md:158` | HIGH | Internal Service / Codebase Name | `BusinessShared, AmanaServiceRecords` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `README.md:166` | HIGH | Keycloak Realm / Org Brand | `Sakifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `README.md:184` | HIGH | Keycloak Realm / Org Brand | `MBMU, Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `README.md:185` | HIGH | Internal Service / Codebase Name | `CoreAPI` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/failure-and-resume-rules.md:52` | MEDIUM | GIS WKID / Spatial Contract | `CURRENTREQUEST_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `references/mbmu-capabilities-checklist.md:1` | HIGH | Keycloak Realm / Org Brand | `MBMU, Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `references/mbmu-capabilities-checklist.md:5` | HIGH | Internal Service / Codebase Name | `BusinessShared, AmanaServiceRecords` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-capabilities-checklist.md:33` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-capabilities-checklist.md:34` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-capabilities-checklist.md:44` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-capabilities-checklist.md:46` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-capabilities-checklist.md:49` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `references/mbmu-capabilities-checklist.md:50` | HIGH | Internal Service / Codebase Name | `SuspendedDeed` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `references/mbmu-capabilities-checklist.md:51` | HIGH | Internal Service / Codebase Name | `SplitAndMerge` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `references/mbmu-capabilities-checklist.md:53` | MEDIUM | Internal Handbook / ADR Rule | `HB 7.8` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `references/mbmu-capabilities-checklist.md:54` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-capabilities-checklist.md:58` | HIGH | Internal Service / Codebase Name | `CoreAPI` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-capabilities-checklist.md:61` | HIGH | Internal Service / Codebase Name | `BusinessShared, AmanaServiceRecords, CoreAPI` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-capabilities-checklist.md:62` | HIGH | Internal Service / Codebase Name | `AmanaServiceRecords, CoreAPI, AmanaServices` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-capabilities-checklist.md:63` | HIGH | Internal Service / Codebase Name | `AmanaServices, sp_CamundaGetTasks` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-capabilities-checklist.md:64` | HIGH | Internal Service / Codebase Name | `Gateways.Ocelot` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-capabilities-checklist.md:67` | HIGH | Internal Service / Codebase Name | `CitizenSPA` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-capabilities-checklist.md:69` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-capabilities-checklist.md:70` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-standards-cheatsheet.md:1` | HIGH | Keycloak Realm / Org Brand | `MBMU, Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `references/mbmu-standards-cheatsheet.md:15` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-standards-cheatsheet.md:16` | HIGH | Internal Service / Codebase Name | `CoreAPI` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-standards-cheatsheet.md:17` | HIGH | Internal Service / Codebase Name | `Gateways.Ocelot` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-standards-cheatsheet.md:19` | HIGH | Internal Service / Codebase Name | `CitizenSPA` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-standards-cheatsheet.md:21` | MEDIUM | Internal Handbook / ADR Rule | `HB 4.3` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `references/mbmu-standards-cheatsheet.md:22` | HIGH | Internal Service / Codebase Name | `RegulateGovernmentalParcel.API` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `references/mbmu-standards-cheatsheet.md:23` | HIGH | Internal Service / Codebase Name | `UpdateApprovedPlanned, FinalizeUpdateGISBackgroundJob, SqlDistributedLockService` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `references/mbmu-standards-cheatsheet.md:24` | HIGH | Internal Service / Codebase Name | `OrganizedAndPlannedZawayidPurchasing` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `references/mbmu-standards-cheatsheet.md:33` | HIGH | Internal Service / Codebase Name | `CustomAPIResponseGenaric` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-standards-cheatsheet.md:34` | MEDIUM | Internal Handbook / ADR Rule | `D33` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `references/mbmu-standards-cheatsheet.md:35` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-standards-cheatsheet.md:39` | MEDIUM | Internal Handbook / ADR Rule | `HB 10` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `references/mbmu-standards-cheatsheet.md:51` | MEDIUM | Internal Handbook / ADR Rule | `HB 10.2` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `references/mbmu-standards-cheatsheet.md:53` | HIGH | Keycloak Realm / Org Brand | `MBMU, MBMU_` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `references/mbmu-standards-cheatsheet.md:57` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `references/mbmu-standards-cheatsheet.md:71` | HIGH | Internal Service / Codebase Name | `sp_CamundaGetTasks` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-standards-cheatsheet.md:88` | MEDIUM | Internal Handbook / ADR Rule | `HB 13.1` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `references/mbmu-standards-cheatsheet.md:90` | HIGH | Keycloak Realm / Org Brand | `amana` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `references/mbmu-standards-cheatsheet.md:95` | HIGH | Internal Service / Codebase Name | `xtp/engineering offices` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-standards-cheatsheet.md:97` | HIGH | Internal Service / Codebase Name | `CitizenSPA` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-standards-cheatsheet.md:99` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-standards-cheatsheet.md:105` | MEDIUM | Internal Handbook / ADR Rule | `HB 12` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `references/mbmu-standards-cheatsheet.md:115` | MEDIUM | GIS WKID / Spatial Contract | `9357, KSA-GRF17, 32637` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `references/mbmu-standards-cheatsheet.md:116` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID, DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `references/mbmu-standards-cheatsheet.md:118` | HIGH | Internal Service / Codebase Name | `SqlDistributedLockService` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `references/mbmu-standards-cheatsheet.md:118` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-standards-cheatsheet.md:118` | MEDIUM | GIS WKID / Spatial Contract | `CURRENTREQUEST_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `references/mbmu-standards-cheatsheet.md:120` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `references/mbmu-standards-cheatsheet.md:123` | HIGH | Internal Service / Codebase Name | `ServerConfiguations` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-standards-cheatsheet.md:131` | MEDIUM | Internal Handbook / ADR Rule | `HB 7.6` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `references/mbmu-standards-cheatsheet.md:136` | MEDIUM | Internal Handbook / ADR Rule | `HB 13.2` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `references/mbmu-standards-cheatsheet.md:141` | MEDIUM | Internal Handbook / ADR Rule | `HB 7.8` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `references/mbmu-standards-cheatsheet.md:146` | MEDIUM | Internal Handbook / ADR Rule | `HB 7.7` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `references/mbmu-standards-cheatsheet.md:147` | MEDIUM | Internal Handbook / ADR Rule | `HB 7.9` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `references/mbmu-standards-cheatsheet.md:159` | HIGH | Internal Service / Codebase Name | `CustomAPIResponseGenaric, RequsterFile, ServerConfiguations, ArchivesDocsAndDesgin` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mbmu-standards-cheatsheet.md:161` | MEDIUM | Internal Handbook / ADR Rule | `HB 6` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `references/mbmu-standards-cheatsheet.md:163` | MEDIUM | Internal Handbook / ADR Rule | `HB 19` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `references/mcp-tool-map.md:75` | HIGH | Internal Service / Codebase Name | `CoreAPI` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `references/mcp-tool-map.md:90` | MEDIUM | GIS WKID / Spatial Contract | `CURRENTREQUEST_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `rules/AGENTS.md:1` | HIGH | Keycloak Realm / Org Brand | `Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `rules/AGENTS.md:8` | HIGH | Internal Service / Codebase Name | `MDMBU` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `rules/AGENTS.md:8` | MEDIUM | Internal Handbook / ADR Rule | `HB 19` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `rules/AGENTS.md:10` | HIGH | Internal Service / Codebase Name | `CustomAPIResponseGenaric` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `rules/AGENTS.md:12` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `rules/AGENTS.md:13` | MEDIUM | GIS WKID / Spatial Contract | `9357, DISTRICT_ID, DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `rules/AGENTS.md:13` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `schemas/run-metrics.schema.json:3` | HIGH | Keycloak Realm / Org Brand | `Sakifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `schemas/run-metrics.schema.json:4` | HIGH | Keycloak Realm / Org Brand | `Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `schemas/service-manifest.schema.json:3` | HIGH | Keycloak Realm / Org Brand | `Sakifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `schemas/service-manifest.schema.json:4` | HIGH | Keycloak Realm / Org Brand | `Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `scripts/check-stage-gate.ps1:3` | HIGH | Keycloak Realm / Org Brand | `Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `scripts/install-local.ps1:3` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `scripts/validate-eval-fixture.ps1:75` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/design-db/SKILL.md:3` | HIGH | Keycloak Realm / Org Brand | `Saqifa, MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/design-db/SKILL.md:8` | HIGH | Keycloak Realm / Org Brand | `Saqifa, MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/design-db/SKILL.md:23` | HIGH | Internal Service / Codebase Name | `CoreAPI, AmanaServices` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/design-db/SKILL.md:29` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/design-db/SKILL.md:36` | HIGH | Keycloak Realm / Org Brand | `MBMU_` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/design-db/SKILL.md:45` | MEDIUM | Internal Handbook / ADR Rule | `HB 7.4` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/design-db/SKILL.md:49` | MEDIUM | Internal Handbook / ADR Rule | `HB 10.2` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/design-db/SKILL.md:54` | MEDIUM | Internal Handbook / ADR Rule | `HB 7.8` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/design-db/SKILL.md:70` | HIGH | Internal Service / Codebase Name | `AmanaServices, BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/design-db/SKILL.md:92` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/design-gis/SKILL.md:3` | HIGH | Internal Service / Codebase Name | `SqlDistributedLockService` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `skills/design-gis/SKILL.md:3` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/design-gis/SKILL.md:3` | HIGH | Keycloak Realm / Org Brand | `Saqifa, MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/design-gis/SKILL.md:3` | MEDIUM | GIS WKID / Spatial Contract | `9357, DISTRICT_ID, DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/design-gis/SKILL.md:3` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/design-gis/SKILL.md:8` | HIGH | Keycloak Realm / Org Brand | `Saqifa, MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/design-gis/SKILL.md:31` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/design-gis/SKILL.md:31` | MEDIUM | GIS WKID / Spatial Contract | `CURRENTREQUEST_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/design-gis/SKILL.md:36` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/design-gis/SKILL.md:53` | MEDIUM | GIS WKID / Spatial Contract | `9357, KSA-GRF17, 32637` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/design-gis/SKILL.md:54` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID, DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/design-gis/SKILL.md:56` | HIGH | Internal Service / Codebase Name | `SqlDistributedLockService, UpdateApprovedPlanned` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `skills/design-gis/SKILL.md:56` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/design-gis/SKILL.md:59` | MEDIUM | Internal Handbook / ADR Rule | `HB 7.8` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/design-gis/SKILL.md:60` | HIGH | Internal Service / Codebase Name | `FinalizeUpdateGISBackgroundJob` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `skills/design-gis/SKILL.md:60` | MEDIUM | Internal Handbook / ADR Rule | `HB 7.9` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/design-gis/SKILL.md:61` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/design-gis/SKILL.md:65` | HIGH | Internal Service / Codebase Name | `ServerConfiguations` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/design-gis/SKILL.md:75` | HIGH | Internal Service / Codebase Name | `SqlDistributedLockService` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `skills/design-gis/SKILL.md:75` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/design-gis/SKILL.md:78` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/design-gis/SKILL.md:80` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/design-iam/SKILL.md:3` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/design-iam/SKILL.md:3` | HIGH | Keycloak Realm / Org Brand | `Saqifa, MBMU, amana` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/design-iam/SKILL.md:6` | HIGH | Keycloak Realm / Org Brand | `amana` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/design-iam/SKILL.md:8` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/design-iam/SKILL.md:8` | HIGH | Keycloak Realm / Org Brand | `Saqifa, amana` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/design-iam/SKILL.md:14` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/design-iam/SKILL.md:24` | HIGH | Keycloak Realm / Org Brand | `amana` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/design-iam/SKILL.md:31` | HIGH | Internal Service / Codebase Name | `xtp/engineering offices` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/design-iam/SKILL.md:41` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/design-iam/SKILL.md:46` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/design-iam/SKILL.md:55` | HIGH | Internal Service / Codebase Name | `CoreAPI` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/design-iam/SKILL.md:58` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/design-iam/SKILL.md:77` | HIGH | Keycloak Realm / Org Brand | `amana` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/design-iam/SKILL.md:81` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/design-iam/SKILL.md:106` | MEDIUM | GIS WKID / Spatial Contract | `9357, DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/design-workflow/SKILL.md:3` | HIGH | Keycloak Realm / Org Brand | `Saqifa, MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/design-workflow/SKILL.md:3` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/design-workflow/SKILL.md:6` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/design-workflow/SKILL.md:8` | HIGH | Keycloak Realm / Org Brand | `Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/design-workflow/SKILL.md:8` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/design-workflow/SKILL.md:25` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/design-workflow/SKILL.md:29` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/design-workflow/SKILL.md:42` | HIGH | Internal Service / Codebase Name | `sp_CamundaGetTasks` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/design-workflow/SKILL.md:50` | HIGH | Internal Service / Codebase Name | `xtp/engineering offices` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/design-workflow/SKILL.md:68` | HIGH | Keycloak Realm / Org Brand | `Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/design-workflow/SKILL.md:87` | MEDIUM | Internal Handbook / ADR Rule | `HB 7.8` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/design-workflow/SKILL.md:88` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/design-workflow/SKILL.md:98` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/design-workflow/SKILL.md:112` | HIGH | Keycloak Realm / Org Brand | `amana` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/enhance-service/SKILL.md:3` | HIGH | Keycloak Realm / Org Brand | `MBMU, Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/enhance-service/SKILL.md:8` | HIGH | Keycloak Realm / Org Brand | `MBMU, Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/enhance-service/SKILL.md:13` | HIGH | Internal Service / Codebase Name | `ShopSigns` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `skills/enhance-service/SKILL.md:13` | MEDIUM | Internal Branch / Bug Code | `User Stories V0.4` | `<working-branch> / <staging-branch> / <BUG-ID> / <SpecVersion>` |
| `skills/enhance-service/SKILL.md:22` | MEDIUM | Internal Branch / Bug Code | `RID-014` | `<working-branch> / <staging-branch> / <BUG-ID> / <SpecVersion>` |
| `skills/enhance-service/SKILL.md:23` | HIGH | Internal Service / Codebase Name | `CitizenSPA` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/enhance-service/SKILL.md:24` | MEDIUM | Internal Branch / Bug Code | `StageNew` | `<working-branch> / <staging-branch> / <BUG-ID> / <SpecVersion>` |
| `skills/enhance-service/SKILL.md:50` | HIGH | Internal Service / Codebase Name | `CustomAPIResponseGenaric, RequsterFile, ServerConfiguations, ArchivesDocsAndDesgin` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/enhance-service/SKILL.md:51` | HIGH | Internal Service / Codebase Name | `MDMBU` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/enhance-service/SKILL.md:54` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/enhance-service/SKILL.md:54` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/grill-srs/SKILL.md:3` | HIGH | Keycloak Realm / Org Brand | `Saqifa, MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/grill-srs/SKILL.md:8` | HIGH | Keycloak Realm / Org Brand | `Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/grill-srs/SKILL.md:16` | HIGH | Internal Service / Codebase Name | `ShopSigns` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `skills/grill-srs/SKILL.md:16` | MEDIUM | Internal Branch / Bug Code | `User Stories V0.4` | `<working-branch> / <staging-branch> / <BUG-ID> / <SpecVersion>` |
| `skills/grill-srs/SKILL.md:19` | HIGH | Internal Service / Codebase Name | `AmanaServiceRecords` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/grill-srs/SKILL.md:31` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/grill-srs/SKILL.md:35` | HIGH | Internal Service / Codebase Name | `xtp/engineering offices` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/grill-srs/SKILL.md:38` | MEDIUM | GIS WKID / Spatial Contract | `9357` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/grill-srs/SKILL.md:39` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/grill-srs/SKILL.md:39` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICTCODE, DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/grill-srs/SKILL.md:40` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/grill-srs/SKILL.md:41` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/grill-srs/SKILL.md:54` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/grill-srs/SKILL.md:57` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/grill-srs/SKILL.md:59` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/grill-srs/SKILL.md:59` | MEDIUM | GIS WKID / Spatial Contract | `9357` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/grill-srs/SKILL.md:60` | HIGH | Internal Service / Codebase Name | `SuspendedDeed` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `skills/grill-srs/SKILL.md:62` | HIGH | Internal Service / Codebase Name | `CitizenSPA` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/grill-srs/SKILL.md:85` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/grill-srs/SKILL.md:85` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/grill-srs/SKILL.md:85` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/handoff-and-guides/SKILL.md:3` | HIGH | Keycloak Realm / Org Brand | `Saqifa, MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/handoff-and-guides/SKILL.md:8` | HIGH | Keycloak Realm / Org Brand | `Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/handoff-and-guides/SKILL.md:16` | HIGH | Internal Service / Codebase Name | `BusinessShared, CitizenSPA` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/handoff-and-guides/SKILL.md:43` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/handoff-and-guides/SKILL.md:43` | MEDIUM | GIS WKID / Spatial Contract | `9357, DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/handoff-and-guides/SKILL.md:47` | MEDIUM | Internal Handbook / ADR Rule | `HB Appendix B.2` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/handoff-and-guides/SKILL.md:49` | HIGH | Internal Service / Codebase Name | `AmanaServices, CoreAPI` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/handoff-and-guides/SKILL.md:52` | HIGH | Keycloak Realm / Org Brand | `amana` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/handoff-and-guides/SKILL.md:106` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/implement-phase/SKILL.md:3` | HIGH | Internal Service / Codebase Name | `MDMBU` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/implement-phase/SKILL.md:3` | HIGH | Keycloak Realm / Org Brand | `Saqifa, MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/implement-phase/SKILL.md:8` | HIGH | Keycloak Realm / Org Brand | `Saqifa, MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/implement-phase/SKILL.md:22` | MEDIUM | Internal Branch / Bug Code | `StageNew, amro/work` | `<working-branch> / <staging-branch> / <BUG-ID> / <SpecVersion>` |
| `skills/implement-phase/SKILL.md:23` | MEDIUM | Internal Handbook / ADR Rule | `HB 19` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/implement-phase/SKILL.md:24` | HIGH | Internal Service / Codebase Name | `Gateways.Ocelot` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/implement-phase/SKILL.md:26` | HIGH | Internal Service / Codebase Name | `MDMBU` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/implement-phase/SKILL.md:27` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/implement-phase/SKILL.md:27` | HIGH | Keycloak Realm / Org Brand | `Madinah` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/implement-phase/SKILL.md:42` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID, 9357` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/implement-phase/SKILL.md:42` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/implement-phase/SKILL.md:43` | HIGH | Internal Service / Codebase Name | `AmanaServiceRecords` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/implement-phase/SKILL.md:45` | HIGH | Internal Service / Codebase Name | `CustomAPIResponseGenaric` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/implement-phase/SKILL.md:48` | MEDIUM | Internal Branch / Bug Code | `amro/work` | `<working-branch> / <staging-branch> / <BUG-ID> / <SpecVersion>` |
| `skills/implement-phase/SKILL.md:58` | HIGH | Internal Service / Codebase Name | `CitizenSPA` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/plan-implementation/SKILL.md:3` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/plan-implementation/SKILL.md:3` | HIGH | Keycloak Realm / Org Brand | `MBMU, Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/plan-implementation/SKILL.md:8` | HIGH | Keycloak Realm / Org Brand | `Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/plan-implementation/SKILL.md:23` | HIGH | Internal Service / Codebase Name | `BusinessShared, AmanaServiceRecords` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/plan-implementation/SKILL.md:24` | HIGH | Internal Service / Codebase Name | `CoreAPI` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/plan-implementation/SKILL.md:25` | HIGH | Internal Service / Codebase Name | `Gateways.Ocelot` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/plan-implementation/SKILL.md:27` | HIGH | Internal Service / Codebase Name | `CitizenSPA` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/plan-implementation/SKILL.md:28` | HIGH | Internal Service / Codebase Name | `MDMBU` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/plan-implementation/SKILL.md:37` | HIGH | Internal Service / Codebase Name | `BusinessShared, AmanaServiceRecords` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/plan-implementation/SKILL.md:38` | HIGH | Internal Service / Codebase Name | `RegulateGovernmentalParcel.API, UpdateApprovedPlanned, OrganizedAndPlannedZawayidPurchasing` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `skills/plan-implementation/SKILL.md:39` | HIGH | Internal Service / Codebase Name | `MDMBU` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/plan-implementation/SKILL.md:43` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/plan-implementation/SKILL.md:45` | HIGH | Internal Service / Codebase Name | `SqlDistributedLockService` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `skills/plan-implementation/SKILL.md:45` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock, BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/plan-implementation/SKILL.md:45` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID, 9357` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/plan-implementation/SKILL.md:45` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/plan-implementation/SKILL.md:46` | HIGH | Internal Service / Codebase Name | `CitizenSPA` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/plan-implementation/SKILL.md:47` | HIGH | Internal Service / Codebase Name | `CitizenSPA` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/plan-implementation/SKILL.md:48` | HIGH | Internal Service / Codebase Name | `CustomAPIResponseGenaric` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/plan-implementation/SKILL.md:60` | HIGH | Internal Service / Codebase Name | `MDMBU` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/plan-implementation/SKILL.md:60` | MEDIUM | Internal Handbook / ADR Rule | `HB 19` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/prepare-pr/SKILL.md:3` | HIGH | Keycloak Realm / Org Brand | `MBMU, Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/prepare-pr/SKILL.md:3` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/prepare-pr/SKILL.md:6` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/prepare-pr/SKILL.md:8` | HIGH | Keycloak Realm / Org Brand | `Saqifa, MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/prepare-pr/SKILL.md:24` | MEDIUM | Internal Branch / Bug Code | `StageNew, amro/work` | `<working-branch> / <staging-branch> / <BUG-ID> / <SpecVersion>` |
| `skills/prepare-pr/SKILL.md:24` | MEDIUM | Internal Handbook / ADR Rule | `HB 6` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/prepare-pr/SKILL.md:29` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/prepare-pr/SKILL.md:31` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/prepare-pr/SKILL.md:44` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/prepare-pr/SKILL.md:58` | HIGH | Keycloak Realm / Org Brand | `MBMU_` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/prepare-pr/SKILL.md:63` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/prepare-pr/SKILL.md:74` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID, DISTRICTCODE, 9357` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/prepare-pr/SKILL.md:77` | HIGH | Internal Service / Codebase Name | `CustomAPIResponseGenaric` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/prepare-pr/SKILL.md:90` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/prepare-pr/SKILL.md:98` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/prepare-pr/SKILL.md:98` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/prepare-pr/SKILL.md:119` | HIGH | Internal Service / Codebase Name | `BusinessShared, CoreAPI` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/start-service/SKILL.md:3` | HIGH | Keycloak Realm / Org Brand | `MBMU, Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/start-service/SKILL.md:8` | HIGH | Keycloak Realm / Org Brand | `Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/start-service/SKILL.md:22` | HIGH | Internal Service / Codebase Name | `ShopSigns` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `skills/start-service/SKILL.md:24` | HIGH | Internal Service / Codebase Name | `AmanaServices` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/start-service/SKILL.md:29` | HIGH | Internal Service / Codebase Name | `AmanaServices` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/start-service/SKILL.md:32` | MEDIUM | Internal Handbook / ADR Rule | `HB 4.3` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/start-service/SKILL.md:33` | HIGH | Internal Service / Codebase Name | `RegulateGovernmentalParcel.API` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `skills/start-service/SKILL.md:34` | HIGH | Internal Service / Codebase Name | `OrganizedAndPlannedZawayidPurchasing` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `skills/start-service/SKILL.md:34` | HIGH | Internal Service / Codebase Name | `xtp/engineering offices` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/start-service/SKILL.md:35` | HIGH | Internal Service / Codebase Name | `UpdateApprovedPlanned, FinalizeUpdateGISBackgroundJob, SqlDistributedLockService` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `skills/start-service/SKILL.md:37` | HIGH | Internal Service / Codebase Name | `CitizenSPA` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/start-service/SKILL.md:46` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/start-service/SKILL.md:47` | HIGH | Keycloak Realm / Org Brand | `amana` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/start-service/SKILL.md:72` | MEDIUM | Internal Branch / Bug Code | `StageNew, amro/work` | `<working-branch> / <staging-branch> / <BUG-ID> / <SpecVersion>` |
| `skills/start-service/SKILL.md:72` | MEDIUM | Internal Handbook / ADR Rule | `HB 6` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/verify-and-debug/SKILL.md:3` | HIGH | Keycloak Realm / Org Brand | `Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/verify-and-debug/SKILL.md:8` | HIGH | Keycloak Realm / Org Brand | `Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `skills/verify-and-debug/SKILL.md:43` | HIGH | Internal Service / Codebase Name | `sp_CamundaGetTasks` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/verify-and-debug/SKILL.md:53` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/verify-and-debug/SKILL.md:53` | MEDIUM | GIS WKID / Spatial Contract | `CURRENTREQUEST_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/verify-and-debug/SKILL.md:54` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/verify-and-debug/SKILL.md:72` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `skills/verify-and-debug/SKILL.md:72` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `skills/verify-and-debug/SKILL.md:74` | MEDIUM | Internal Handbook / ADR Rule | `HB 7.8` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `skills/verify-and-debug/SKILL.md:75` | HIGH | Internal Service / Codebase Name | `AmanaServices` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `templates/service-manifest.yaml:1` | HIGH | Keycloak Realm / Org Brand | `Saqifa` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `tests/fixtures/sample-service/expected-work/01-service-intake.md:8` | HIGH | Internal Service / Codebase Name | `SplitAndMerge` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `tests/fixtures/sample-service/expected-work/01-service-intake.md:36` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/01-service-intake.md:57` | HIGH | Internal Service / Codebase Name | `AmanaServiceRecords` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/01-service-intake.md:58` | HIGH | Internal Service / Codebase Name | `SplitAndMerge` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `tests/fixtures/sample-service/expected-work/02-ba-clarification-brief.md:10` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `tests/fixtures/sample-service/expected-work/02-ba-clarification-brief.md:10` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/02-ba-clarification-brief.md:11` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/02-ba-clarification-brief.md:17` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `tests/fixtures/sample-service/expected-work/02-ba-clarification-brief.md:17` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICTCODE, DISTRICT_ID, 9357` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/02-ba-clarification-brief.md:18` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICTCODE, DISTRICT_ID, 9357` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/02-ba-clarification-brief.md:19` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID, 9357, DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/02-ba-clarification-brief.md:32` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/02-ba-clarification-brief.md:33` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `tests/fixtures/sample-service/expected-work/02-ba-clarification-brief.md:33` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/02-phase-0-decision-log.md:14` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICTCODE, DISTRICT_ID, 9357` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/02-phase-0-decision-log.md:19` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/02-phase-0-decision-log.md:21` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/02-phase-0-decision-log.md:22` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/02-phase-0-decision-log.md:24` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICTCODE, DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/02-phase-0-decision-log.md:26` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/02-phase-0-decision-log.md:26` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID, 9357, DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/02-phase-0-decision-log.md:26` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/02-phase-0-decision-log.md:27` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/02-phase-0-decision-log.md:27` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/02-phase-0-decision-log.md:39` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID, 9357` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/03-database-design.md:87` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID, DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/03-database-design.md:89` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/03-database-design.md:125` | MEDIUM | Internal Handbook / ADR Rule | `HB 10.2` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/03-database-design.md:130` | MEDIUM | Internal Handbook / ADR Rule | `HB 7.8` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/03-database-design.md:140` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID, DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/03-database-design.md:141` | MEDIUM | Internal Handbook / ADR Rule | `HB 7.8, HB 10.2` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/03-database-design.md:142` | HIGH | Internal Service / Codebase Name | `SplitAndMerge` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `tests/fixtures/sample-service/expected-work/04-workflow-design.md:6` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/04-workflow-design.md:36` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `tests/fixtures/sample-service/expected-work/04-workflow-design.md:39` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/04-workflow-design.md:150` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/04-workflow-design.md:151` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/05-iam-design.md:25` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/05-iam-design.md:61` | MEDIUM | Internal Handbook / ADR Rule | `HB 13.1` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/06-gis-design.md:5` | MEDIUM | GIS WKID / Spatial Contract | `9357` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/06-gis-design.md:6` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID, DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/06-gis-design.md:15` | MEDIUM | GIS WKID / Spatial Contract | `9357, DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/06-gis-design.md:16` | MEDIUM | GIS WKID / Spatial Contract | `9357` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/06-gis-design.md:17` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/06-gis-design.md:18` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/06-gis-design.md:34` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/06-gis-design.md:35` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/06-gis-design.md:40` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICTCODE, DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/06-gis-design.md:42` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/06-gis-design.md:44` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/06-gis-design.md:45` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/06-gis-design.md:56` | MEDIUM | GIS WKID / Spatial Contract | `9357, DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/06-gis-design.md:57` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICTCODE, DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/06-gis-design.md:59` | HIGH | Internal Service / Codebase Name | `SplitAndMerge` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `tests/fixtures/sample-service/expected-work/06-gis-design.md:59` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/06-gis-design.md:60` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/07-implementation-plan.md:13` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/07-implementation-plan.md:26` | HIGH | Internal Service / Codebase Name | `AmanaServiceRecords` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/07-implementation-plan.md:29` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/07-implementation-plan.md:30` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/07-implementation-plan.md:30` | MEDIUM | GIS WKID / Spatial Contract | `9357, DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/07-implementation-plan.md:30` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/07-implementation-plan.md:34` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/07-implementation-plan.md:41` | HIGH | Internal Service / Codebase Name | `CustomAPIResponseGenaric, CitizenSPA` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/08-verification-report.md:14` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/08-verification-report.md:14` | MEDIUM | GIS WKID / Spatial Contract | `9357, DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/08-verification-report.md:16` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/08-verification-report.md:25` | MEDIUM | Internal Handbook / ADR Rule | `HB 13.2` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/08-verification-report.md:33` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/08-verification-report.md:33` | MEDIUM | GIS WKID / Spatial Contract | `9357, DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/08-verification-report.md:35` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/09-developer-handoff-and-runbook.md:13` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/09-developer-handoff-and-runbook.md:14` | HIGH | Internal Service / Codebase Name | `BusinessShared` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/09-developer-handoff-and-runbook.md:15` | HIGH | Internal Service / Codebase Name | `CitizenSPA` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/09-developer-handoff-and-runbook.md:19` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/09-developer-handoff-and-runbook.md:19` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID, 9357, DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/09-developer-handoff-and-runbook.md:19` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/09-developer-handoff-and-runbook.md:31` | HIGH | Internal Service / Codebase Name | `CoreAPI, AmanaServiceRecords` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/09-developer-handoff-and-runbook.md:47` | MEDIUM | Internal Handbook / ADR Rule | `HB 10.2` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/10-user-guide-ar.md:31` | HIGH | Internal Service / Codebase Name | `CitizenSPA` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/10-user-guide-ar.md:49` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/10-user-guide-ar.md:73` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/11-pr-audit-and-description.md:11` | MEDIUM | Internal Handbook / ADR Rule | `HB 7.6` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/11-pr-audit-and-description.md:24` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/11-pr-audit-and-description.md:26` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/11-pr-audit-and-description.md:26` | MEDIUM | GIS WKID / Spatial Contract | `9357, DISTRICT_ID, DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/11-pr-audit-and-description.md:26` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/11-pr-audit-and-description.md:29` | HIGH | Internal Service / Codebase Name | `CustomAPIResponseGenaric` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/11-pr-audit-and-description.md:43` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/11-pr-audit-and-description.md:45` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/11-pr-audit-and-description.md:45` | MEDIUM | GIS WKID / Spatial Contract | `9357, DISTRICT_ID, DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/11-pr-audit-and-description.md:45` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/11-pr-audit-and-description.md:50` | HIGH | Internal Service / Codebase Name | `CitizenSPA` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/service-manifest.yaml:15` | HIGH | Internal Service / Codebase Name | `SplitAndMerge` | `<ServiceName> / <ReferenceSibling> / <BackgroundJob>` |
| `tests/fixtures/sample-service/expected-work/service-manifest.yaml:93` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `tests/fixtures/sample-service/expected-work/service-manifest.yaml:93` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/service-manifest.yaml:100` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `tests/fixtures/sample-service/expected-work/service-manifest.yaml:100` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICTCODE, DISTRICT_ID, 9357` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/service-manifest.yaml:103` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID, 9357, DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/service-manifest.yaml:115` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/service-manifest.yaml:116` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/service-manifest.yaml:121` | HIGH | Internal Service / Codebase Name | `ParcelRequestLock` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
| `tests/fixtures/sample-service/expected-work/service-manifest.yaml:121` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICT_ID, DISTRICTCODE, 9357` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/service-manifest.yaml:121` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/service-manifest.yaml:122` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/expected-work/service-manifest.yaml:122` | MEDIUM | Internal Handbook / ADR Rule | `D239` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/expected-work/service-manifest.yaml:128` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `tests/fixtures/sample-service/inputs/business-draft.bpmn:11` | HIGH | Keycloak Realm / Org Brand | `MBMU` | `<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>` |
| `tests/fixtures/sample-service/inputs/business-draft.bpmn:11` | MEDIUM | Internal Handbook / ADR Rule | `HB 11` | `<EngineeringStandard Section X> / <ADR-ID>` |
| `tests/fixtures/sample-service/inputs/gis-layers.md:11` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/inputs/gis-layers.md:17` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/inputs/gis-layers.md:27` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/inputs/srs-excerpt.md:29` | MEDIUM | GIS WKID / Spatial Contract | `DISTRICTCODE` | `<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>` |
| `tests/fixtures/sample-service/inputs/srs-excerpt.md:34` | HIGH | Internal Service / Codebase Name | `CitizenSPA` | `<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>` |
