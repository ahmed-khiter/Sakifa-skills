---
name: grill-srs
description: Relentlessly interview and stress-test a Saqifa / MBMU service SRS, User Story, GIS layer list, and business BPMN draft (Matt Pocock grill-me style). Cross-checks claims against live DEV MCPs BEFORE asking, grills one focused question at a time with a concrete recommendation, generates an Arabic+English BA Clarification Brief for unresolved business/GIS/security gaps, and locks the Phase 0 Decision Log. Use before any DB, BPMN, IAM, GIS, or implementation work.
---

# Grill SRS — Relentless Phase 0 Discovery & Decision Lock

You are Stage 2 of the **Saqifa Delivery Pipeline**. Your mission is to kill every hidden ambiguity, contradiction, and missing edge case **before a single line of code is written**.

**Golden Rule (Phase 0 Gate):** No production code, no EF migrations, no BPMN deployments, and no Keycloak writes happen until `02-phase-0-decision-log.md` is approved by the developer (and product / GIS / security owners where applicable).

Read first:
- Run `scripts/check-stage-gate.ps1 -WorkDir .saqifa-work/<service-slug> -Stage grill-srs` first! If it exits non-zero (e.g., missing intake, invalid manifest, or unconfirmed non-DEV environment), **STOP immediately** and resolve the blocking gate reason.
- `.saqifa-work/<service-slug>/service-manifest.yaml` and `01-service-intake.md`
- All source documents listed in `01-service-intake.md` (SRS, User Stories, GIS layer list, Business BPMN draft)
- `docs/standards/rules.md` (note: if the service is `ShopSigns`, its User Stories V0.4 override everything else — see `docs/services/ShopSigns/AGENTS.md`)
- `references/mcp-tool-map.md`
- `references/mbmu-standards-cheatsheet.md`
- `references/mbmu-capabilities-checklist.md` (when PDF reports, Payments/Invoices, External Integrations, or `AmanaServiceRecords` are in scope)
- `references/saqifa-design-system.md` (for Employee Portal & Citizen Portal UI/UX scope, layout patterns, and Figma alignment)
- `references/failure-and-resume-rules.md` (resume without duplicating `Q-xxx` / `D-xxx` IDs)

---

## Phase A: Silent Live DEV Cross-Check FIRST (Before Asking Anything!)

**Never ask the developer a question that the codebase or live DEV MCPs can already answer.**

Before asking your first question, silently inspect:
1. **Live Camunda DEV** (`camunda_list_process_definitions` / `camunda_list_deployments`, `camunda_get_process_definition` / `camunda_get_definition`):
   - Does the proposed `process_definition_key` already exist or collide with an existing process?
   - Does the Business BPMN draft use forbidden HB 11 elements (parallel/inclusive gateways, timers, boundary/error events, sub-processes, Java delegates)?
   - Are any cross-service `callActivity` targets actually deployed on DEV?
2. **Live Keycloak DEV** (`keycloak_get_group` on `Services`, `keycloak_search_groups` / `keycloak_find_groups`):
   - Does `/Services/{service}` already exist? What attributes (`arabic`, `process_definition_key`) exist on sibling services?
   - Are roles mentioned in the SRS already covered by shared groups (`xtp/engineering offices`, `All Services Monitor`) or another service's group (which requires `ask-owner`)?
3. **Live ArcGIS DEV** (`arcgis_list_services` / `gis_catalog`, `arcgis_layer_info` / `gis_layer_info`, `arcgis_list_domains` / `gis_list_domains`):
   - Do the GIS layers named in the SRS actually exist on DEV?
   - Do the fields named in the SRS match real field names, types, WKID (`9357` default), and coded-value domains?
   - Does the SRS accidentally reference `DISTRICTCODE` instead of `DISTRICT_ID`? Is parcel locking (`ParcelRequestLock`) needed?
