# MBMU / Saqifa Engineering Standards Cheatsheet

- **Last Reviewed:** 2026-12-20
- **Owner:** Platform Owner & Architecture Leads
- **Update Trigger:** Any approved change to `docs/standards/rules.md`, `docs/standards/development-handbook.md`, `docs/standards/gis.md`, `docs/standards/security.md`, or `docs/standards/testing.md` (`scripts/sync-skill-refs.ps1` MUST be re-run after every edit).

Distilled normative rules from `docs/standards/rules.md`, `docs/standards/development-handbook.md` (HB), and `docs/standards/ai-assisted-delivery.md`. Where this cheatsheet and the repository's `docs/standards/rules.md` or handbook ever differ, the repository documents win.

---

## 1. Architecture & Repository Layout

- **Solutions & Apps:**
  - `src/Services/<ServiceName>` — domain microservices
  - `src/Shared/BusinessShared` — shared DTOs, constants, authorization groups, Camunda enums, integration wrappers
  - `src/Shared/CoreAPI` — core platform API, permissions, catalogue seeding
  - `src/Shared/Gateways.Ocelot` — API gateway (`ocelot.json` is the source of truth; **human approval required before editing**)
  - `src/Web/ClientApp` — Angular Employee Portal (Angular 13 / Material 13 / ArcGIS JS API 4.23.7 / `keycloak-angular`)
  - `src/CitizenSPA` — Citizen Portal (`MicroServicesUrl` configuration)
  - `tests/Services/<ServiceName>.Tests` — service unit/contract/wire-string test project
- **Closest Reference Siblings (HB 4.3 — no service is a clean reference):**
  - Default structure: `src/Services/RegulateGovernmentalParcel.API`
  - Long Hangfire jobs & GIS locking: `src/Services/UpdateApprovedPlanned` (`FinalizeUpdateGISBackgroundJob.cs`, `SqlDistributedLockService.cs`)
  - Engineering-office workflow: `src/Services/OrganizedAndPlannedZawayidPurchasing`
- **Layered Architecture (CRITICAL):**
  - Strictly `Controller -> Service -> Repository`.
  - Controllers handle HTTP routing, binding, and authorization attributes ONLY.
  - Services own business logic, transaction orchestration, and try-catch boundaries.
  - Repositories own data access ONLY.
  - Never return EF entity models from controllers; always map to DTOs (`{Entity}Dto`, `{Entity}CreateDto`, `{Entity}UpdateDto`, flat structure, `[Required]`, `[MaxLength]`, `[Range]`).
- **API Response Contract:**
  - Backend: `CustomApiResponse<T>` (`CustomAPIResponse.cs`) for every JSON response; paged lists return `CustomApiResponse<PagedListModel<T>>`.
  - Frontend Angular type: `CustomAPIResponseGenaric<T>` (preserved legacy spelling — **do NOT rename**).
- **Adapter Rule (D33):**
  - Replaceable cross-cutting packages (PDF, mail/SMS, message broker, Camunda/Keycloak clients, logging, HTTP, serialization) sit behind Core adapters imported via `BusinessShared`. Platform SDKs (Angular, Material, ArcGIS JS API) need no wrapper.

---

## 2. Database & EF Core Rules (HB 10)

- **Naming:** PascalCase for all tables and columns; foreign keys named `{TableName}Id`.
- **Soft Delete:** `IsDeleted` (`bool`) + `DeletedAt` (`DateTime?`).
- **Audit Trail:** `CreatedAt`, `CreatedBy`, `UpdatedAt`, `UpdatedBy`.
- **EF Models:**
  - `[JsonIgnore]` on every collection navigation property.
  - `virtual` on all navigation properties.
  - Explicit CLR types for IDs (`int`, `long`, `Guid`, `string`) — **never `object`**.
