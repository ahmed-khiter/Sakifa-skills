# Saqifa / Amana UI & UX Design System Reference (Employee Portal & Citizen Portal)

- **Last Reviewed:** 2026-12-20
- **Owner:** UI/UX & Frontend Architecture Leads
- **Update Trigger:** Any approved change to Employee Portal (`src/Web/ClientApp/src/app/layout/css/`), Citizen Portal (`src/CitizenSPA/ClientApp/src/styles.css`, `src/assets/sakifa-style.css`, `src/assets/statuses_request.css`), shared UX2025/Figma components, or `docs/standards/development-handbook.md` §8 (`scripts/sync-skill-refs.ps1` MUST be re-run after every edit).

Code-verified UI/UX design system and component schema reference for **both** MBMU / Saqifa portals:
- **Employee Portal (`src/Web/ClientApp` — `WebSPA`, baseHref `/EmployeePortal/`)**
- **Citizen Portal (`src/CitizenSPA/ClientApp` — ASP.NET Core MVC BFF + Angular SPA, baseHref `/citizen/`)**

Where this reference and the repository's `docs/standards/rules.md` or `development-handbook.md` §8 ever differ, the repository documents win.

---

## 1. Shared Saqifa Brand Core (Both Portals)

Both portals share the **Amana / Saqifa (سقيفة)** visual identity. There is currently **no global CSS custom-property (`--*`) theme file** in either portal (Bootstrap stock `--bs-primary: #0d6efd` and Angular Material `indigo-pink.css` remain un-overridden in global styles). Therefore, every new or modified feature MUST explicitly use the exact canonical Saqifa tokens and classes below — **never invent new shades of green or fall back to Bootstrap blue / Material indigo-pink**.

### 1.1 Canonical Color Palette

| Semantic Role | Canonical Hex / Value | Usage Across Portals |
|---|---|---|
| **Primary Brand Teal / Green** | `#007167` | Primary CTA (`.btn-alpha`), outline CTA border/text (`.btn-beta`), `.btn-link`, `.sakifa-header`, `.white-container-title`, `.table-sakifa th`, `.account-badge`, `.sakifa-service-icon`, checked radios/checkboxes, active stepper icons |
| **Primary Dark (Hover / Secondary)** | `#1F514D` | `.btn-alpha:hover`, `.btn-beta:hover`, `.btn-prev`, `.sakifa-accordion .card-header`, completed stepper nodes/connectors, `.task-completed-highlighted-text` |
| **Brand Teal Accent** | `#00958A` | Focus border/accent, table header gradient start (`linear-gradient(232deg, #00958A 0%, #007167 100%)`), active navigation/sidebar highlights |
| **Sidebar Gradient** | `linear-gradient(180deg, #095660 0%, #047069 40%, #00786E 100%)` | Vertical navigation rail (`.menu-container`) in both portals |
| **Modern Figma Action Green** | `#0C6E6B` | Modern Figma-aligned action/view CTA (UX2025 / `shop-signs` spec) |
| **Deep Teal Headings** | `#0F4345` / `#122A2A` | Page titles (`.service-name`, `.tasks-header strong`, card headings); `#01575C` for active `.nav-tabs .nav-link.active` |
| **Download / Positive Gradient** | `linear-gradient(232deg, #6ABF4B 0%, #007167 100%)` | `.download-img` CTA (`#6ABF4B` lime accent) |
| **Page Canvas Background** | `#F3F5F5` (Employee) / `#F5F3F4` (Citizen) | `.main-content` (Employee) / `body` (Citizen) |
| **Card / Surface** | `#FFFFFF` | `.white-container`, `.card-box`, `.sakifa-main-header`, `.sakifa-tasks-wrapper`, `.sakifa-accordion` |
| **Subtle / Disabled / Striped Surfaces** | `#F5F7FA` (disabled primary), `#F2F4F5` (disabled outline / stepper bg), `#EFEFEF` (even table rows / `.form-data`), `#F9F9F9` (filter/paginator bar), `#E9F3FF` (table row hover) | Consistent neutral elevation layers |
| **Text Neutrals** | `#050505` / `#333333` (body), `#6E7C87` (fact labels), `#8B9091` (inactive tabs), `#939393` (muted / back links), `#B7B7B7` (hints), `#CECECE` (disabled) | Maintain `>= 4.5:1` contrast for body text |
| **Borders & Dividers** | `#E5E5E5` / `#EEEEEE` (card dividers), `#DDDDDD` (table rows), `#CECECE` (inputs/steppers), `#BBBBBB` (`hr` / `.hr-vertical`) | Subtle structural separation |
| **Success Semantic** | Text `#027243` / `#2E7D32` / `#54B958`; BG `#F0FFEF` / `#F1FAF1` / `#D7EFD8` | Confirmation toasts (`amana-toster`), approved pills, certificate banners |
| **Warning / Return / Gold** | Text `#B94B20` / `#C69200`; BG `#FEFAE8` / `#FCF0C7` / `#FFF3CD`; Border `rgba(185, 75, 32, 0.2)` | Return-with-notes / deficiency banners (`.tone-warning`), `.task-gobackward`, invoice payment status |
| **Danger / Reject / Required** | Text `#A22D47` / `#D91C29` / `#A6020D`; BG `#FFEFEF` / `#FDF3F4` / `#F6CACD`; Invalid input border `rgb(167, 9, 9)` | `.task-reject`, `.required-strip`, `.label-required`, `.red-trash`, error toasts, rejected badges |
| **Info / Attention** | Text `#0F61AC`; BG `#F2F4FC` / `#F0F6FF` / `rgba(15, 97, 172, 0.1)`; Border `rgba(15, 97, 172, 0.2)` | `.attention-holder`, `.tone-info` informational notices |

