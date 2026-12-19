# 5-MCP Tool Map (npm & NuGet Variants)

- **Last Reviewed:** 2026-12-19
- **Owner:** Platform Engineering / MCP Maintainers
- **Update Trigger:** Any tool rename, version-gate change, or new release of the 5 npm or NuGet MCP servers (`scripts/sync-skill-refs.ps1` MUST be re-run after every edit).

Every skill in `saqifa-skills` works identically whether the developer runs the **npm (`npx -y`)** MCP packages or the **NuGet (`dnx --yes`)** MCP packages. Where a tool name or preview parameter differs slightly between the two distributions, use the mapping table below and check whichever tool is registered in your active session.

---

## 1. Distribution Overview

| Domain | npm Package (`npx -y <pkg>`) | NuGet Package (`dnx <pkg> --yes`) | Default Mode | Write Capability |
|---|---|---|---|---|
| **Camunda 7 Workflow** | `@ahmed-khiter/camunda-workflow-mcp` | `GenericMcp.Camunda` | `read-only` | Guarded DEV writes (`preview` -> human confirm -> `execute`) |
| **Keycloak IAM** | `@ahmed-khiter/keycloak-iam-mcp` | `GenericMcp.Keycloak` | `read-only` | Guarded DEV writes (`preview` -> human confirm -> `execute`) |
| **ArcGIS REST / GIS** | `arcgis-server-mcp` | `GenericMcp.ArcGis` | `read-only` | Strictly read-only |
| **SQL Server** | `sqlserver-readonly-mcp` | `GenericMcp.SqlServer` | `read-only` | Strictly read-only (checked `SELECT` only) |
| **Elasticsearch Logs** | `elasticsearch-logs-mcp` | `GenericMcp.Elasticsearch` | `read-only` | Strictly read-only |

---

## 2. Write-Safety Protocol (Mandatory Across All Write Tools)

- **DEV / local only:** Never execute a write tool against Staging or Production even if `MCP_MODE=read-write` is set. Always verify the target environment first via `*_server_info` / `*_connection`.
- **Two-step preview -> confirm -> execute:**
  - **npm variant:** Call without `apply` (or `apply: "preview"`), present the exact diff/summary and warnings to the developer, wait for explicit approval, then call again with `apply: "execute"` and `expectedHash: "<previewHash>"`. On `GUARD_MISMATCH`, re-preview.
  - **NuGet variant:** Call with `mode: "preview"`, show the exact diff/summary and warnings to the developer, wait for explicit approval, then call again with `mode: "execute"` and `previewId: "<previewId>"` (identical arguments). If preview returns `blocked`, stop immediately.
- **No silent writes:** Every `design-*` and `verify-and-debug` skill defaults to **preview only** until the developer explicitly says "execute".

---

## 3. Side-by-Side Tool Mapping

### A. Camunda 7 (`camunda_*`)

| Capability | npm (`@ahmed-khiter/camunda-workflow-mcp`) | NuGet (`GenericMcp.Camunda`) | Type |
|---|---|---|---|
| Server & connection status | `camunda_server_info` | `camunda_server_info`, `camunda_connection` | Read |
| List process definitions | `camunda_list_process_definitions` | `camunda_list_deployments`, `camunda_get_definition` | Read |
| Get definition + BPMN XML | `camunda_get_process_definition` (`includeBpmn: true`) | `camunda_get_definition` (`includeXml: true`) | Read |
| List deployments | `camunda_list_deployments` | `camunda_list_deployments` | Read |
| Find / diagnose request by business key | `camunda_diagnose_instance` (`businessId`), `camunda_list_instances` | `camunda_find_request` (`businessKey`), `camunda_diagnose_instance`, `camunda_list_instances` | Read |
| Active tasks / queues | `camunda_list_user_tasks` | `camunda_get_tasks`, `camunda_list_user_tasks` | Read |
| History & audit trail | `camunda_diagnose_instance` / `camunda_list_instances` (`state: "any"`) | `camunda_get_history` | Read |
| Process / task variables | `camunda_get_variables` | `camunda_get_variables` | Read |
| Open incidents | `camunda_list_incidents` | `camunda_list_incidents` | Read |
| Build & validate BPMN | `camunda_build_bpmn` | `camunda_build_bpmn` | Local / Read |
| Deploy BPMN | `camunda_deploy_process` | `camunda_deploy` | Guarded Write |
| Start test instance | `camunda_start_instance` | `camunda_start_instance` | Guarded Write |
| Resolve / retry incidents | `camunda_resolve_incidents` | `camunda_resolve_incidents` | Guarded Write |
| Cancel instance | `camunda_cancel_instance` | `camunda_cancel_instance` | Guarded Write |
| Task & migration operations (NuGet extras) | — | `camunda_assign_task`, `camunda_complete_task`, `camunda_set_variables`, `camunda_migrate`, `camunda_move`, `camunda_list_version_instances` | Guarded Write / Read |