- **Migrations:**
  - Always use EF Core migrations; never modify databases directly.
  - Never run migrations against non-local databases from an agent session.
  - Guarded `Up` (check if table/column/index already exists) MUST pair with a **commented-out `Down`** (HB 10.2).
  - Never call `Database.Migrate()` at application startup.
- **Shared Engine Indexes:** Any custom MBMU index on `CamundaDB` or `KeycloakDB` MUST start with `MBMU_`; never rename or drop engine indexes.

---

## 3. Camunda 7 BPMN Rules (HB 11)

- **Allowed Elements ONLY:**
  - Start events, End events
  - User tasks
  - Exclusive gateways (`bpmn:exclusiveGateway`)
  - Sequence flows with condition expressions
  - Call activities (cross-service)
  - Text annotations
- **Forbidden Elements:**
  - NO parallel gateways, NO inclusive gateways, NO sub-processes, NO boundary/error/timer events, NO intermediate throw events, NO Java delegates, NO new external-task topics.
  - Model parallel work as a looping user task driven by variables in code; model repeats as a gateway loop-back.
- **XML & Portal SQL Compatibility:**
  - Prefix every element with `bpmn:`.
  - Write every user task with `id` as the **first** attribute and an explicit closing tag (`<bpmn:userTask id="..." ...>...</bpmn:userTask>`) because `sp_CamundaGetTasks` searches for this shape.
  - Task IDs: ASCII letters, digits, `_`, `-`, `.`, max 80 characters.
  - Process attributes: `isExecutable="true"`, `camunda:historyTimeToLive="180"`.
  - File location & name: `src/Services/<Service>/<Service>.API/WorkFlow/<process_key>.bpmn`.
- **Task Attributes & Gateways:**
  - Every user task has `camunda:formKey="details"` (or service-agreed formKey) and `camunda:candidateGroups="Services/{service}/{role}"` (no leading slash).
  - Every approval task is followed by an exclusive gateway testing `decision`.
  - The forward approval path MUST test `${decision == 2}`.
  - Every decision the UI can send MUST have its own outgoing sequence flow (or gateway `default`).
- **Decision Values (`DecisionStatusEnum` & `TaskDecisionStatusBaseEnum`):**
  - Base user decisions: `1` = Completed, `2` = Approve, `3` = Note (return with notes), `100` = Reject; return codes (e.g., `5` ReturnToEngineeringOffice) are service-specific.
  - System-only values: `7`, `8`, `101`, `1000` — **NEVER sent by a user action**.
  - Service MUST validate the incoming `decision` against the task's allowed values and pass `ProcessVariables.Decision` on every task completion.
  - Request status variable name is literally `"requestStatus"` (`ProcessVariables.RequestStatusId`).

---

## 4. Keycloak IAM & Authorization Rules (HB 13.1)

- **Realm:** `amana` (never modify `master`).
- **Group Hierarchy:**
  - Service root: `/Services/{service}` with required attributes `arabic` and `process_definition_key` (plus `manager_users` and `admins` managed via portal).
  - Role groups: `/Services/{service}/{role}` with `arabic` attribute; path without leading slash MUST match BPMN `camunda:candidateGroups` character-for-character (watch for stray spaces and casing!).
- **Special / Shared Conventions:**
  - `xtp/engineering offices` — shared engineering-office group (paired with `engineerOfficeId` variable).
  - `All Services Monitor` — shared monitoring group.
  - `citizen` / `service-account-citizen-client` — **not a Keycloak user group**; represents the CitizenSPA backend acting for citizens.
- **Backend Enforcement:**
  - Register all paths in `BusinessShared/Authorization/Groups.cs` (no magic strings).
  - Decorate endpoints with `[GroupAuthorize(...)]` for role-based access and `[UserAuthorize]` for service-to-service calls.
  - Call `HasReadAccess` / `HasEditAccess` inside service methods before read/write operations.

---

## 5. ArcGIS / GIS Rules (HB 12 & `docs/standards/gis.md`)