> **Green-Drift Rule:** Legacy styles contain scattered older greens (`#00734d`, `#009966`, `#019966`). Do **NOT** introduce those or invent new hex greens in new components — standardize on `#007167`, `#1F514D`, `#00958A` (and `#0C6E6B` when matching the Figma UX2025/ShopSigns spec). When authoring a feature SCSS partial (e.g., `_<service>-tokens.scss`), declare feature-scoped SCSS variables mapped to these exact hex values.

### 1.2 Unified Request, Decision & Escalation Status Schema

Always reuse existing portal status classes and pipes — **never invent custom status colors**:

#### A. Request Status Pills (`statuses_request.scss` / `statuses_request.css` + `getRequestStatusStyle` / `getRequestStatusName`)
Base shape: `border-radius: 10px`, `font-size: 11px`, `padding: 6px 12px`, `min-width: 95px` (Employee) / `120px` (Citizen).

| CSS Class | Foreground | Background | Meaning |
|---|---|---|---|
| `.requestStatus_New` | `#3A99DD` | `#D4E9F8` | جديد |
| `.requestStatus_UnderProgress` | `#AD8701` (Emp) / `#F2BD00` (Cit) | `#FCF0C7` | تحت الإجراء |
| `.requestStatus_Completed` | `#54B958` | `#D7EFD8` | مكتمل / معتمد |
| `.requestStatus_CompletedRejected` | `#D91C29` | `#F6CACD` | مرفوض |
| `.requestStatus_Notes` | `#EA7000` | `#FADEC4` | معاد بملاحظات / استكمال نواقص |
| `.requestStatus_InvoicePayment` | `#C69200` | `#F5F3F4` | بانتظار سداد الفاتورة |
| `.requestStatus_ExternalProcedure` | `#9747FF` | `#E2DFED` | إجراء خارجي |
| `.requestStatus_NeedsActivation` *(Citizen)* | `#0096A5` | `#D0F2F5` | بحاجة تنشيط |
| `.requestStatus_TerminatedBySystem` | `#898989` | `#E5E5E5` | منتهي / ملغى |
| `.requestStatus_Unknown` | `#FFFFFF` | `rgb(109, 109, 109)` | غير محدد |

#### B. Service Summary Banner Badges (`app-service-summary-card` / `app-request-summary`)
- `.status-badge-new` (`#3A99DD` / `#D4E9F8`)
- `.status-badge-processing` (`#F2BD00` / `rgba(240, 190, 12, 0.23)`)
- `.status-badge-completed` (`#54B958` / `#D7EFD8`)
- `.status-badge-rejected` (`#D91C29` / `#F6CACD`)
- `.status-badge-pending` (`#F2BD00` / `#F5F3F4`)

#### C. Decision & Escalation Badges (Employee Portal)
- **Decisions (`getDecisionStatusStyle` + `statuses_decissions.scss`):** `.decisionStatus.badge.badge-{primary,success,danger,warning,info,secondary,dark}`
- **Escalations (`statuses_escalations.scss`):** `.escalationStatus_first` (`#C69200` / `#F5F3F4`), `.escalationStatus_second` (`#C99F09` / `#FFF2C7`), `.escalationStatus_third` (`#A22D47` / `rgba(162,45,71,0.23)`).