> **RTL Business Key Tip:** Citizen SMS and notices often reverse digit groups (`9001-10-48` vs `48-10-9001`). Always try the business key as given first, then with hyphen-separated groups reversed, and report which form matched.

---

### B. Keycloak IAM (`keycloak_*`)

| Capability | npm (`@ahmed-khiter/keycloak-iam-mcp`) | NuGet (`GenericMcp.Keycloak`) | Type |
|---|---|---|---|
| Server, realm & mode check | `keycloak_server_info`, `keycloak_list_realms` | `keycloak_server_info`, `keycloak_connection`, `keycloak_list_realms` | Read |
| Read exact group + children + attributes | `keycloak_get_group` (`groupPath`, `includeChildren: true`) | `keycloak_get_group` | Read |
| Search groups / filter by attribute | `keycloak_search_groups` (`includeDescendants: true`, `attributeFilter`) | `keycloak_find_groups` | Read |
| List direct group members | `keycloak_list_group_members` | `keycloak_list_group_members` | Read |
| Inspect single user & discrepancies | — (check Admin Console or member lists) | `keycloak_get_user` | Read |
| Plan new service groups from BPMN | Perform manually via `keycloak_get_group` + `keycloak_search_groups` | `keycloak_plan_service_setup` | Read |
| Check who can act on candidate groups | `keycloak_get_group` + `keycloak_list_group_members` | `keycloak_task_eligibility` | Read |
| Create / ensure group path | `keycloak_create_group` (`parentPath`, `name`, `attributes`) | `keycloak_ensure_group` | Guarded Write |
| Update group attributes | `keycloak_set_group_attributes` (`changeMode: "merge"`) | `keycloak_set_attributes` | Guarded Write |
| Manage group membership (DEV test users) | `keycloak_set_group_members` | `keycloak_set_group_members`, `keycloak_set_membership` (`via: "business"`), `keycloak_create_user`, `keycloak_set_roles` | Guarded Write |

> **Attribute Merge Rule:** Always use `changeMode: "merge"` when updating Keycloak group attributes. Using `replace` deletes `process_definition_key` and detaches the service from its groups.
> **Portal Permissions Rule:** Real employee role assignments MUST go through the Employee Portal permissions screen (`CoreAPI` writes `roles_<login>` realm role records, assignment logs, and task reassignments). Use Keycloak write tools on DEV only for new service groups, attributes, and `mcp-test-*` users.

---

### C. ArcGIS REST / GIS (`arcgis_*` / `gis_*`)