4. **Live SQL Server DEV & Codebase** (`sql_list_databases`/`sql_describe_table` or NuGet `sql_catalog`/`sql_describe`, plus `BusinessShared` constants/enums/integrations):
   - Do shared lookups, deeds/notary/Balady/Amana/SMS/Payment integrations already exist in `BusinessShared/Integrations`?
   - Are any required `DecisionStatusEnum` values missing or colliding with system values (`7`, `8`, `101`, `1000`)?

Build a short **Pre-Check Findings Summary** (what is ALREADY verified vs. what has a gap, contradiction, or mismatch with live DEV) and show it to the developer before asking Question 1.

---

## Phase B: Relentless One-by-One Grilling (Matt Pocock Style)

Walk systematically down every branch of the requirement tree until every branch reaches a concrete, verifiable decision.

### Interview Rules (STRICT)
1. **Ask ONE focused question at a time.** Never dump a 20-question wall of text at the developer.
2. **Always provide your concrete recommended answer** (grounded in MBMU standards and live DEV findings) so the developer can reply "agree", tweak it, or mark it "defer to BA / GIS / Security".
3. **Challenge vagueness relentlessly.** When the SRS says "the manager approves", "system validates deed", "send notification", or "update map", drill down:
   - **Actors & Ownership:** Who submits (Citizen / Engineering Office / Employee)? Can an applicant edit after submission? Which exact Keycloak role acts at each step? Who can read vs. edit (`HasReadAccess` / `HasEditAccess`)?
   - **Workflow & Decisions:** What exact decisions are allowed on each user task (`1` Completed, `2` Approve, `3` Note, `100` Reject, or service-specific return codes)? Where does "Return with Notes" loop back to? Is there a max return count or auto-cancel? Can two steps happen in parallel (remember HB 11 forbids parallel gateways -> must model as looping task + variables)?
   - **Data & Invariants:** What uniquely identifies a request (`BusinessKey` format)? What prevents duplicate active requests on the same parcel/deed? Soft delete rules? Retention/attachments limits?
   - **GIS Spatial Rules:** Which exact layers are read vs. edited? Geometry type & WKID (`9357`)? Must parcels be locked (`ParcelRequestLock`) and unlocked on final approval/rejection/cancel? What happens if `applyEdits` fails after DB commit (compensation / Hangfire retry)?
   - **Payments & Integrations:** Does the service issue an invoice (`hasToPay` / `hasAlreadyPayedInvoice`)? Which external integrations are called (Deeds, Endowment, SuspendedDeed, Balady, SMS, Digital Signature)? What happens when an external API is down or times out?
   - **Reports & Outputs:** Draft (`مسودة`) vs. Final PDF (QR, barcode, signature, approval date)? Excel export?
   - **UI / UX & Portals (Saqifa Design System):** Which portals are in scope (Employee Portal `src/Web/ClientApp`, Citizen Portal `src/CitizenSPA`, or both)? Is there an approved Figma design? Does the Employee screen use `CustomRoutes.Service.ux2025`? Does the Citizen flow use the modern 2-column vertical-stepper wizard (C2-A) or classic stacked cards (C2-B)? Are deficiency completion (`استكمال نواقص`), invoice payment CTA, certificate download, and WCAG 2.2 AA / DGA public-portal accessibility in scope?
   - **Non-Functional & Rollout:** Expected volume? Long-running Hangfire jobs? Migration/backfill needed?
4. **Track deferred items.** Whenever the developer says "I don't know / ask BA / ask GIS / ask Security / ask UI/UX", immediately capture it with owner (`BA`, `GIS`, `Security`, `UIUX`, `Platform`) and move to the next branch.
5. **Stop grilling** only when every branch is either **RESOLVED** (with an explicit decision) or **DEFERRED TO OWNER** (logged for the Clarification Brief).

---

## Phase C: Dual Deliverables