### 1.3 Typography, Icons & Self-Hosted Web Delivery (`web-delivery.md` §5)

- **Primary Font Family (Both Portals — Self-Hosted):**
  - `"TheSansArabPlain"` (body, tables, buttons, inputs, `.esri-widget`, ECharts)
  - `"TheSansArabBold"` (headings, strong emphasis)
  - `"TheSansArabLight"` (secondary metadata)
  - **NEVER** import Google Fonts (`https://fonts.googleapis.com/...`) or any foreign font/script CDN (`web-delivery.md` §5, `security.md`).
  - **NEVER** hardcode `font-family: "Tajawal"` without a local `@font-face` (it is unloaded in both SPAs and falls back to system fonts).
- **Type Scale:**
  - `24px` bold: Page / dashboard section title (`.page-title`, `.tasks-header strong`)
  - `20px` bold: Service banner / detail title (`.service-name`, `.content-header`, `h1`)
  - `18px` bold: Card / accordion / modal title (`.card-title`, `.as-header`, `.modal-header`)
  - `16px` (`1rem`): Base body, primary buttons (`.btn-alpha`, `.btn-beta`)
  - `14px` (or `13px` compact): Form labels, inputs, table cells, key-value facts
  - `12px`: Table headers (`.material-table .mat-header-cell`), hints, timestamps
  - `11px`: Status pills (`.requestStatus_*`)
- **Icons:**
  - Both portals ship **Font Awesome Free `6.7`** + local **`Material Icons`** + custom SVGs (`assets/images/<feature>/`).
  - **No Font Awesome Pro license exists** — if a Figma design uses a Pro icon, export it as an SVG under `assets/images/<feature>/` (never leave broken `fa-light`/`fa-duotone` classes).

### 1.4 Radii, Shadows, Buttons & RTL Discipline (HB §8.5)

- **Border Radius:** `8px` universal standard (cards, `.white-container`, `.btn-alpha`, `.btn-beta`, `.sakifa-accordion`, table top RTL corners `0 8px 0 0` first-child & `8px 0 0 0` last-child); `6px` alert boxes & `.card-sub`; `4px` form controls; `10px` status pills; `38px` modern pill chips; `50%` circular icons (`.paper-clip`, `.count`, step dots).
- **Shadows:**
  - Classic Sakifa card elevation: `0 0 10px 2px #e9e9e9`
  - Modern Figma card elevation (UX2025 / ShopSigns): `0 4px 10px rgba(89, 89, 89, 0.07)`
  - Focus ring: `0 0 0 0.25rem rgba(0, 153, 102, 0.25)` (Employee) / `0 0 0 0.25rem #edf7f6` (Citizen)
- **Canonical Button Hierarchy:**
  - `.btn-alpha` — Primary solid `#007167` (hover `#1F514D`, disabled `#F5F7FA` / `#CECECE`, `border-radius: 8px`)
  - `.btn-beta` — Secondary outline white bg, `#007167` border & text (hover solid `#1F514D` white text, `border-radius: 8px`)
  - `.btn-prev` — Cancel / Back solid `#1F514D` (`min-width: 150px`, hover `#007167`)
  - `.btn-danger` / `.btn-delete` — Destructive red gradient `#ff3737 -> #941d29`
  - `.btn-warning` — Caution gold gradient `#ffbf00 -> #c69400`
  - `.btn-link` — Inline `#007167` bold link, no underline
- **Arabic-Only RTL Rules (HB §8.5):**
  - Arabic text lives directly in templates (zero `@ngx-translate` or `jhiTranslate` in new code). Repeated messages go in `constants/`.
  - **LTR Isolation:** Request numbers / business keys, Hijri/Gregorian dates, coordinates, national IDs, and phone numbers inside Arabic prose MUST be wrapped in `<span dir="ltr" style="unicode-bidi: isolate;">...</span>` (and use `Helpers.reverseBusinessKey(key)` in TS where applicable).
  - **Hijri Dates:** Always format with `DateFormatterService` (`moment-hijri`, Umm al-Qura) and pick dates with `<app-datepicker-islamic>`.

---

## 2. Employee Portal (`src/Web/ClientApp`) Design Schema

