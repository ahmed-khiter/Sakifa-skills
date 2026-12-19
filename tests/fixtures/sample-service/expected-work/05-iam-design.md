# 05 — IAM & Authorization Design (Keycloak) — PermitRenewal (تجديد رخصة إنشائية)

- **Generated At**: 2026-12-19 13:05 GMT+3
- **Keycloak Version**: `26.1.0` (Dev Realm)
- **Root Group Path**: `/Services/permit renewal`

## 1. Keycloak Group Hierarchy

```mermaid
flowchart TD
    Root["/Services"] --> Svc["/Services/permit renewal\n[arabic: تجديد رخصة إنشائية]\n[process_definition_key: permit_renewal]"]
    Svc --> TR["/Services/permit renewal/TechnicalReviewer"]
    Svc --> DM["/Services/permit renewal/DepartmentManager"]
    Svc --> AD["/Services/permit renewal/Admin"]
    Svc --> AP["/Services/permit renewal/Applicant"]
```

## 2. Group Attributes Contract

| Group Path | Attribute Key | Attribute Value | Purpose |
| --- | --- | --- | --- |
| `/Services/permit renewal` | `arabic` | `تجديد رخصة إنشائية` | Employee Portal Arabic service label |
| `/Services/permit renewal` | `process_definition_key` | `permit_renewal` | Links Keycloak group tree to Camunda tasks |

## 3. `BusinessShared/Authorization/Groups.cs` Additions

```csharp
public static class PermitRenewal
{
    public const string Root = "Services/permit renewal";
    public const string TechnicalReviewer = "Services/permit renewal/TechnicalReviewer";
    public const string DepartmentManager = "Services/permit renewal/DepartmentManager";
    public const string Admin = "Services/permit renewal/Admin";
    public const string Applicant = "Services/permit renewal/Applicant";

    public static readonly string[] AllEmployeeRoles =
    {
        TechnicalReviewer,
        DepartmentManager,
        Admin
    };
}
```

## 4. Endpoint Authorization & Request-Level Guards

| Endpoint | Attribute | Request-Level Guard | Extra Policy |
| --- | --- | --- | --- |
| `POST /api/permit-renewal/requests` | `[GroupAuthorize(Groups.PermitRenewal.Applicant)]` | Ownership check on applicant national ID | `HolidayCheckingService` for Engineering Offices |
| `GET /api/permit-renewal/requests/{id}` | `[GroupAuthorize(Groups.PermitRenewal.AllEmployeeRoles)]` | `HasReadAccess(requestId, userInfo)` | Returns `403` if outside user scope |
| `POST /api/permit-renewal/requests/{id}/technical-decision` | `[GroupAuthorize(Groups.PermitRenewal.TechnicalReviewer)]` | `HasEditAccess(requestId, taskId, userInfo)` | Validates decision in `{2, 4, 100}` |
| `POST /api/permit-renewal/requests/{id}/manager-decision` | `[GroupAuthorize(Groups.PermitRenewal.DepartmentManager)]` | `HasEditAccess(requestId, taskId, userInfo)` | Decision + remarks only (parcel fields immutable per `D-003`) |
| `POST /api/permit-renewal/payment-callback` | `[UserAuthorize]` | Service account client verification | Idempotent invoice update |

## Checked vs Assumed

| Item | Source | Status | Evidence |
| --- | --- | --- | --- |
| Keycloak `26.1.0` group creation & attributes | Dev Keycloak MCP | CHECKED | Group `/Services/permit renewal` verified with `arabic` and `process_definition_key` |
| `Groups.cs` path alignment with BPMN `candidateGroups` | `04-workflow-design.md` | CHECKED | Exact string parity between `Groups.PermitRenewal.*` and BPMN XML |
| `[GroupAuthorize]` + `HasReadAccess` / `HasEditAccess` | `docs/standards/rules.md` Sec 3 & HB 13.1 | CHECKED | Applied across all controller actions and service methods |
| Service-to-service payment callback uses `[UserAuthorize]` | `mbmu-keycloak-overview` skill | CHECKED | Payment callback authenticates via service client account |
| Holiday guard enforced on Engineering Office resubmissions | Phase 0 `D-003` | CHECKED | `HolidayCheckingService` called before submit and resubmit |