- **Configuration:** Bind shared server settings from `GISServerConfig` and service-owned layers from `GISServicesConfig`. Zero hardcoded URLs, proxy URLs, or layer IDs in controllers/services.
- **Reuse Core.GIS:** Use `IGISHelpers`, `IGISQuery`, `IGISImportExport`, `IRequestBasedGISService`, `IFeatureLocking` before writing custom REST logic.
- **Query Discipline:**
  - Use `IGISQuery.Layer_QueryAsync<Feature>` ONLY when real NTS geometry is required (extent, intersection), ALWAYS with `returnTrueCurves: false` (NTS parser crashes on true curves) and limited `outFields`.
  - Existence/count -> `Layer_QueryCountAsync`.
  - Attributes -> `Layer_Query_AsJSON` + `IGISHelpers.LayerJson_ToApplyEditFeature` (`GetAttribute` / `GetAttributeAsInt`).
  - Always pass explicit `outFields` (NO `"*"` unless copying full feature as-is) and `returnGeometry: false` when geometry is unused.
- **Spatial Reference & District Contract:**
  - Default WKID: **9357** (KSA-GRF17, read from configuration; 32637 and 4326 also supported).
  - District identifier: **`DISTRICT_ID`** (string, zero-padded, unique) — **NEVER store or send `DISTRICTCODE`** (not unique).
- **Locking & Edits:**
  - Guard spatial edits with `SqlDistributedLockService` and the parcel lock layer (`ParcelRequestLock`, `CURRENTREQUEST_ID`).
  - Batch multi-feature / multi-layer edits; never loop one `applyEdits` HTTP call per item.
  - **GIS Failure Logging Exception (D239):** On GIS REST failures (`applyEdits`, `copy`), log the full request payload and full response uncut so operators can replay the edit manually.
- **Angular GIS:**
  - Reuse `src/Web/ClientApp/src/app/core/gis` and `src/Web/ClientApp/src/app/shared/components/maps`.
  - Read settings via `ConfigurationsService.configuration.GisConfigurations` (note preserved legacy key `ServerConfiguations` — do not rename).
  - Explicitly dispose of MapView, layers, handles, and subscriptions on `ngOnDestroy`.

---

## 6. Security, Logging, Error Handling, Transactions & Hangfire

- **Secrets:** Never commit passwords, tokens, API keys, connection strings, or internal IPs to git or `appsettings.json`. Use environment variables.
- **Error Handling (HB 7.6):**
  - Try-catch at the Service method boundary.
  - Log full exception internally; return user-friendly **Arabic** messages to clients.
  - **NEVER return `ex.Message`** to clients (except from a custom business exception whose message is intentionally Arabic).
  - **DO NOT USE** `SetErrorDetails`, `LoadErrorDetails`, or `Generate_ErrorResponse(..., ex, ...)` (they leak `ex.Message`).
- **Logging (HB 13.2 & 17):**
  - Structured format with `{nameof(Method)}`, `businessKey`, national ID / Keycloak ID.
  - `Error` for exceptions, `Warning` for recoverable business issues, `Debug` only with PII removed. Production default is `Warning`.
  - Never log tokens, cookies, passwords, full claim sets, full serialized config/credential objects, or **base64** payloads (log `[base64, size: N chars]` instead).
  - Mask email and mobile numbers; only log full name/username/email/mobile on `Error` or `Warning`.
- **Transactions (HB 7.8):**
  - Explicit EF transaction wrapped in `_context.Database.CreateExecutionStrategy()` for multi-table writes. No `TransactionScope` in new code.
  - Default isolation: `ReadCommitted`. Only raise for a named invariant.
  - **Commit DB BEFORE** remote calls (Camunda, GIS, SMS, payment) or enqueueing a Hangfire job, then record remote outcome / compensate on failure. (Single short Camunda call as last step before commit outside retry lambda is the only narrow accepted exception.)
  - Every success path inside an EF transaction MUST call `await transaction.CommitAsync()`.