### 2.1 Technical Profile & Path Aliases
- **Stack:** Angular `13.1`, Angular Material `13.2` (`indigo-pink.css` prebuilt + manual overrides in `_mat-styles.scss`), vendored **Bootstrap `5.3.8` RTL** (`src/app/layout/css/base/rtl-bootstrap.scss`), `ng-bootstrap 11`, Font Awesome `6.7`, `@ng-select/ng-select 8.3`, `@arcgis/core 4.23.7` + Calcite, ECharts `5.5`, `ngx-extended-pdf-viewer`.
- **Feature Location:** Lazy-loaded module under `src/app/workflow/<feature>/` (`components/`, `services/`, `models/`, `constants/`).
- **Path Aliases:** `@core/*`, `@shared/*`, `@workflow/*`, `@env` *(NEVER use `@pages/*` — folder does not exist)*.
- **Global Styles Entry:** `src/app/layout/css/styles.scss` *(there is NO `src/styles.scss`)*. New global reusable rules go into `src/app/layout/css/{base,components,badges/status-styles}/`, never dumped directly into `styles.scss` (HB §8.6 ITCSS direction).

### 2.2 Layout Shell & Route Modes
- **App Shell (`<app-main>`):** Collapsible teal gradient sidebar (`<app-menu-sidebar>`, `300px` -> `100px` -> `0px` mobile `<= 960px`) + `.main-content` (`#F3F5F5`) + top `<app-navigation-bar>` (`.sakifa-main-header`, user welcome + `.account-badge`, global search drawer, quick links, notifications, Hijri/Gregorian clock). Global modal/toast hosts (`app-confirm-dialog`, `app-notes-confirm-dialog`, `app-content-dialog`, `app-amana-toster`) are mounted once in `MainComponent`.
- **Route Layout Mode (CHOOSE EXPLICITLY):**
  1. **`ux2025` (RECOMMENDED for all new services & redesigns):** Set route `data: { layout: CustomRoutes.Service.ux2025 }`. Removes the outer `.content-container-border` and `.content-header` so the page renders a clean 2-column card workspace directly on `#F3F5F5` with action bars cleanly placed below cards.
  2. **`default` (Legacy single-card layout):** Wraps `<router-outlet>` in `.content-container-border` + `.content-header` (`Helpers.PageTitleSet(...)`). Inside it, use `<div class="container-fluid">` -> `.white-container` -> `<p class="white-container-title">`.

### 2.3 Canonical Employee Screen Schemas

#### Screen Type E1 — Service Requests List / Tasks Inbox
- **Top Strip:** KPI summary cards (`<app-service-requestStatus-statictics>` or scoped `.shs-stats` strip; hide for engineering offices when required).
- **Toolbar Card (`.sakifa-tasks-wrapper`):** Title, actions dropdown (`ngbDropdown`), Column Customization ("التخصيص") + Filter ("تصفية") modals (`NgbModal`), Back link ("الرئيسية ←").
- **Tabs:** `ul[ngbNav].sakifa-tabs` (e.g., `مهامي` / `مهام الخدمة` / `أرشيف مهامي`, or stage tabs).
- **Table:** `.mat-elevation-z8.material-table.responsive-card-table` (`table[mat-table][matSort]`, teal gradient header `#00958A -> #007167`, `getRequestStatusStyle` pills, `.btn.btn-beta` "تفاصيل" / "عرض" button, `data-label` mobile stacking `< 960px`, `.madina-spinner-md` loading card).
- **Pagination:** `.responsive-bottom-table-fix` combining `.go-to-container` (`mat-select`) + `mat-paginator` (Arabic localized via `getArabicPaginatorIntl()`). **NEVER use `ngb-pagination`** (portal lacks `@angular/localize` and throws at runtime!).

#### Screen Type E2 — Employee / Engineering-Office Create or Edit Wizard (`ux2025`)
- **2-Column Responsive Grid (`row`):**
  - **Start Rail (`col-md-3 col-lg-3`, sticky):** `<app-request-summary>` + `<app-amana-simple-stepper [steps]="..." (stepChange)="...">` (vertical progress rail `.sakifa-service-progress`).
  - **Main Column (`col-md-9 col-lg-9`):** Active step card (`.white-container` or `ngb-accordion.sakifa-accordion`):
    - Applicant / Parcel / Service data form (Reactive Forms, disable Next/Submit while invalid)
    - GIS step: `<map-calcite>` inside `.map` container with explicit `[MapHeight]`, reading `ConfigurationsService.configuration.GisConfigurations`, disposed in `ngOnDestroy`
    - Attachments step: `<app-attachments-group>` (`.required-strip` `#A22D47`, `.filled-strip` `#007167`, `.error-strip` `#FF0000`, embedded `<app-file-viewer>`)
    - Review step: read-only summary + acknowledgement checkbox + `.sakifa-stepper-control` bar (`btn-prev` "إلغاء / السابق" | `btn-alpha` "التالي / إرسال الطلب")
  - **Completion State:** `<task-completed-message>` with `<span dir="ltr">` request number and return CTA.