| Capability | npm (`arcgis-server-mcp`) | NuGet (`GenericMcp.ArcGis`) | Type |
|---|---|---|---|
| Health & connection check | `arcgis_server_info` | `gis_connection`, `gis_health` | Read |
| Service catalog / layer inventory | `arcgis_list_services`, `arcgis_service_info` | `gis_catalog`, `gis_list_services`, `gis_service_info` | Read |
| Layer schema, fields, geometry type, WKID | `arcgis_layer_info` | `gis_layer_info` | Read |
| Coded-value domains & distinct values | `arcgis_list_domains`, `arcgis_distinct_values` | `gis_list_domains`, `gis_distinct_values` | Read |
| Attribute query & statistics | `arcgis_query`, `arcgis_query_statistics`, `arcgis_get_feature` | `gis_query`, `gis_query_statistics`, `gis_get_feature` | Read |
| Spatial query / identify / geometry ops | `arcgis_spatial_query`, `arcgis_identify`, `arcgis_geometry_op` | `gis_spatial_query`, `gis_identify`, `gis_geometry_op` | Read |
| Attachments | `arcgis_list_attachments` | `gis_list_attachments` | Read |
| Request features & parcel lock checks | `arcgis_query` against service layers & lock layer (`CURRENTREQUEST_ID`) | `gis_find_request_features`, `gis_check_locks` | Read |

---

### D. SQL Server (`sql_*`)

| Capability | npm (`sqlserver-readonly-mcp`) | NuGet (`GenericMcp.SqlServer`) | Type |
|---|---|---|---|
| Connection & databases | `sql_server_info`, `sql_list_databases` | `sql_connection`, `sql_catalog` | Read |
| List tables & row counts | `sql_list_tables` | `sql_describe` (without table) | Read |
| Describe table / columns / indexes / FKs | `sql_describe_table` | `sql_describe` (with table) | Read |
| Execute read-only `SELECT` query | `sql_query` | `sql_query` | Read |
| Find request row across service DBs | `sql_query` (targeted `SELECT`) | `sql_find_request` | Read |
| Detect EF model vs DB schema drift | `sql_describe_table` + compare with EF models | `sql_schema_drift` | Read |
| Inspect / compare stored procedures | `sql_list_procedures`, `sql_get_procedure_definition` | `sql_compare_procedure` | Read |

---

### E. Elasticsearch Logs (`elasticsearch_*`)

| Capability | npm (`elasticsearch-logs-mcp`) | NuGet (`GenericMcp.Elasticsearch`) | Type |
|---|---|---|---|
| Connection, targets & health | `elasticsearch_server_info`, `elasticsearch_list_targets`, `elasticsearch_get_mapping` | `elasticsearch_connection` | Read |
| Search logs by business key / request ID | `elasticsearch_search_logs` | `elasticsearch_search_request` | Read |
| Search logs by correlation / trace ID | `elasticsearch_search_correlation` | `elasticsearch_search_correlation` | Read |
| Aggregate errors by service/level | `elasticsearch_aggregate_errors` | — | Read |

---

## 4. Which Skills Use Which MCPs

| Skill | Camunda | Keycloak | ArcGIS / GIS | SQL Server | Elasticsearch |
|---|---|---|---|---|---|
| `start-service` | Check | Check | Check | Check | Check |
| `grill-srs` | Read | Read | Read | Read | — |
| `design-db` | — | — | — | Read | — |
| `design-workflow` | Read + Preview | Read | — | — | — |
| `design-iam` | Read | Read + Preview | — | — | — |
| `design-gis` | — | — | Read | — | — |
| `plan-implementation` | Read (optional) | Read (optional) | Read (optional) | Read (optional) | — |
| `verify-and-debug` | Read (+ guarded repair) | Read | Read | Read | Read |
| `handoff-and-guides` | Read (metadata) | Read (metadata) | Read (metadata) | — | — |
| `prepare-pr` | — | — | — | — | — |

---

## 5. Graceful Fallback When an MCP Is Offline or Disabled

If any `*_connection` / `*_server_info` call returns `disabled`, `unauthenticated`, or is unavailable:
1. Explicitly mark that system as **NOT CHECKED** (never assume it is healthy or empty).
2. Continue checking all remaining available MCPs and repository source files.
3. Record every unchecked assumption in the current artifact's **Open Verification Items** table so nothing slips into production unchecked.