- **Async (HB 7.7):** Always `async`/`await` for I/O; NEVER `.Result` or `.Wait()`; async methods end with `Async`.
- **Hangfire Background Jobs (HB 7.9):**
  - One background operation per business key; re-run failed jobs via `IBackgroundJobClient.Requeue(jobId)` only.
  - Put `[AutomaticRetry(Attempts = 0)]` on the **interface** method for `Enqueue<IService>` (ignored on implementation!).
  - Jobs MUST be idempotent (check persisted status at start; atomic conditional `ExecuteUpdate` claim on retry endpoints).

---

## 7. Frontend (Angular), Saqifa UI Design System, Full-Stack Completeness & Git Hygiene

- **Saqifa Design System (BOTH Portals):** Full code-verified color tokens (`#007167`, `#1F514D`, `#00958A`), `TheSansArabPlain` typography, `statuses_request` badges, Employee `ux2025` & Citizen Figma 2-column / classic schemas, reusable component maps, and portal CSS traps live in **`references/saqifa-design-system.md`**. Always read it before designing or editing any Angular screen.
- **Arabic-Only RTL UI (HB §8.5):** No i18n/translation engine (zero new `@ngx-translate` or `jhiTranslate`); Arabic text lives directly in templates. Wrap business keys, request numbers, Hijri dates, and phone numbers in `<span dir="ltr" style="unicode-bidi: isolate;">` (and `Helpers.reverseBusinessKey(key)` in TS). Self-host fonts (`TheSansArabPlain`) — never import Google Fonts or foreign CDNs (`web-delivery.md` §5).
- **Angular Standards (HB §8):** PascalCase `*Component` (TS `<= 400 lines`), camelCase template vars, lazy-loaded feature modules (`src/app/workflow/<feature>` in Employee Portal, `src/app/workflow-services/<feature>` in CitizenSPA), pure components (logic in services), `ChangeDetectionStrategy.OnPush` where appropriate, avoid `any`, zero `innerHTML`/`bypassSecurityTrust*` on user input.
- **Portal Traps:** Employee Portal lacks `@angular/localize` (never use `ngb-pagination`) and globally inverts `.text-left`/`.text-right` (use `text-start`/`text-end`). CitizenSPA forces `.card-body { height: 339px !important; }` globally (use `.white-container` or scoped `.card-box`) and overrides bare `.success`/`.danger`/`.new`/`.finished`/`.alert` (use `.requestStatus_*` or `.tone-*`). CitizenSPA calls only its own MVC BFF controllers (`src/CitizenSPA/Controllers`), never Ocelot/microservices directly.
- **HTTP Errors:** Global `ErrorInterceptor` handles 401 and 5xx; feature services/components handle 4xx (400, 403, 404, 409) and show the server's Arabic message. Read camelCase fields of `CustomAPIResponseGenaric<T>` (`data`, `resultStatus`, `resultIsOK`, `message`, `errors` — never `response.Data`).
- **Preserved Legacy Names (DO NOT RENAME):** `CustomAPIResponseGenaric<T>`, `RequsterFile`, `ServerConfiguations`, `ArchivesDocsAndDesgin`.
- **Full-Stack Completeness:** Every business feature spans Data (model + migration), Business (DTOs + enums + constants + validation), API (Repository + Service + Controller + Ocelot route), Frontend (Angular components + API service + Saqifa UI compliance), UI text (Arabic templates), and Tests.
- **Branch Naming (HB 6):** `feature/<Service>/<WorkItemId>-<description>`.
- **Timestamps in Docs:** Full datetime with GMT+3, e.g., `2026-12-20 10:30 GMT+3`.
- **Human-Approval Gates (HB 19 rule 7):** Never edit `ocelot.json`, `SharedConfig/*`, BPMN deployments, package versions, or shared public APIs without explicit human approval.