#### Screen Type E3 — Request Details & Task Review (`ux2025` / Figma Pattern)
- **2-Column Responsive Grid (`col-md-3` or `307px` rail + `col-md-9` / fluid main):**
  - **Start Rail:** `<app-request-summary>` (service icon, title, `<span dir="ltr">` businessKey, status badge, department, category, quick PDF preview `isFinal=false` / download buttons via `additionButtons`) + `<app-request-history-simple-tracker [businessKey]="...">`.
  - **Main Column:**
    1. `<app-request-history-tracker [businessKey]="..." [includeAccordion]="true">` ("تتبع حالة الطلب")
    2. Domain data accordions (`ngb-accordion.sakifa-accordion` or accessible `<button [attr.aria-expanded]>` cards): Applicant/Owner facts, Spatial/GIS `<map-calcite>`, External integration checks / Smart checks, Related processes (`<app-related-processes>`)
    3. `<app-attachments-group [isReadonly]="true">` (view inline via `<app-file-viewer>`)
    4. `<app-task-decision>` (for active assigned tasks ONLY — mirror Keycloak/task permissions in UI!): decision options styled with `.task-approve` (`#007167`), `.task-gobackward` (`#C69200`), `.task-reject` (`#A22D47`) mapped strictly to `DecisionStatusEnum` values (`2` Approve, `3` Note, `100` Reject, or service return codes — NEVER system values `7, 8, 101, 1000`), internal/office notes textareas, acknowledgement checkbox, and `.sakifa-stepper-control` Cancel/Submit bar.
    5. Post-submit state: `.sakifa-success` / `.shs-sent` confirmation card.

### 2.4 Employee Portal Reusable Primitives (Reuse vs. Avoid)

| Need | USE THIS (Canonical Shared Primitive) | AVOID (Legacy / Broken) |
|---|---|---|
| Request header rail | `app-request-summary` | Custom duplicate headers |
| Multi-step progress | `app-amana-simple-stepper` (vertical) / `app-horizontal-stepper` | Custom unstyled div lists |
| Request timeline | `app-request-history-simple-tracker` + `app-request-history-tracker` | `app-history-tasks-per-process-custom` (legacy) |
| Task decision panel | `app-task-decision` | `app-task-submit-form` (legacy) |
| File upload & preview | `app-attachments-group` + `app-file-viewer` | `app-custom-file-upload` (legacy) |
| Hijri/Gregorian date | `app-datepicker-islamic` / `app-gregorian-datepicker` | Native `<input type="date">` for Hijri |
| GIS map | `map-calcite` + `core/gis` services | Creating a second `MapView` or `esri-loader` |
| Toasts & Confirmations | `Helpers.ShowSuccess/ShowError/ShowWarning/ShowInfo`, `Helpers.Confirm`, `DialogService` (`openConfirmDialog`, `openYesNoDialog`, `openNotesDialog`) -> `app-amana-toster` | Direct `Swal.fire()`, native `window.confirm/alert` |
| Modal dialogs | `NgbModal` (via `DialogService.Modal_Open`) | `MatDialog` (unless already used in same feature) |
| Pagination | `mat-paginator` (+ jump-to-page) or custom Bootstrap `.pagination` | `ngb-pagination` (**throws at runtime — no `@angular/localize`**) |
| Empty state / Loader | `md-nodata-component` / `Helpers.SpinnerShow()` (`.madina-spinner-md`) | Ad-hoc spinners / blank divs |

