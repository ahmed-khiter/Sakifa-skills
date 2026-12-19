# 03 — Database Design — PermitRenewal (تجديد رخصة إنشائية)

- **Generated At**: 2026-12-19 11:45 GMT+3
- **Database**: `PermitRenewalDB` (SQL Server `16.0`, EF Core Migrations)
- **Standards**: PascalCase tables/columns, `{TableName}Id` FKs, soft delete (`IsDeleted`, `DeletedAt`), audit columns (`CreatedAt`, `CreatedBy`, `UpdatedAt`, `UpdatedBy`), guarded `Up` + commented `Down`, `CreateExecutionStrategy()`.

## 1. Entity Relationship Diagram

```mermaid
erDiagram
    PermitRenewalRequest ||--o{ PermitRenewalAttachment : "has"
    PermitRenewalRequest ||--o{ PermitRenewalDecisionHistory : "records"
    PermitRenewalRequest ||--o| PermitRenewalInvoice : "bills"

    PermitRenewalRequest {
        int PermitRenewalRequestId PK
        nvarchar BusinessKey UK
        nvarchar OriginalPermitNumber
        nvarchar ParcelNumber
        nvarchar PlanNumber
        nvarchar DistrictId
        nvarchar ZoneCode
        int RenewalDurationMonths
        int StatusId
        bit HasToPay
        bit HasAlreadyPayedInvoice
        nvarchar ApplicantNationalId
        nvarchar ApplicantType
        bit IsDeleted
        datetime2 DeletedAt
        datetime2 CreatedAt
        nvarchar CreatedBy
        datetime2 UpdatedAt
        nvarchar UpdatedBy
    }

    PermitRenewalAttachment {
        int PermitRenewalAttachmentId PK
        int PermitRenewalRequestId FK
        nvarchar AttachmentTypeCode
        nvarchar StorageDocumentId
        nvarchar FileName
        bigint FileSizeBytes
        bit IsDeleted
        datetime2 DeletedAt
        datetime2 CreatedAt
        nvarchar CreatedBy
        datetime2 UpdatedAt
        nvarchar UpdatedBy
    }

    PermitRenewalDecisionHistory {
        int PermitRenewalDecisionHistoryId PK
        int PermitRenewalRequestId FK
        nvarchar TaskDefinitionKey
        int DecisionStatusId
        nvarchar Remarks
        bit ComplianceChecklistPassed
        bit IsDeleted
        datetime2 DeletedAt
        datetime2 CreatedAt
        nvarchar CreatedBy
        datetime2 UpdatedAt
        nvarchar UpdatedBy
    }

    PermitRenewalInvoice {
        int PermitRenewalInvoiceId PK
        int PermitRenewalRequestId FK
        nvarchar InvoiceNumber UK
        decimal AmountSar
        int InvoiceStatusId
        datetime2 PaidAt
        bit IsDeleted
        datetime2 DeletedAt
        datetime2 CreatedAt
        nvarchar CreatedBy
        datetime2 UpdatedAt
        nvarchar UpdatedBy
    }
```

## 2. EF Core Entity & Repository Rules

- Every entity implements soft delete (`IsDeleted`, `DeletedAt`) and audit trail (`CreatedAt`, `CreatedBy`, `UpdatedAt`, `UpdatedBy`) with explicit scalar ID types (`int` / `string`, never `object`).
- Collection navigation properties carry `[JsonIgnore]` and `virtual` modifiers.
- `DistrictId` stores the zero-padded `DISTRICT_ID` (`nvarchar(20)`) — `DISTRICTCODE` is not stored.
- Unique filtered index `UX_PermitRenewalRequest_BusinessKey` on `(BusinessKey) WHERE IsDeleted = 0`.
- Active-request invariant index `IX_PermitRenewalRequest_ParcelNumber_StatusId` supports fast parcel-conflict lookups alongside `ParcelRequestLock`.

## 3. Guarded Migration Pattern (`Up` + Commented `Down`)

```csharp
protected override void Up(MigrationBuilder migrationBuilder)
{
    migrationBuilder.Sql(@"
IF OBJECT_ID(N'[dbo].[PermitRenewalRequest]', N'U') IS NULL
BEGIN
    CREATE TABLE [dbo].[PermitRenewalRequest] (
        [PermitRenewalRequestId] INT IDENTITY(1,1) NOT NULL CONSTRAINT [PK_PermitRenewalRequest] PRIMARY KEY,
        [BusinessKey] NVARCHAR(64) NOT NULL,
        [OriginalPermitNumber] NVARCHAR(50) NOT NULL,
        [ParcelNumber] NVARCHAR(50) NOT NULL,
        [PlanNumber] NVARCHAR(50) NOT NULL,
        [DistrictId] NVARCHAR(20) NOT NULL,
        [ZoneCode] NVARCHAR(32) NOT NULL,
        [RenewalDurationMonths] INT NOT NULL,
        [StatusId] INT NOT NULL,
        [HasToPay] BIT NOT NULL DEFAULT(0),
        [HasAlreadyPayedInvoice] BIT NOT NULL DEFAULT(0),
        [ApplicantNationalId] NVARCHAR(20) NOT NULL,
        [ApplicantType] NVARCHAR(30) NOT NULL,
        [IsDeleted] BIT NOT NULL DEFAULT(0),
        [DeletedAt] DATETIME2 NULL,
        [CreatedAt] DATETIME2 NOT NULL,
        [CreatedBy] NVARCHAR(100) NOT NULL,
        [UpdatedAt] DATETIME2 NULL,
        [UpdatedBy] NVARCHAR(100) NULL
    );
END");
}

protected override void Down(MigrationBuilder migrationBuilder)
{
    // Commented out per HB 10.2: guarded Up migrations never drop production tables automatically.
    // migrationBuilder.DropTable(name: "PermitRenewalRequest");
}
```

## 4. Transaction Strategy (HB 7.8)

Multi-table writes wrap EF Core transactions inside `_context.Database.CreateExecutionStrategy()` with default `ReadCommitted` isolation and explicit `await transaction.CommitAsync()`. Remote calls (Camunda, ArcGIS, Payment) execute **after** commit (or as a single final Camunda call before commit on short manager actions), never as multiple remote calls inside a transaction.

## Checked vs Assumed

| Item | Source | Status | Evidence |
| --- | --- | --- | --- |
| Target SQL Server version `16.0` | Dev SQL MCP preflight | CHECKED | Detected SQL Server `16.0` (`versionGatePassed: true`) |
| `PermitRenewalDB` schema conflict check | Dev SQL MCP catalog query | CHECKED | No existing `PermitRenewal*` tables in dev database |
| `DistrictId` (`nvarchar(20)`) contract | Phase 0 `D-002` | CHECKED | Zero-padded string `DISTRICT_ID`; `DISTRICTCODE` excluded |
| Guarded `Up` + commented `Down` + `CreateExecutionStrategy()` | `docs/standards/rules.md` Sec 3 | CHECKED | Matches HB 7.8 and HB 10.2 requirements |
| Attachment binary storage via shared Document service | `SplitAndMerge` reference sibling | ASSUMED | `StorageDocumentId` stores external DMS reference; verify DMS bucket key during Phase 2 |