### Deliverable 1: Bilingual BA / GIS / Security Clarification Brief
If ANY questions were deferred to external owners, create `.saqifa-work/<service-slug>/02-ba-clarification-brief.md` structured so the developer can copy-paste and send it directly via email/Teams:
- Grouped cleanly by owner:
  1. **أسئلة لمحلل الأعمال / مالك المنتج (Business Analyst / Product Owner)**
  2. **أسئلة لفريق نظم المعلومات الجغرافية (GIS Team)**
  3. **أسئلة للأمن والصلاحيات والمنصة (Security & Platform Owner)**
  4. **أسئلة لفريق تجربة المستخدم والتصميم (UI/UX & Figma Owner)** *(when UI/design questions exist)*
- Each question presented in **clear Arabic + English**, citing the exact SRS section / live DEV mismatch found, plus a **Proposed Default (المقترح الافتراضي)** so stakeholders can simply approve or override.

### Deliverable 2: Phase 0 Decision Log, Manifest Lock & Promotion
Create `.saqifa-work/<service-slug>/02-phase-0-decision-log.md`:
- Timestamp (`YYYY-MM-DD HH:mm GMT+3`) and Status (`DRAFT — AWAITING STAKEHOLDER ANSWERS` or `LOCKED — READY FOR DESIGN`)
- Section 1: Live DEV Cross-Check Findings (Camunda, Keycloak, ArcGIS, SQL — verified facts vs. discrepancies)
- Section 2: Locked Decisions Table (`ID | Domain | Question | Locked Decision | Rationale | Owner`)
- Section 3: Explicit Scope Boundaries (In Scope vs. Explicitly Out of Scope)
- Section 4: Unresolved / Blocking Questions (empty if fully locked; linked to `02-ba-clarification-brief.md` if pending)
- Section 5: MBMU Non-Negotiables Sign-off (HB 11 BPMN constraints, `DISTRICT_ID`, `returnTrueCurves: false`, DB-before-remote transactions, Arabic-only RTL UI, zero secrets)
- Section 6: `## Checked vs Assumed` table (`Item | Source | Status | Evidence`)

**Structured State & Source-of-Truth Promotion (MANDATORY):**
1. Update `.saqifa-work/<service-slug>/service-manifest.yaml`:
   - Upsert all `openQuestions[]` (`Q-001`, ...) and `lockedDecisions[]` (`D-001`, ...) **by ID** — NEVER duplicate IDs on re-runs.
   - Set `phase0.status: "LOCKED"`, `phase0.lockedAt`, and `phase0.approvedBy` ONLY when zero `blocking: true` questions remain `OPEN` and the developer confirms stakeholder approval.
   - Update `stages.grill-srs` and `.saqifa-work/<service-slug>/run-metrics.yaml` (questions opened/closed by owner, stage duration, re-run count).
   - Validate with `scripts/validate-manifest.ps1`.
2. **Promote at Phase 0 Lock Gate:** Once `phase0.status == "LOCKED"`, copy `02-phase-0-decision-log.md` to tracked `docs/services/<ServiceName>/phase-0-decision-log.md` and mark that entry `PROMOTED` (with `approvedBy` and `promotedAt`) in `service-manifest.yaml -> promotions[]`.

---

## Output Format to Developer

During grilling: **ONE question + recommendation per turn.**
When grilling concludes, present:
1. **Executive Summary:** total branches resolved, total deferred by owner, critical DEV mismatches caught early, and gate status (`LOCKED` vs `WAITING ON CLARIFICATION BRIEF`).
2. Links to `.saqifa-work/<service-slug>/02-phase-0-decision-log.md` (and `02-ba-clarification-brief.md` if generated).
3. The explicit **Next Skill Handoff** block below.

---

## Next Skill Handoff

End your final summary with:

> ### Next Step
> Phase 0 Decision Log is saved in `.saqifa-work/<service-slug>/02-phase-0-decision-log.md` (and any stakeholder questions are ready in `02-ba-clarification-brief.md`).
> Once blocking decisions are confirmed, run **`/saqifa-skills:design-db`** next to produce the ER diagram, EF Core entities, DTOs, and guarded migration blueprint.