### 2.5 Employee Portal CSS & Engineering Traps
1. **Inverted `.text-left` / `.text-right`:** `main-sakifa.scss` globally swaps `.text-right` -> `text-align: left !important` and `.text-left` -> `text-align: right !important`. Always use Bootstrap 5 logical utilities: **`text-start`**, **`text-end`**, **`ms-*`**, **`me-*`**, **`ps-*`**, **`pe-*`**.
2. **Global `.alert` color override:** `main-sakifa.scss` forces `.alert { color: #C69200; }`, clashing with `.alert-danger` / `.alert-success`. Use `.attention-holder` (info) or scoped `.alert-box.tone-{success,warning,danger,info}` classes.
3. **Material Overlay Offset & Prebuilt Theme:** `.cdk-overlay-container` has `top: -40px; z-index: 1200;` in `mrm-style.scss`, and `indigo-pink.css` leaks `#3f51b5`/`#ff4081` on unstyled Material controls (radios, spinners, form-field outlines). Prefer Sakifa/Bootstrap form classes or explicitly style Material controls with `#007167`.
4. **No `::ng-deep` / `!important` bloat & Component Size Limit:** Keep component TS `<= 400 lines` (HB §4.4); never use `innerHTML` or `bypassSecurityTrust*` on user data (HB §8.7); never commit `any` without justification; always handle 4xx errors in feature code (`ErrorInterceptor` only handles 401 and 5xx); always read camelCase properties of `CustomAPIResponseGenaric<T>` (`data`, `resultStatus`, `resultIsOK`, `message`, `errors` — never `response.Data`).

---

## 3. Citizen Portal (`src/CitizenSPA/ClientApp`) Design Schema

### 3.1 Technical Profile, BFF & Path Aliases
- **Stack:** Angular `13.3`, Angular Material `13.3` (`indigo-pink.css`), **Mixed Bootstrap `4.6.0` (npm) + vendored Bootstrap `5.0.2` RTL** (`src/assets/bootstrap.rtl.css`), `ng-bootstrap 12.1`, Font Awesome Free `6.7.2`, `@ng-select/ng-select 8.3`, `@arcgis/core 4.23.7` + Calcite, ECharts `5.5`, `sweetalert2`, `ngx-toastr`, `ngx-spinner`.
- **Feature Location:** `src/app/workflow-services/<feature>/` *(Note: shared components live under `src/app/shared/component/` singular — NOT `shared/components/`)*.
- **Path Aliases:** `@core/*`, `@shared/*`, `@workflow-services/*`, `@layout/*` *(NO `@workflow` or `@env`)*.
- **API / BFF Contract:** Citizen Angular services call **ONLY** ASP.NET Core MVC controllers in `src/CitizenSPA/Controllers/` (never microservices or Ocelot directly from browser). Keep `src/CitizenSPA/appsettings.json` (`MicroServicesUrl`) synced with `ocelot.json` in the same PR.
- **Auth:** External Amana / Nafath SSO handled at the ASP.NET Core host (`UserInfoService.UserInfo()` reads current citizen identity — no client-side login/Nafath screen inside the SPA).

### 3.2 Layout Shell & Chrome Rules
- **App Shell (`<app-root>`):** Collapsible teal gradient sidebar (`<app-citizen-menu-sidebar>`, `300px` -> `100px`, 2 links ONLY: `لوحة المعلومات` `/` and `الخدمات` `/service-catalog`, plus profile & logout) + `.main-wrapper` + `<app-nav-menu>` (`.sakifa-main-header` with citizen greeting, National ID, `.account-badge` `مواطن`, and live Hijri/Gregorian clock). *(Note: `<app-footer>` is unmounted; no global breadcrumb component exists — pages render a `.go-back` "الرئيسية ←" link.)*
- **Top-Bar Auto-Hide Rule (IMPORTANT):** `NavMenuComponent` sets `showTopBar = !url.includes('/create')`:
  - Routes containing `/create` MUST render `<app-service-summary-card>` at the top as their service header banner.
  - Modern Figma `/apply` routes (where top bar remains visible) render the `307px` right `<aside class="side">` service summary & vertical stepper rail.

### 3.3 Canonical Citizen Screen Schemas

#### Screen Type C1 — Service Catalogue Card & Requirements Modal
- **Catalogue Entry (`NewHomeUXComponent` & `ServiceCatalogComponent`):** `.card-sub` card with service title (`.increase-font`), category icon + `#007167` category label, `دليل المستخدم` PDF download link, `btn-beta` **"وصف الخدمة"**, and `btn-alpha` **"بدء الخدمة"**.
- **Description Modal (`app-service-description-modal` / `NgbModal`):** 3 `.system-header` blocks — **وصف الخدمة** (paragraph), **اشتراطات الخدمة** (`<ul>`), **تسلسل الخدمة** (`<ol>`), `<hr>`, and full-width `btn-alpha` **"تقديم طلب"**.

