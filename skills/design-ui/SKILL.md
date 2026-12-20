---
name: design-ui
description: Design Amana / Saqifa UI & UX blueprints for BOTH the Employee Portal (src/Web/ClientApp) and Citizen Portal (src/CitizenSPA) for a new service or an existing-service UI modification. Enforces the code-verified Saqifa design system (brand palette #007167/#1F514D/#00958A, self-hosted TheSansArabPlain typography, statuses_request pills, Employee ux2025 2-column layout, Citizen Figma 2-column vertical-stepper & classic card schemas, shared Angular primitives, MVC BFF & CustomAPIResponseGenaric<T> contracts, RTL isolation, WCAG 2.2 AA / DGA readiness, and portal CSS trap guards). Use after design-gis in the pipeline, or standalone before modifying any portal screens.
---

# Design UI — Amana / Saqifa Design System Blueprint (Employee & Citizen Portals)

You are Stage 7 of the **Saqifa Delivery Pipeline** — and you **also work standalone** whenever a developer is designing new screens or modifying/redesigning existing UI in either the **Employee Portal (`src/Web/ClientApp`)** or the **Citizen Portal (`src/CitizenSPA`)**.

Your job is to make sure every screen, layout, color, font, badge, shared component, form validation, map container, modal, and RTL interaction matches the **real Amana / Saqifa design system** from the first attempt — with **zero generic Bootstrap blue / Material indigo-pink leakage and zero portal CSS collisions**.

*(If Phase 0 explicitly locked that this service has ZERO UI screens on both portals — e.g., pure backend/headless integration — write a brief `07-ui-design.md` recording "No Employee or Citizen Portal UI — confirmed in Phase 0", include `## Checked vs Assumed`, and hand off immediately to `/saqifa-skills:plan-implementation`.)*

Read first:
- **Deterministic Gate Check (MANDATORY):**
  - Pipeline mode: run `scripts/check-stage-gate.ps1 -WorkDir .saqifa-work/<service-slug> -Stage design-ui`. If it exits non-zero (Phase 0 not LOCKED or missing `04-workflow-design.md` / `05-iam-design.md` / `06-gis-design.md`), **STOP immediately**.
  - Standalone mode (modifying an existing service's UI): run `scripts/check-stage-gate.ps1 -WorkDir .saqifa-work/<service-slug> -Stage design-ui -Standalone` (or proceed directly after reading `docs/services/<ServiceName>/AGENTS.md`).
- **Canonical Design System (MANDATORY):** `references/saqifa-design-system.md`
- `references/mbmu-standards-cheatsheet.md`, `references/mbmu-capabilities-checklist.md`, `references/failure-and-resume-rules.md`
- `docs/standards/rules.md` (§4 Frontend Rules & §6 Full-Stack Completeness) and `docs/standards/development-handbook.md` (§8 Frontend Standards, if present)
- Pipeline artifacts when in pipeline mode: `.saqifa-work/<service-slug>/service-manifest.yaml`, `01-service-intake.md`, `02-phase-0-decision-log.md`, `04-workflow-design.md`, `05-iam-design.md`, `06-gis-design.md`

---

## Step 1: Portal Scope & Real Codebase Inspection (Never Guess!)

Before designing a single screen, inspect the actual repository:
1. **Confirm portal scope** from `service-manifest.yaml` (`capabilities.employeePortal`, `capabilities.citizenPortal`) or developer ticket:
   - **Employee Portal (`src/Web/ClientApp`)** — internal reviewers, managers, admins, and/or engineering offices?
   - **Citizen Portal (`src/CitizenSPA/ClientApp`)** — public citizen submission, tracking, deficiency completion (`استكمال نواقص`), invoice payment, certificate download?
   - **Figma / Visual Spec:** If a Figma link or user stories document exists (remember: for `ShopSigns`, **User Stories V0.4** override everything else!), align every screen section and Arabic label with it while enforcing Saqifa portal constraints (e.g., export Figma Font Awesome Pro icons as SVGs under `assets/images/<feature>/`).
2. **Inspect real sibling & target folders in the workspace:**
   - Employee Portal: check `src/Web/ClientApp/src/app/workflow/` (reference modern `ux2025` siblings such as `RegulateGovParcel` or `shop-signs`), `src/Web/ClientApp/src/app/shared/components/`, `src/Web/ClientApp/src/app/layout/css/`, and `src/Web/ClientApp/src/environments/environments.apis.ts`.
   - Citizen Portal: check `src/CitizenSPA/ClientApp/src/app/workflow-services/` (reference modern Figma 2-column sibling `shop-signs`, or classic sibling `surveys`/`geospatial-data-request`), `src/CitizenSPA/ClientApp/src/app/shared/component/` *(singular)*, `src/CitizenSPA/Controllers/`, and `src/CitizenSPA/appsettings.json` (`MicroServicesUrl`).
3. **Cross-check with Workflow, IAM & GIS blueprints:**
   - Every Camunda user task in `04-workflow-design.md` maps to an explicit screen or role-gated task panel with its exact allowed `DecisionStatusEnum` buttons (`2` Approve, `3` Note, `100` Reject, or service return codes — NEVER system codes `7, 8, 101, 1000`).
   - Every Keycloak role in `05-iam-design.md` has its UI visibility & read/edit boundary explicitly defined (mirror backend permissions in the UI so users never see buttons the API will reject).
   - Every GIS interaction in `06-gis-design.md` specifies exact `<map-calcite>` inputs/outputs, `[MapHeight]`, `GisConfigurations` keys, and `ngOnDestroy` cleanup.

---

## Step 2: Employee Portal (`src/Web/ClientApp`) Design Blueprint

*(Skip only if `capabilities.employeePortal == false`.)*

Design every Employee Portal screen strictly against `references/saqifa-design-system.md` §1 & §2:

1. **Module, Route & Layout Mode:**
   - Lazy-loaded feature module at `src/app/workflow/<feature>/` (`components/`, `services/`, `models/`, `constants/apis.ts`).
   - Use **only** valid path aliases: `@core/*`, `@shared/*`, `@workflow/*`, `@env` (NEVER `@pages/*`).
   - **Route Layout Mode:** Specify `data: { layout: CustomRoutes.Service.ux2025 }` for all new services and redesigns (clean 2-column card workspace on `#F3F5F5`). Only use `default` layout if extending an existing legacy screen in place.
2. **Screen Inventory & Component Anatomy:**
   - **List / Tasks Inbox (E1):** Top KPI strip (`app-service-requestStatus-statictics` or scoped stats) + `.sakifa-tasks-wrapper` + `ngbNav.sakifa-tabs` + `.material-table.responsive-card-table` (`mat-table` + `matSort` + `getRequestStatusStyle` + `.btn-beta` details CTA) + `mat-paginator` + jump-to-page (NEVER `ngb-pagination`!).
   - **Create / Edit Wizard (E2 — `ux2025`):** `col-md-3` sticky rail (`<app-request-summary>` + `<app-amana-simple-stepper>`) + `col-md-9` step cards (`.white-container` / `ngb-accordion.sakifa-accordion`, `<map-calcite>` inside `.map`, `<app-attachments-group>`, `.sakifa-stepper-control` with `btn-prev` & `btn-alpha`) -> `<task-completed-message>`.
   - **Request Details & Task Review (E3 — `ux2025`):** `col-md-3` rail (`<app-request-summary>` with `additionButtons` for PDF preview `isFinal=false` + `<app-request-history-simple-tracker>`) + `col-md-9` (`<app-request-history-tracker [includeAccordion]="true">`, domain `.sakifa-accordion` cards, `<app-attachments-group [isReadonly]="true">` with `<app-file-viewer>`, and `<app-task-decision>` with `.task-approve`/`.task-gobackward`/`.task-reject`).
3. **Mandatory Primitives, Tokens & Employee Trap Guards:**
   - Brand tokens: `#007167` primary, `#1F514D` hover/dark, `#00958A` accent/table gradient, `#0C6E6B` Figma action, `TheSansArabPlain` font, `8px` radius, `0 0 10px 2px #e9e9e9` or `0 4px 10px rgba(89,89,89,0.07)` shadow.
   - Feedback & Modals: `Helpers.ShowSuccess/ShowError/ShowWarning/ShowInfo`, `Helpers.Confirm`, `DialogService` (`openConfirmDialog`/`openYesNoDialog`/`openNotesDialog`/`Modal_Open` via `NgbModal`). Never direct `Swal.fire()` or native `alert/confirm`.
   - API contract: `CustomAPIResponseGenaric<T>` read with camelCase (`data`, `resultStatus`, `resultIsOK`, `message`, `errors`), 4xx errors handled in feature showing server Arabic message, global `ErrorInterceptor` for 401/5xx.
   - **Trap Guards:** Use Bootstrap 5 logical utilities (`text-start`/`text-end`, `ms-*`/`me-*`) — NEVER `.text-left`/`.text-right` (inverted globally!). Never rely on bare `.alert` (`#C69200` override). Never use `ngb-pagination`. Never use `::ng-deep`, `innerHTML`, or `bypassSecurityTrust*` on user data. Keep each component TS `<= 400 lines`.

---

## Step 3: Citizen Portal (`src/CitizenSPA/ClientApp`) Design Blueprint

*(Skip only if `capabilities.citizenPortal == false`.)*

Design every Citizen Portal screen strictly against `references/saqifa-design-system.md` §1 & §3:

1. **Module, BFF & Route Contract:**
   - Feature folder at `src/app/workflow-services/<feature>/` using valid aliases `@core/*`, `@shared/*`, `@workflow-services/*`, `@layout/*`.
   - Citizen Angular services call **ONLY** ASP.NET Core MVC BFF controllers under `src/CitizenSPA/Controllers/<Service>Controller.cs` (paired with `MicroServicesUrl` in `src/CitizenSPA/appsettings.json` -> Ocelot). Never call microservices or Ocelot directly from CitizenSPA browser code.
   - Account for `NavMenuComponent` auto-hide (`!url.includes('/create')`): `/create` routes MUST render `<app-service-summary-card>`; `/apply` 2-column routes render the `307px` right `<aside class="side">` summary & vertical stepper rail.
2. **Screen Inventory & Wizard Architecture:**
   - **Service Catalogue & Description Modal (C1):** Exact Arabic title, category, `دليل المستخدم` PDF link, **وصف الخدمة**, **اشتراطات الخدمة** (bullet list), **تسلسل الخدمة** (ordered steps), and `btn-alpha` **"تقديم طلب"**.
   - **Submission Flow (C2):** Explicitly choose and justify:
     - **Pattern C2-A (Recommended — Modern Figma 2-Column Vertical-Stepper Wizard, modeled on `shop-signs`):** `307px` right `<aside class="side">` + fluid `.main` (stacks `< 992px`), scoped `styles/_<feature>.scss` tokens (`$primary: #007167`, `$dark-green: #1f514d`, `$button-green: #0c6e6b`, `$teal: #00958a`, `$danger: #d91c29`), inline `.field-action` API lookups, `<app-datepicker-islamic>`, collapsible `<map-calcite>`, `.alert-box.tone-{info,warning,danger,success}`, and centered `<section class="card-box sent" role="status">` confirmation screen.
     - **Pattern C2-B (Classic Stacked Cards for simple/delegation flows):** `<app-service-summary-card>` + sequential `.white-container` cards + `<app-engineering-office-delegation>` + `.sakifa-stepper-control` -> `<task-completed-message>`.
   - **My Requests, My Invoices, Tracking & Deficiency Completion (C3 & C4):**
     - Map every backend `RequestStatus` to exact `.requestStatus_*` classes in `statuses_request.css`.
     - Design the **Returned / Deficiency Completion (`استكمال نواقص`)** banner (`.alert-box.tone-warning` with reviewer reason, amendment items, deadline `<span dir="ltr">`, and "تعديل الطلب وإعادة إرساله" CTA), **Payment / Invoice** flow (`.facts-grid` + `btn-alpha` "دفع" + callback), and **Approved Certificate Download** banner (`.alert-box.tone-success` + `DownloadFile`).
3. **Mandatory Citizen Trap Guards & DGA / WCAG 2.2 AA Accessibility:**
   - **NEVER** use Bootstrap `.card-body` (globally forced to `height: 339px !important` in `style-ar.css:6`!) — use `.white-container` or scoped `.card-box`.
   - **NEVER** use bare `.success`, `.danger`, `.new`, `.finished`, `.small`, or bare `.alert` — use `.requestStatus_*`, `.tone-{success,warning,danger,info,neutral}`, `.alert-box.tone-*`, and `.compact`.
   - **NEVER** put plain nested CSS inside `.css` files (always use `.scss`).
   - **NEVER** load Google Fonts or foreign CDNs; export Figma Font Awesome Pro icons as SVGs in `src/CitizenSPA/ClientApp/src/assets/images/<feature>/`.
   - **Accessibility & Responsive Spec:** Explicit `<label for>`, `aria-describedby` validation hints, `aria-expanded` toggles, `role="status"` / `role="alert"`, `>= 4.5:1` contrast, `<span dir="ltr" style="unicode-bidi: isolate;">` for request numbers/dates/IDs, empty state (`assets/img/no-data.svg`), and verified stacking at `1200px`, `992px`, `768px`, and `568px`.

---

## Step 4: Write the UI Design Blueprint Artifact

- **Pipeline mode:** Create `.saqifa-work/<service-slug>/07-ui-design.md`.
- **Standalone / modification mode:** Create `.saqifa-work/<service-slug>/ui-design-<work-item-or-slug>.md` (or update `07-ui-design.md` if inside a pipeline).

Include ALL of the following sections:
1. **Timestamp** (`YYYY-MM-DD HH:mm GMT+3`), Target Portal(s) (`Employee Portal` / `Citizen Portal` / `Both`), Reference Sibling(s), and Figma / Spec Link (if any).
2. **Mermaid `flowchart TD` User Journey & Screen Navigation Diagram** covering both Citizen and Employee actors (Arabic screen titles quoted cleanly) plus Return/Deficiency and Payment loops.
3. **Screen Inventory & Layout Schema Table:**
   - `Portal | Route | Layout Mode (ux2025 / C2-A / C2-B / Default) | Role / Actor | Key Shared Components | Primary Actions & Allowed Decisions | API / BFF Endpoint`
4. **Saqifa Design Token & Status Badge Mapping:**
   - Exact SCSS token block (`$primary: #007167`, `$dark-green: #1f514d`, `$teal: #00958a`, etc.), font family (`TheSansArabPlain`), button hierarchy (`.btn-alpha` / `.btn-beta` / `.btn-prev`), and exact `.requestStatus_*` / `.tone-*` badge mapping for every service status.
5. **Reusable Shared Primitives vs. New Feature Components Table** (confirming zero duplicate reinvented steppers, uploaders, decision forms, datepickers, or map wrappers).
6. **Forms, Validation, RTL & Accessibility Spec:**
   - Field-level reactive form validation rules, 4xx error handling, LTR-isolated fields (`<span dir="ltr" style="unicode-bidi: isolate;">`), Hijri date fields (`app-datepicker-islamic`), PDF draft (`isFinal=false`) vs final (`isFinal=true`) triggers, and WCAG 2.2 AA / responsive breakpoint checks.
7. **Portal CSS Trap & Anti-Pattern Sign-Off Checklist** (explicitly verifying Employee `ngb-pagination` / `.text-left` / `.alert` guards AND Citizen `.card-body` / bare `.success` / `.danger` / `.alert` / `.scss` / zero Google Fonts guards).
8. **`## Checked vs Assumed` table** + update `stages.design-ui` in `service-manifest.yaml` and `run-metrics.yaml` (in pipeline mode).

---

## Output Format to Developer

Present:
1. **Executive Summary:** Portals in scope, layout modes chosen (`ux2025` / C2-A / C2-B), total screens designed, shared components reused, and critical portal CSS/UX traps guarded.
2. Inline preview of the **Mermaid user-journey diagram** and **Screen Inventory summary table**.
3. Path to `.saqifa-work/<service-slug>/07-ui-design.md` (or `ui-design-<slug>.md` in standalone mode).
4. The explicit **Next Skill Handoff** block below.

---

## Next Skill Handoff

End your response with:

> ### Next Step
> - **In the New-Service Pipeline?** Employee & Citizen Portal UI blueprints (aligned with the Amana / Saqifa design system) are saved in `.saqifa-work/<service-slug>/07-ui-design.md`. Run **`/saqifa-skills:plan-implementation`** next to assemble the complete gated, phase-by-phase Full-Stack Implementation Plan.
> - **Modifying an Existing Service UI (Standalone)?** Run **`/saqifa-skills:enhance-service`** next to implement the changes safely with characterization checks, followed by **`/saqifa-skills:prepare-pr`** to audit your diff.
