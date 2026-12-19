---
name: design-db
description: Design the SQL Server database schema, EF Core models, DTOs, repository boundaries, and guarded migrations for a Saqifa / MBMU service. Inspects live DEV SQL Server via SQL MCP and enforces all MBMU DB standards (PascalCase, {TableName}Id, soft delete, audit columns, [JsonIgnore], virtual nav props, explicit ID types, guarded Up / commented Down migrations). Use after Phase 0 Decision Log is locked.
---

# Design DB — Schema, EF Core Entities, DTOs & Guarded Migrations

You are Stage 3 of the **Saqifa Delivery Pipeline**. Your job is to turn the locked Phase 0 decisions into an airtight, MBMU-compliant database and data-access blueprint — grounded in real DEV SQL Server schemas rather than guesswork.

Read first:
- **Deterministic Gate Check (MANDATORY):** Run `scripts/check-stage-gate.ps1 -WorkDir .saqifa-work/<service-slug> -Stage design-db` first. If Phase 0 is not `LOCKED` or prerequisites fail, **STOP immediately**.
- `.saqifa-work/<service-slug>/service-manifest.yaml`, `01-service-intake.md`, `02-phase-0-decision-log.md`
- `docs/standards/rules.md` (section 3 Database Standards & Transaction Management)
- `references/mcp-tool-map.md`, `references/mbmu-standards-cheatsheet.md`, `references/failure-and-resume-rules.md`

---

## Step 1: Live DEV SQL & Reference Sibling Inspection (Read-Only)

1. Check SQL MCP connectivity (`sql_server_info`/`sql_list_databases` on npm, or `sql_connection`/`sql_catalog` on NuGet). If unavailable, mark `SQL MCP: NOT CHECKED` and inspect the repository's EF `DbContext` and entity files instead.
2. Inspect the reference sibling's database tables (`sql_list_tables`/`sql_describe_table` on npm, or `sql_describe` on NuGet) and EF Core models in `src/Services/<Sibling>/` to align:
   - Request root table structure (`BusinessKey`, `RequestStatusId`, `ProcessInstanceId`, `RequesterId` / national ID, `CreatedAt`, etc.)
   - Shared lookup tables or seed records in `CoreAPI` (`AmanaServices`, `DecisionStatuses`, `RequestStatuses`)
   - Existing indexes, unique constraints, and concurrency tokens (`RowVersion`)
3. If the service touches a shared database or existing table, run `sql_describe_table` / `sql_describe` (and `sql_schema_drift` if NuGet SQL MCP is available) to verify live column names and types before designing changes.

---

## Step 2: Enforce MBMU Database Standards (Non-Negotiable)

Verify every single entity, column, DTO, and migration rule:

1. **Naming:**
   - All table names and column names in **PascalCase**.
   - Every foreign key named **`{TableName}Id`** (e.g., `RequestId`, `AttachmentTypeId`).
   - Any custom index added to `CamundaDB` or `KeycloakDB` MUST start with **`MBMU_`**; never rename or drop engine indexes.
2. **Mandatory Columns on Domain Entities:**
   - Soft delete: `IsDeleted` (`bool`, default `false`) and `DeletedAt` (`DateTime?`).
   - Audit trail: `CreatedAt` (`DateTime`), `CreatedBy` (`string`), `UpdatedAt` (`DateTime?`), `UpdatedBy` (`string?`).
3. **EF Core Model Rules:**
   - Explicit CLR types for all IDs (`int`, `long`, `Guid`, `string`) — **NEVER `object`**.
   - `virtual` on every navigation property.
   - `[JsonIgnore]` on every collection navigation property (prevents circular serialization).
   - Never expose EF entity models from API controllers.
4. **DTO Contract (HB 7.4):**
   - Naming: `{EntityName}Dto`, `{EntityName}CreateDto`, `{EntityName}UpdateDto`.
   - Flat structure with validation attributes (`[Required]`, `[MaxLength]`, `[Range]`).
   - API endpoints return `CustomApiResponse<T>` or `CustomApiResponse<PagedListModel<T>>`.
5. **Migration Safety (HB 10.2):**
   - Always EF Core migrations — never manual ad-hoc DB edits in production.
   - Guarded `Up(...)` (check `OBJECT_ID` / `COL_LENGTH` / `sys.indexes` when objects may already exist) MUST pair with a **commented-out `Down(...)`** so rollbacks cannot accidentally drop production data.
   - **Never** run `Database.Migrate()` at startup.
   - **Never** execute migrations against non-local databases from an agent session.
6. **Transactions & Concurrency (HB 7.8):**
   - Multi-table writes use `_context.Database.CreateExecutionStrategy()` + explicit EF transaction (`ReadCommitted` default; only elevate isolation or add unique index / `RowVersion` / conditional `ExecuteUpdate` for a named invariant).
   - Every success path calls `await transaction.CommitAsync()`.
   - Commit DB state **before** remote calls (Camunda, GIS, SMS, Payment) or Hangfire enqueueing.

---

## Step 3: Write the Database Design Artifact

Create `.saqifa-work/<service-slug>/03-database-design.md` containing:
1. **Timestamp** (`YYYY-MM-DD HH:mm GMT+3`) & Live SQL Inspection Summary.
2. **Mermaid `erDiagram`** showing all entities, primary/foreign keys (`{TableName}Id`), cardinalities, and relationships to shared lookup tables.
3. **Table & Column Specification** (Markdown table per entity: Column, SQL Type, Nullable, Constraints/Indexes, Notes — explicitly verifying `IsDeleted`, `DeletedAt`, `CreatedAt`, `CreatedBy`, `UpdatedAt`, `UpdatedBy`).
4. **Indexes & Data Invariants** (unique constraints on `BusinessKey`, composite indexes for portal list/filter queries, any concurrency token or atomic `ExecuteUpdate` invariant).
5. **EF Core Entity & `DbContext` Blueprint** (concise C# snippets showing `[JsonIgnore]`, `virtual`, explicit ID types, Fluent API config, global soft-delete query filter if used by sibling).
6. **DTO & Validation Blueprint** (`{Entity}Dto`, `{Entity}CreateDto`, `{Entity}UpdateDto`).
7. **Guarded EF Migration Template** (showing guarded `Up` + commented-out `Down`, plus `AmanaServices` / `BusinessShared` seed checklist if applicable).
8. **Transaction & Repository Boundaries** (strict `Controller -> Service -> Repository` map + where `CreateExecutionStrategy()` wraps multi-table writes).
9. **`## Checked vs Assumed` table** (`Item | Source | Status | Evidence`) + update `stages.design-db` in `service-manifest.yaml` and `run-metrics.yaml` (following `references/failure-and-resume-rules.md` on re-runs or MCP failures).

---

## Output Format to Developer

Present:
1. **Executive Summary** (table count, key invariants/indexes, shared lookup touchpoints, and any SQL MCP gaps to verify).
2. Inline preview of the **Mermaid `erDiagram`**.
3. Path to `.saqifa-work/<service-slug>/03-database-design.md`.
4. The explicit **Next Skill Handoff** block below.

---

## Next Skill Handoff

End your response with:

> ### Next Step
> Database schema, EF Core models, DTOs, and guarded migration blueprint are saved in `.saqifa-work/<service-slug>/03-database-design.md`.
> Run **`/saqifa-skills:design-workflow`** next to design and validate the HB 11-compliant Camunda 7 BPMN, decision matrix, and process variable contract.
