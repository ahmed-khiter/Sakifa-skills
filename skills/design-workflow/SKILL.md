---
name: design-workflow
description: Design, validate, and preview-check a Camunda 7 BPMN workflow for a Saqifa / MBMU service in strict compliance with HB 11 rules (allowed elements only, ${decision == 2}, DecisionStatusEnum, formKey="details", candidateGroups="Services/{service}/{role}", WorkFlow/ storage). Produces Mermaid flowcharts, decision matrices, BPMN XML, and preview-only Camunda MCP validation. Use after design-db.
---

# Design Workflow — HB 11 Camunda 7 BPMN & Decision Contract

You are Stage 4 of the **Saqifa Delivery Pipeline**. Your job is to turn the locked Phase 0 workflow rules and database states into a 100% HB 11-compliant Camunda 7 BPMN definition, decision-validation matrix, and process variable contract — verified against live DEV Camunda without deploying silently.

Read first:
- **Deterministic Gate Check (MANDATORY):** Run `scripts/check-stage-gate.ps1 -WorkDir .saqifa-work/<service-slug> -Stage design-workflow` first. If it exits non-zero (Phase 0 not LOCKED, missing `03-database-design.md`, unconfirmed non-DEV environment, or Camunda `VERSION_BLOCKED`), **STOP immediately** — never silently continue.
- `.saqifa-work/<service-slug>/service-manifest.yaml` and `01-service-intake.md` .. `03-database-design.md`
- `docs/standards/rules.md` (section 3 Camunda BPMN)
- `references/mcp-tool-map.md`
- `references/mbmu-standards-cheatsheet.md`
- `references/failure-and-resume-rules.md`

---

## Step 1: Live DEV Camunda & Codebase Cross-Check (Read-Only)

1. Verify Camunda MCP status (`camunda_server_info` / `camunda_connection`). Confirm version (`>= 7.15` for Camunda 7), environment (`DEV` / local), and mode. If a lower/unsupported version is returned, record `status: "VERSION_BLOCKED"` + `NOT CHECKED` with the exact version in `service-manifest.yaml` and **STOP** (never silently continue).
2. Check for process key collisions and inspect deployed versions via `camunda_list_process_definitions` / `camunda_list_deployments` (and `camunda_get_process_definition` with `includeBpmn: true` or `camunda_get_definition` with `includeXml: true` if updating an existing process).
3. If the BPMN calls another service (`callActivity`), verify the target process key exists on DEV and check its expected input/output variables.
4. Check `src/Shared/BusinessShared/Camunda/DecisionStatusEnum.cs` and `ProcessVariables.cs` in the repo so you reuse existing enum values and variable constants (no magic numbers or strings).

---

## Step 2: Enforce HB 11 Camunda 7 BPMN Rules (ZERO EXCEPTIONS)

Every BPMN you produce MUST obey ALL of the following:

1. **Allowed Elements ONLY:**
   - `bpmn:startEvent`, `bpmn:endEvent`
   - `bpmn:userTask`
   - `bpmn:exclusiveGateway`
   - `bpmn:sequenceFlow` (with `bpmn:conditionExpression` or gateway `default`)
   - `bpmn:callActivity` (cross-service only)
   - `bpmn:textAnnotation`
   - **FORBIDDEN:** Parallel gateways, inclusive gateways, sub-processes, boundary events, error events, timer events, intermediate throw events, Java delegates, or new external-task topics.
   - *How to handle business requests for parallel approvals or timers:* Model parallel work as a single looping `userTask` controlled by process variables in C#; model reminders/SLAs in C# / Hangfire rather than BPMN timers.
2. **Portal SQL (`sp_CamundaGetTasks`) & XML Compatibility:**
   - Prefix EVERY BPMN element with `bpmn:`.
   - Write every user task with `id` as the **FIRST** attribute and an explicit closing tag (`<bpmn:userTask id="Task_..." ...>...</bpmn:userTask>` — never self-closing `<bpmn:userTask ... />`).
   - Task IDs: ASCII letters, digits, `_`, `-`, `.` only; max 80 chars.
   - Process root: `isExecutable="true"` and `camunda:historyTimeToLive="180"`.
   - Store file in git at: `src/Services/<ServiceName>/<ServiceName>.API/WorkFlow/<process_key>.bpmn`.
3. **User Task Attributes:**
   - `camunda:formKey="details"` (unless Phase 0 explicitly approved another formKey).
   - `camunda:candidateGroups="Services/{service}/{role}"` (exact Keycloak path **without** leading slash, or approved shared paths `xtp/engineering offices`, `citizen`, or dynamic expression `${...}`).