#### Screen Type C2 — Citizen Submission Flow (Pick One of Two Approved Patterns)
1. **Pattern C2-A — Modern Figma 2-Column Vertical-Stepper Wizard (RECOMMENDED for multi-step citizen services, modeled on `workflow-services/shop-signs`):**
   - **Layout:** Fixed `307px` right `<aside class="side">` + fluid `.main` (stacks vertically `< 992px`).
   - **Side Rail:** Request summary card (service icon, title, status badge, `<span dir="ltr">` request number, Hijri last update, agency/category), beneficiary badge (`مستفيد`), **"معاينة اشتراطات ومتطلبات الخدمة"** modal trigger, and custom vertical `<nav class="card-box stepper">` (`.done` checkmark / `.current` active / upcoming).
   - **Progressive Steps in `.main`:**
     - Read-only citizen identity facts (from `UserInfoService`)
     - Inline `.field-action` external lookup fields (Deed/RER + `<app-datepicker-islamic>`, Building License, CR, Ejar) with live inline `.alert-box.tone-{info,warning,danger,success}` feedback
     - Collapsible `<map-calcite>` spatial selection/confirmation step (if GIS enabled)
     - File uploads (custom scoped file-field card or `<app-custom-file-upload>` with size/extension rules)
     - Review & declaration checkbox -> Submit
   - **Confirmation Screen:** Replaces wizard with centered `<section class="card-box sent" role="status">` showing success icon, `<span dir="ltr">` request number, assigned entity/office, `btn-alpha` **"عرض الطلب"**, and `btn-beta` **"العودة للخدمة"**.
   - **Feature SCSS Tokens (`styles/_<service>.scss`):**
     ```scss
     $primary: #007167;      $dark-green: #1f514d;   $button-green: #0c6e6b;
     $teal: #00958a;         $title: #0f4345;        $heading: #122a2a;
     $text: #050505;         $muted: #939393;        $grey: #8b9091;
     $border: #cecece;       $line: #e5e5e5;         $grey-text: #6e7c87;
     $danger: #d91c29;       $card-shadow: 0 4px 10px rgba(89, 89, 89, 0.07);
     ```
2. **Pattern C2-B — Classic Sakifa Stacked-Card Form (For simple single-page or engineering-office delegation flows):**
   - Top `<app-service-summary-card>` (on `/create` route) -> sequential `.white-container` cards with `.sakifa-header` / `.white-container-title`:
     1. Read-only **بيانات مقدم الطلب** (3-col grid)
     2. Service details / Engineering office selector / `<map-calcite>` (in `500px` relative container) / Deed `FormArray` + `<app-datepicker-islamic>`
     3. Attachments (`.sakifa-upload.required-strip` / `.filled-required-strip` or `<app-custom-file-upload>`)
     4. `<app-engineering-office-delegation>` (when delegating to an engineering office) + `<app-model-before-submit>`
   - Bottom `.sakifa-stepper-control` bar (`btn-prev` "إلغاء" | `btn-alpha` "إرسال الطلب") -> `<task-completed-message>`.

#### Screen Type C3 — My Requests (`/citizen-requests`) & My Invoices (`/citizen-invoices`)
- Connected top KPI strip (`.adjust-radius` with `.sakifa-tasks-top` counters colored `#3A99DD`, `#C69200`, `#EA7000`, `#F2BD00`, `#54B958`, `#D91C29`).
- `.sakifa-tasks-wrapper` card -> `تصفية` filter modal (with gold `#C69200` dot when active) -> `.material-table` (`mat-table` + `matSort`, `.requestStatus_*` pills, 2-line `.date-cell` with relative time, inline `btn-alpha` "دفع" for unpaid invoices) -> `.responsive-bottom-table-fix` (`mat-select` + `mat-paginator`).

#### Screen Type C4 — Citizen Request Tracking, Deficiency Completion (`استكمال نواقص`) & Certificate Download
- 2-column `.side` (`307px` metadata + vertical milestone timeline) + `.main` with contextual action banners pinned at top:
  - **Approved / Certificate Ready:** `.alert-box.tone-success` with `<span dir="ltr">` approval number + **"تنزيل وثيقة الموافقة"** button (through feature service `DownloadFile`, never hand-built URLs).
  - **Returned with Deficiencies (`استكمال نواقص`):** `.alert-box.tone-warning` displaying reviewer notes (`returnInfo.reason`), amendment items, deadline (`<span dir="ltr">`), and **"تعديل الطلب وإعادة إرساله"** button linking back to edit/apply with notes pinned in `.alert-box.tone-info`.
  - **Invoice Payment:** Clear fee summary card (`.facts-grid`) + payment CTA redirecting cleanly to payment gateway and returning to callback route.

