# 07 — UI & UX Design Blueprint: PermitRenewal (`تجديد رخصة إنشائية`)

- **Timestamp:** 2026-12-20 10:15 GMT+3
- **Target Portals:** Both — **Employee Portal** (`src/Web/ClientApp`) & **Citizen Portal** (`src/CitizenSPA/ClientApp`)
- **Design System Baseline:** Amana / Saqifa Design System (`references/saqifa-design-system.md`)
- **Reference Siblings:** Employee `ux2025` (`RegulateGovParcel` / `shop-signs`), Citizen Figma 2-Column Wizard (`workflow-services/shop-signs`)

---

## 1. User Journey & Screen Flow

```mermaid
flowchart TD
    C1["بوابة المواطن: دليل الخدمات ووصف الخدمة"] --> C2["نموذج تقديم طلب تجديد رخصة إنشائية (C2-A)"]
    C2 --> C3["تأكيد الإرسال + رقم الطلب"]
    C3 --> E1["بوابة الموظفين: صندوق المهام وقائمة الطلبات"]
    E1 --> E2["شاشة المراجعة الفنية (ux2025 + خريطة GIS)"]
    E2 -- "إعادة بملاحظات (decision == 3)" --> C4["بوابة المواطن: استكمال نواقص وإعادة الإرسال"]
    C4 --> E2
    E2 -- "اعتماد (decision == 2)" --> E3["اعتماد مدير الإدارة (قراءة فقط + قرار)"]
    E3 -- "اعتماد + رسوم" --> C5["بوابة المواطن: سداد الفاتورة وتنزيل وثيقة الموافقة"]
    E3 -- "رفض (decision == 100)" --> C6["إشعار بالرفض (requestStatus_CompletedRejected)"]
```

---

## 2. Screen Inventory & Layout Schema

| Portal | Route | Layout Mode | Actor | Shared Components Reused | Primary Actions & Allowed Decisions | API / BFF |
|---|---|---|---|---|---|---|
| Citizen (`CitizenSPA`) | `/service-catalog` | Catalogue `.card-sub` + `app-service-description-modal` | Citizen / Engineering Office | `app-service-description-modal` | "وصف الخدمة" (`.btn-beta`), "بدء الخدمة" (`.btn-alpha`) | Static + User Guide PDF |
| Citizen (`CitizenSPA`) | `/workflow-services/permit-renewal/apply` | **C2-A** (`307px` `.side` + fluid `.main`, stacks `< 992px`) | Citizen / Engineering Office | `app-datepicker-islamic`, `map-calcite`, `app-custom-file-upload` | Lookup deed/permit, submit (`btn-alpha`), cancel (`btn-prev`) | `CitizenSPA/Controllers/PermitRenewalController` (`MicroServicesUrl`) |
| Citizen (`CitizenSPA`) | `/workflow-services/permit-renewal/details/:id` | **C4** (`307px` timeline rail + `.main` banners) | Citizen | `statuses_request.css`, `.alert-box.tone-*` | Edit returned deficiencies (`.tone-warning`), Pay invoice (`btn-alpha`), Download final PDF (`.tone-success`) | `PermitRenewalController` BFF |
| Employee (`ClientApp`) | `/workflow/permit-renewal/list` | `CustomRoutes.Service.ux2025` (E1) | Reviewer, Manager, Monitor | `app-service-requestStatus-statictics`, `mat-table`, `mat-paginator` | Filter modal (`NgbModal`), open details (`.btn-beta`) | Ocelot `/permit-renewal` |
| Employee (`ClientApp`) | `/workflow/permit-renewal/details/:id` | `CustomRoutes.Service.ux2025` (E3) | Technical Reviewer, Department Manager | `app-request-summary`, `app-request-history-simple-tracker`, `app-request-history-tracker`, `app-attachments-group`, `app-file-viewer`, `map-calcite`, `app-task-decision` | Reviewer: `2` Approve / `3` Note / `100` Reject; Manager: read-only fields + `2` Approve / `100` Reject; Draft PDF preview (`isFinal=false`) | Ocelot `/permit-renewal` |

