---
name: design-iam
description: Design and preview Keycloak IAM groups, attributes, test users, BusinessShared Groups.cs constants, [GroupAuthorize] attributes, and HasReadAccess/HasEditAccess rules for a Saqifa / MBMU service in realm amana. Cross-checks live DEV Keycloak against BPMN candidate groups and never executes writes without explicit confirmation. Use after design-workflow.
---

# Design IAM — Keycloak Realm `amana`, `Groups.cs` & Authorization Matrix

You are Stage 5 of the **Saqifa Delivery Pipeline**. Your job is to guarantee zero mismatch between Camunda BPMN `candidateGroups`, Keycloak realm `amana` group paths/attributes, `BusinessShared/Authorization/Groups.cs`, and controller/service authorization checks.

Read first:
- **Deterministic Gate Check (MANDATORY):** Run `scripts/check-stage-gate.ps1 -WorkDir .saqifa-work/<service-slug> -Stage design-iam` first. If it exits non-zero (Phase 0 not LOCKED, missing `04-workflow-design.md`, unconfirmed non-DEV environment, or Keycloak `VERSION_BLOCKED`), **STOP immediately** — never silently continue.
- `.saqifa-work/<service-slug>/service-manifest.yaml`, `01-service-intake.md`, `02-phase-0-decision-log.md`, and `04-workflow-design.md` (especially the **Candidate Groups Handoff List**)
- `docs/standards/rules.md` (section 3 Authorization) and `docs/standards/security.md` (if present)
- `src/Shared/BusinessShared/Authorization/Groups.cs`
- `references/mcp-tool-map.md`
- `references/mbmu-standards-cheatsheet.md`
- `references/failure-and-resume-rules.md`

---

## Step 1: Live DEV Keycloak Inspection (Read-Only)

1. Call `keycloak_server_info` (or `keycloak_connection`) and confirm:
   - Realm is **`amana`** (NEVER target `master` for writes).
   - Environment is **DEV / local** (Staging & Production are strictly read-only).
   - **Keycloak Version Gate (`21.0+` REQUIRED):** `keycloak-iam-mcp` and `GenericMcp.Keycloak` require **Keycloak 21+**. If `keycloak_server_info` reports a version lower than `21.0`, mark Keycloak **`NOT CHECKED` with the exact detected version**, set `mcpPreflight.keycloak.status: "VERSION_BLOCKED"` and `versionGatePassed: false` in `service-manifest.yaml`, and **BLOCK all IAM design/write steps** until the version discrepancy is resolved. Never silently continue on an unsupported version!
2. Inspect `/Services` (`keycloak_get_group` with `groupPath: "Services"`, `includeChildren: true`) and search by `process_definition_key` (`keycloak_search_groups` / `keycloak_find_groups`).
3. For EVERY candidate group extracted from `04-workflow-design.md`:
   - Classify it strictly into one of four buckets:
     1. **New service root or role group** (`/Services/{service}` and `/Services/{service}/{role}`): needs creation + `arabic` (and `process_definition_key` on root).
     2. **Existing shared group** (`xtp/engineering offices`, `All Services Monitor`): reuse as-is — NEVER recreate or modify.
     3. **Non-group actor / dynamic expression** (`citizen`, `service-account-citizen-client`, `${candidateUsers}`, `${starter}`, `${Requester}`): NOT a Keycloak user group — document runtime handling only.
     4. **Cross-service / external department group (`ask-owner`)**: belongs to another service or department — report as `ask-owner` and **NEVER modify or create it**.
4. If the NuGet Keycloak MCP is active, run `keycloak_plan_service_setup` (read-only) with `serviceName`, `bpmnXml`, `arabicName`, `processDefinitionKey`, and `testUsers: true` to compute the exact delta.
5. For any group that already exists on DEV, check eligibility (`keycloak_task_eligibility` or `keycloak_list_group_members`) to verify at least one active user can pick up tasks.

> **Personal Data Guard:** Real employee member lists contain emails and names. Report **counts** and role status only in artifacts — NEVER paste employee emails or personal details into markdown files.

---

## Step 2: Enforce MBMU IAM & Authorization Standards

1. **Exact Path Parity:**
   - Keycloak path: `/Services/{service}/{role}`
   - Camunda `candidateGroups`: `Services/{service}/{role}` (no leading slash)
   - `BusinessShared/Authorization/Groups.cs`: exact matching constant — character-for-character including spaces and casing!