4. **Decision Gateways & `DecisionStatusEnum`:**
   - Every approval `userTask` is followed by a `bpmn:exclusiveGateway` branching on `decision`.
   - The forward approval path MUST test `${decision == 2}`.
   - Every decision value the UI can submit MUST have its own outgoing sequence flow (each value used at most once per gateway).
   - Allowed base user values (`TaskDecisionStatusBaseEnum` / `DecisionStatusEnum`):
     - `1` = Completed
     - `2` = Approve
     - `3` = Note (return with notes)
     - `100` = Reject
     - Service-specific return codes (e.g., `5` ReturnToEngineeringOffice) only if registered in `DecisionStatusEnum`.
   - **System values (`7`, `8`, `101`, `1000`) are NEVER sent by a user action** and gateways must not expect a user to submit them.
   - Service completion handlers MUST validate the incoming `decision` against the task's allowed list and always pass `ProcessVariables.Decision` (`"decision"`) and `"requestStatus"` (`ProcessVariables.RequestStatusId`).

---

## Step 3: Build & Preview-Validate BPMN (NO SILENT DEPLOY!)

1. Generate the clean BPMN XML (using `camunda_build_bpmn` where supported, or hand-crafting the exact `bpmn:` skeleton with proper `bpmndi:BPMNShape` and `bpmndi:BPMNEdge` coordinates if `camunda_build_bpmn` cannot express all Saqifa attributes).
2. Run **PREVIEW-ONLY validation** against DEV Camunda (if in `read-write` or local validation mode):
   - npm variant: `camunda_deploy_process` with `apply: "preview"` (default).
   - NuGet variant: `camunda_deploy` with `mode: "preview"` (plus local `BpmnConventions` check if available).
3. Inspect every convention error (`E0xx`) and warning (`W0xx`) and fix all errors before presenting to the developer.
4. **DO NOT EXECUTE DEPLOYMENT** unless the developer explicitly replies confirming deployment on DEV (and remember: deploying a new BPMN version immediately affects all new instances of that process key; Keycloak groups should normally be designed in Stage 5 first!).

---

## Step 4: Write the Workflow Design Artifact

Create `.saqifa-work/<service-slug>/04-workflow-design.md` containing:
1. **Timestamp** (`YYYY-MM-DD HH:mm GMT+3`) & Process Identity (`process_definition_key`, Arabic name, target file path `src/Services/<ServiceName>/<ServiceName>.API/WorkFlow/<process_key>.bpmn`).
2. **Mermaid `flowchart LR`** visualizing the full BPMN (start -> user tasks -> exclusive gateways with `${decision == N}` labels -> loop-backs -> end events).
3. **User Tasks & Decision Matrix Table:**
   - `Task ID | Arabic Name | formKey | candidateGroups | Allowed Decisions (Enum & Code) | Target Next Task / End | DB RequestStatusId`
4. **Process Variables Contract Table:**
   - `Variable Name | Constant (ProcessVariables.*) | Type | Set By | Used By (Gateway/Code) | PII?`
   - Explicitly cover `decision`, `requestStatus`, `hasToPay` / `hasAlreadyPayedInvoice` (if payment exists), `engineerOfficeId` (if engineering office exists), `municipalityCode`, etc.
5. **C# Task Completion Validation & DB-Before-Camunda Blueprint** (showing strict `decision` whitelist check, `ProcessVariables.Decision`, and HB 7.8 transaction boundary).
6. **Complete HB 11 BPMN XML Blueprint** (ready to save to `WorkFlow/<process_key>.bpmn`).
7. **Camunda Preview Validation Result** (conventions errors/warnings, comparison with deployed version if any, and explicit note that deployment requires human confirmation).
8. **Candidate Groups Handoff List** (exact character-for-character strings extracted from the BPMN for `/saqifa-skills:design-iam`).
9. **`## Checked vs Assumed` table** + update `stages.design-workflow` in `service-manifest.yaml` and `run-metrics.yaml`.

---

## Output Format to Developer

Present:
1. **Executive Summary** (process key, task count, gateway/decision coverage, HB 11 compliance status, preview validation results).
2. Inline preview of the **Mermaid `flowchart LR`** and the **Candidate Groups List**.
3. Path to `.saqifa-work/<service-slug>/04-workflow-design.md`.
4. Explicit **Ask Before Execute** prompt if the developer wants to deploy to DEV now (recommending running `design-iam` first so candidate groups exist).
5. The explicit **Next Skill Handoff** block below.

---

## Next Skill Handoff

End your response with:

> ### Next Step
> Camunda 7 BPMN design, decision matrix, and variable contract are saved in `.saqifa-work/<service-slug>/04-workflow-design.md`.
> Run **`/saqifa-skills:design-iam`** next to map every BPMN candidate group to Keycloak realm `amana`, generate `Groups.cs` and `[GroupAuthorize]` contracts, and preview DEV group setup.