---

## 3. Saqifa Design Tokens & Status Badge Mapping

- **Canonical Brand Tokens:** `#007167` (primary `.btn-alpha`), `#1F514D` (hover / `.btn-prev`), `#00958A` (accent / table header gradient), `#0C6E6B` (Figma action CTA), `#0F4345` / `#122A2A` (headings), `#F3F5F5` (Employee canvas), `#F5F3F4` (Citizen canvas).
- **Typography:** Self-hosted `"TheSansArabPlain"` / `"TheSansArabBold"` (ZERO Google Fonts or foreign CDNs; ZERO `@ngx-translate` / `jhiTranslate`).
- **Status Pills (`statuses_request`):**
  - Submitted -> `.requestStatus_New` (`#3A99DD` / `#D4E9F8`)
  - Under Technical / Manager Review -> `.requestStatus_UnderProgress` (`#AD8701` / `#FCF0C7`)
  - Returned for Deficiencies -> `.requestStatus_Notes` (`#EA7000` / `#FADEC4`)
  - Awaiting Payment -> `.requestStatus_InvoicePayment` (`#C69200` / `#F5F3F4`)
  - Approved -> `.requestStatus_Completed` (`#54B958` / `#D7EFD8`)
  - Rejected -> `.requestStatus_CompletedRejected` (`#D91C29` / `#F6CACD`)

---

## 4. Portal CSS Traps, RTL & WCAG 2.2 AA Sign-Off

- **RTL Isolation:** All request numbers, Hijri dates (`DateFormatterService` + `app-datepicker-islamic`), and permit IDs wrapped in `<span dir="ltr" style="unicode-bidi: isolate;">`.
- **Employee Portal Guards:** `CustomRoutes.Service.ux2025` enabled; logical utilities `text-start`/`text-end` used (ZERO inverted `.text-left`/`.text-right`); `mat-paginator` used (ZERO `ngb-pagination`); `Helpers`/`DialogService` used for toasts and confirmations; `map-calcite` disposed in `ngOnDestroy`.
- **Citizen Portal Guards:** MVC BFF only (ZERO direct Ocelot calls); `.white-container` / scoped `.card-box` used (ZERO `.card-body` 339px trap); `.tone-success|warning|danger|info` & `.compact` used (ZERO bare `.success`/`.danger`/`.new`/`.finished`/`.alert`); component stylesheets authored in `.scss`; WCAG 2.2 AA `<label for>`, `aria-expanded`, `role="status"`, `>= 4.5:1` contrast, and responsive stacking verified at `1200px`, `992px`, `768px`, and `568px`.

---

## Checked vs Assumed

| Item | Source | Status | Evidence |
|---|---|---|---|
| Employee `ux2025` layout & shared components | `references/saqifa-design-system.md` & `src/Web/ClientApp` | VERIFIED | Confirmed `CustomRoutes.Service.ux2025`, `app-request-summary`, `app-task-decision`, `app-attachments-group` |
| Citizen C2-A Figma 2-column schema & traps | `references/saqifa-design-system.md` & `src/CitizenSPA` | VERIFIED | Confirmed `.card-body` 339px trap, `.tone-*` classes, `statuses_request.css`, MVC BFF contract |
| Allowed decisions per Employee role | `04-workflow-design.md` & `05-iam-design.md` | VERIFIED | Reviewer (`2`/`3`/`100`), Manager read-only (`2`/`100`) |
| GIS `<map-calcite>` height & disposal | `06-gis-design.md` | VERIFIED | `WKID 9357`, `GisConfigurations`, `ngOnDestroy` cleanup |
| Typography & zero foreign hosts | `docs/standards/web-delivery.md` §5 | VERIFIED | Self-hosted `TheSansArabPlain`, Font Awesome Free 6.7 |
