# MBMU / Saqifa Domain Capabilities Checklist

- **Last Reviewed:** 2026-12-19
- **Owner:** Platform Owner & Domain Service Leads
- **Update Trigger:** Any change to `BusinessShared/Integrations`, `BusinessShared/Invoices`, `BusinessShared/AmanaServiceRecords`, Core PDF adapter, or Ocelot gateway conventions (`scripts/sync-skill-refs.ps1` MUST be re-run after every edit).

Use this reference alongside `mbmu-standards-cheatsheet.md` whenever a service involves **PDF Reports**, **Payments / Invoices**, **External Integrations**, or **Platform / Gateway Registration**.

---

## 1. PDF Reports, Letters, Deeds & Invoices (`cshtml` -> PDF)

When a service generates printable documents (certificates, deeds, letters, invoices, approval notices):
- **Adapter Rule:** Generate PDFs through the platform's Core PDF adapter (never reference raw PDF engine types directly inside service code).
- **Mandatory Two-Variant Separation — Draft (`مسودة`) vs. Final Approved Copy:**
  - **Draft / Preview Copy (`مسودة`):**
    - Visible Arabic draft watermark (`مسودة — للاستعراض فقط`).
    - MUST NOT display official final approval date, digital signature stamp, official barcode/QR verification code, or final issued deed/license number.
  - **Final Approved Copy:**
    - Rendered ONLY after the final approval workflow gate succeeds.
    - Includes official QR / verification barcode, authorized signature/stamp block, official issue number, Hijri/Gregorian approval date, and invoice number (when applicable).
- **Storage & Logging:**
  - Never log base64 PDF content (log `[base64, size: N chars]`).
  - Avoid regenerating duplicate final files on repeated downloads — persist the final artifact reference and serve it idempotently.
- **Angular Download Wiring:**
  - Use a dedicated service method handling blob / base64 download with proper filename, loading state, and 4xx Arabic error toast.

---

## 2. Payments & Invoices (`InvoiceCalculator` / `Payment`)

When a service charges fees or issues SADAD / municipal invoices:
- **Shared Contracts:** Reuse `BusinessShared/Invoices` DTOs and status enums (never invent duplicate payment status enums).
- **Fee Calculation & Issuance:** Call the `InvoiceCalculator` and `Payment` integration wrappers from `BusinessShared/Integrations` (Mockup in Development, real client in higher environments).
- **Camunda Workflow Gateway Variables:**
  - `hasToPay` (`bool`): controls whether the process branches into the payment step.
  - `hasAlreadyPayedInvoice` (`bool`): prevents double-charging when a returned request re-enters the payment gateway.
- **Payment Callback & Idempotency:**
  - Payment confirmation callbacks must be idempotent (safe on duplicate webhook/message delivery).
  - Commit invoice status update in DB before advancing/correlating the Camunda process; log business key + invoice number (never payment credentials).

---

## 3. External Integrations (`BusinessShared/Integrations`)

Before writing any HTTP client to call an external government or messaging system, check `src/Shared/BusinessShared/Integrations`:
- **Standard 3-Part Module Pattern:** `I<System>Service` (interface) + `<System>Service` (real HTTP client) + `<System>MockupService` (deterministic local/DEV mockup).
- **DI Registration Rule:** Register the **Mockup** in `Development` (or when configured) and the **real client** in non-dev environments; bind endpoints from `appsettings` (never hardcoded URLs, never `new HttpClient()`).
- **Common MBMU Integrations & Domain Traps:**
  - **Deeds / Notary (`Deeds`) & Suspended Deeds (`SuspendedDeed`):** Suspended/cancelled deed verification MUST match **deed number + source + issue date** together — never match by deed number alone.
  - **Endowment (`Endowment`):** Reuse the platform's endowment ownership identifier contract (check `RID` / `SplitAndMerge` service guides).
  - **Government Entities:** Check the unified government entity code and government-ownership suspension rules (`RID` service guide).
  - **SMS / Notifications & Digital Signature:** Call ONLY after DB commit (HB 7.8) or inside an idempotent Hangfire job; mask mobile numbers in `Error`/`Warning` logs.
  - **Engineering Offices & Working Hours (`BusinessShared/Holidays`):** If engineering offices submit requests, check whether `HolidayCheckingService` must block submissions on weekends, official holidays, or outside working hours.

---

## 4. Platform Registration, CoreAPI Seeding & Gateway Wiring

Every new service needs coordinated platform registration (requiring **Platform Owner** approval):
1. **Service Catalogue (`BusinessShared/AmanaServiceRecords` & `CoreAPI`):**
   - Register the service ID, English/Arabic names, category, department, group mapping, and `process_definition_key` in `AmanaServiceRecords` so `CoreAPI` seeds `AmanaServices`.
   - Without `AmanaServices` registration, `sp_CamundaGetTasks` will NOT surface the service's tasks in the Employee Portal!
2. **Ocelot Gateway (`src/Shared/Gateways.Ocelot/ocelot.json`):**
   - Request gateway prefix, downstream port, authentication options, allowed HTTP methods, and timeout from the Platform Owner.
   - **Never edit `ocelot.json` without explicit human approval.**
3. **Citizen Portal (`src/CitizenSPA`):**
   - If citizens submit or track requests, register the service URL key in `MicroServicesUrl` configuration (never hardcode service host/port in components).
4. **Excel Exports (`BusinessShared/Excels` & `Reports`):**
   - Reuse `ExcelHelper` and register report/template constants in `BusinessShared/Reports`; ensure valid Excel sheet names (<= 31 chars, no invalid characters) and RTL Arabic column headers.