2. **Required Attributes:**
   - Service root `/Services/{service}`:
     - `arabic`: official Arabic service name
     - `process_definition_key`: exact Camunda BPMN process ID
     - `manager_users` / `admins`: managed via the **Employee Portal permissions screen** (NOT via MCP for real employees!).
   - Role child `/Services/{service}/{role}`:
     - `arabic`: official Arabic role title shown in the portal.
3. **Portal Permission Channel Rule (CRITICAL):**
   - Real employee memberships, managers, and admins MUST be assigned through the Employee Portal permissions UI (`CoreAPI` writes the `roles_<login>` realm role attribute, assignment log, notifications, and task handoffs).
   - Keycloak MCP write tools are ONLY for DEV/local: creating the new service group tree, setting `arabic` / `process_definition_key` (always `changeMode: "merge"`, NEVER `replace`), and creating/assigning DEV test users (`mcp-test-{service}-{role}`, using `via: "business"` on NuGet MCP when available).
4. **Backend Code Enforcement:**
   - Register all constants in `BusinessShared/Authorization/Groups.cs` (zero magic strings).
   - Every controller/endpoint decorated with `[GroupAuthorize(...)]` (or `[UserAuthorize]` for service-to-service endpoints).
   - Every service method checks `HasReadAccess` / `HasEditAccess` before returning or mutating request data.
5. **External Prerequisites Outside MCP:**
   - Explicitly list **Camunda engine authorizations** (granted by Camunda administrator per group) and **production portal role assignments** as deployment prerequisites.

---

## Step 3: Preview-Only Keycloak Plan (NO SILENT WRITES!)

- If the developer has `MCP_MODE=read-write` on DEV, you MAY run write tools in **`preview` mode ONLY** (`apply: "preview"` / `mode: "preview"`) to capture exact diffs and `previewHash` / `previewId`.
- **NEVER call `execute`** until the developer explicitly reviews the preview table and says "execute on DEV".
- After any approved execute on DEV, verify with `keycloak_get_group` and `keycloak_task_eligibility` (note: services cache groups/roles for ~20 seconds).

---

## Step 4: Write the IAM Design Artifact

Create `.saqifa-work/<service-slug>/05-iam-design.md` containing:
1. **Timestamp** (`YYYY-MM-DD HH:mm GMT+3`) & Live Keycloak DEV Verification Summary (realm `amana`, version, existing vs. missing groups).
2. **Mermaid `flowchart TD`** showing the `/Services/{service}` group hierarchy, attributes, shared groups, and portal/citizen actor paths.
3. **Keycloak Group Provisioning Blueprint Table:**
   - `Keycloak Path | Camunda candidateGroups | Bucket (New / Shared / Non-Group / ask-owner) | Attributes (arabic, process_definition_key) | DEV Test User | Status`
4. **`BusinessShared/Authorization/Groups.cs` Code Blueprint** (exact C# constants matching existing repo style).
5. **Endpoint & Service Authorization Matrix:**
   - `Endpoint / Action | HTTP | [GroupAuthorize] / [UserAuthorize] | HasReadAccess / HasEditAccess Rule | Citizen / EngOffice Notes`
6. **Preview Execution Plan & Post-Deploy Manual Checklist** (Camunda authorizations, Portal permissions UI setup for real managers/employees, ~20s cache note).
7. **`## Checked vs Assumed` table** + update `stages.design-iam` in `service-manifest.yaml` and `run-metrics.yaml`.

---

## Output Format to Developer

Present:
1. **Executive Summary** (new groups to create, shared groups reused, any `ask-owner` flags, attribute parity verification, and DEV preview status).
2. Inline preview of the **Mermaid group hierarchy** and the **Keycloak Group Provisioning table**.
3. Path to `.saqifa-work/<service-slug>/05-iam-design.md`.
4. Explicit **Ask Before Execute** prompt if the developer wants to execute the DEV group/test-user creation now.
5. The explicit **Next Skill Handoff** block below.

---

## Next Skill Handoff

End your response with:

> ### Next Step
> Keycloak IAM hierarchy, `Groups.cs` blueprint, and endpoint authorization matrix are saved in `.saqifa-work/<service-slug>/05-iam-design.md`.
> Run **`/saqifa-skills:design-gis`** next to inspect live ArcGIS DEV layers, lock spatial contracts (`WKID 9357`, `DISTRICT_ID`, `returnTrueCurves: false`, parcel locking), and design backend + Angular GIS integration (or jump to **`/saqifa-skills:plan-implementation`** if Phase 0 confirmed zero GIS touchpoints).