### 3.4 Citizen Portal Critical CSS, UX & Accessibility Traps (MANDATORY CHECKS)
1. **CRITICAL — NEVER use Bootstrap `.card-body` in CitizenSPA:** `src/assets/style-ar.css:6` forces **`.card-body { height: 339px !important; }`** globally! Always use `.white-container` or scoped `.card-box` instead.
2. **CRITICAL — NEVER use bare `.success`, `.danger`, `.new`, `.finished`, or `.small`:** `src/styles.css` forces `padding: 6px !important` + solid backgrounds on `.success/.danger/.new/.finished`, and Bootstrap owns `.small`. Always use `.requestStatus_*` (from `statuses_request.css`) or scoped **`.tone-success` / `.tone-warning` / `.tone-danger` / `.tone-info` / `.tone-neutral`** and **`.compact`**.
3. **CRITICAL — NEVER rely on bare `.alert` without scoping:** `sakifa-style.css` overrides `.alert` globally to `color: #c69200; font-weight: bold; padding-right: 0; padding-left: 0; margin-bottom: 0;`. Use scoped `.alert-box.tone-*` instead.
4. **Mixed Bootstrap 4.6 + 5.0.2 RTL Caution:** Test modal close buttons (`.btn-close` vs `.close`) and directional spacing (`ms-`/`me-` vs `mr-`/`ml-`) visually in RTL; avoid copying `citizen-requests.component.scss`'s `.btn-beta` redefinition.
5. **No Plain Nested CSS in `.css` Files (UX-001):** Always author component styles in `.scss` when nesting selectors — plain nested CSS inside `.css` produces broken CSS in Angular 13 prod builds.
6. **DGA / Public Portal Accessibility (WCAG 2.2 AA Readiness):** CitizenSPA is a public Saudi government channel. Every new/modified screen MUST include:
   - Explicit `<label for="...">` on every form input and `aria-describedby` for validation errors
   - `aria-expanded` on collapsible sections, `role="status"` on confirmation banners, `role="alert"` on error boxes
   - Full keyboard navigation and visible focus rings (`#00958A` / `#007167`)
   - Responsive stacking verified at `1200px`, `992px`, `768px`, and `568px` (zero horizontal scroll overflow)
   - Empty states (`assets/img/no-data.svg`) and clear Arabic validation errors (never generic "حدث خطأ" when server returns a 4xx Arabic message).

---

## 4. Side-by-Side Portal Comparison Quick Sheet

| Aspect | Employee Portal (`src/Web/ClientApp`) | Citizen Portal (`src/CitizenSPA/ClientApp`) |
|---|---|---|
| **Feature folder** | `src/app/workflow/<feature>/` | `src/app/workflow-services/<feature>/` |
| **Shared components folder** | `src/app/shared/components/` *(plural)* | `src/app/shared/component/` *(singular)* |
| **Path aliases** | `@core/*`, `@shared/*`, `@workflow/*`, `@env` | `@core/*`, `@shared/*`, `@workflow-services/*`, `@layout/*` |
| **Bootstrap version** | Vendored Bootstrap `5.3.8` RTL (`rtl-bootstrap.scss`) | Mixed BS `4.6` (npm) + vendored BS `5.0.2` RTL (`bootstrap.rtl.css`) |
| **Global style entry** | `src/app/layout/css/styles.scss` | `src/styles.css` + `src/assets/{style-ar,sakifa-style,statuses_request}.css` |
| **API call target** | Ocelot gateway via `environments.apis.ts` | Own MVC BFF (`src/CitizenSPA/Controllers/`) -> `MicroServicesUrl` -> Ocelot |
| **Preferred new layout** | Route `data: { layout: CustomRoutes.Service.ux2025 }` + `col-md-3`/`col-md-9` | Modern Figma 2-col (`307px` `.side` + `.main`) OR `/create` + `app-service-summary-card` |
| **Primary feedback API** | `Helpers` / `DialogService` -> `app-amana-toster` & `app-*-dialog` | `Helpers` (`ngx-toastr` / `sweetalert2`) + inline `.alert-box.tone-*` |
| **Top CSS trap** | `.text-left`/`.text-right` inverted; `ngb-pagination` crashes | `.card-body { height: 339px !important; }`; bare `.success`/`.danger`/`.alert` |
| **Primary font & brand hex** | `"TheSansArabPlain"` / `#007167`, `#1F514D`, `#00958A` | `"TheSansArabPlain"` / `#007167`, `#1F514D`, `#00958A` |
