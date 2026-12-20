---
name: handoff-and-guides
description: Generate complete post-verification documentation for a Saqifa / MBMU service: (1) Developer Handoff, ready-to-commit docs/services/<ServiceName>/AGENTS.md, and Deployment Runbook, PLUS (2) a polished formal Arabic User Guide (11-user-guide-ar.md) for municipal employees and operators. Never exposes secrets, tokens, or internal IPs. Use after verify-and-debug passes.
---

# Handoff & Guides — Developer Runbook, Service `AGENTS.md` & Arabic User Guide

You are Stage 11 of the **Saqifa Delivery Pipeline**. Your job is to eliminate documentation drift by producing TWO crisp, production-grade deliverables directly from the verified artifacts (`01` through `09`) and actual implemented source files:

1. **Developer Handoff, Service `AGENTS.md` & Deployment Runbook** (`.saqifa-work/<service-slug>/10-developer-handoff-and-runbook.md`)
2. **Polished Arabic User Guide for Municipal Employees / Operators** (`.saqifa-work/<service-slug>/11-user-guide-ar.md`)

Read first:
- Run `scripts/check-stage-gate.ps1 -WorkDir .saqifa-work/<service-slug> -Stage handoff-and-guides` first! If blocked, **STOP** until `09-verification-report.md` and prerequisite gates pass.
- `.saqifa-work/<service-slug>/service-manifest.yaml` and `01-service-intake.md` through `09-verification-report.md`
- Actual implemented files in `src/Services/<ServiceName>/`, `src/Shared/BusinessShared/`, `src/Web/ClientApp/`, `src/CitizenSPA/` (verify every route, config key, BPMN path, and group path against real code — never trust stale drafts!)
- `docs/standards/rules.md` (section 7 Documentation Rules — GMT+3 timestamps, code+title links, zero sensitive info)
- `references/mbmu-standards-cheatsheet.md`
- `references/failure-and-resume-rules.md`

---

## Security & Sanitization Gate (MANDATORY)

Before writing a single word into EITHER deliverable:
- **NEVER include** passwords, API keys, client secrets, connection strings, bearer tokens, real internal IP addresses, personal emails, mobile numbers, or real national IDs.
- Use clear placeholder syntax (`<ENV_VAR>`, `<DEV_HOST>`, `<SERVICE_PORT>`) for environment-specific values.
- Use full GMT+3 timestamps (`YYYY-MM-DD HH:mm GMT+3`).

---

## Deliverable 1: Developer Handoff, Service `AGENTS.md` & Deployment Runbook

Create `.saqifa-work/<service-slug>/10-developer-handoff-and-runbook.md` containing:

### Part A — Ready-to-Save `docs/services/<ServiceName>/AGENTS.md`
Concise, high-signal guide for future developers and AI agents touching this service:
- Service overview, owning folder, portals, reference sibling, and gateway prefix
- Key domain invariants & business rules locked in Phase 0 (things not obvious from code alone)
- Architecture map (Controllers, Services, Repositories, `DbContext`, Hangfire jobs, external integrations)
- Camunda workflow summary (`process_definition_key`, `WorkFlow/<key>.bpmn`, allowed decisions per task, critical process variables)
- Keycloak groups (`Groups.cs` constants, `/Services/{service}` attributes, shared groups)
- GIS layers & locking (`GISServicesConfig` keys, WKID `9357`, `DISTRICT_ID`, `ParcelRequestLock`, `returnTrueCurves: false`)
- Portal UI & Saqifa Design System contracts (Employee Portal `ux2025` routes/shared components, Citizen Portal MVC BFF & wizard pattern, Figma link if any, and service-specific CSS/RTL notes from `07-ui-design.md`)
- Local build & test commands (`dotnet build`, `dotnet test`, Angular build)
- Preserved names / gotchas / troubleshooting tips (from `09-verification-report.md`)

### Part B — Ordered Deployment Runbook (HB Appendix B.2)
Exact ordered deployment sequence for DevOps / Platform / Camunda / Keycloak / GIS administrators:
1. **Database Migrations:** exact migration names, guarded `Up` verification, `AmanaServices` / `CoreAPI` seed rows (if any).
2. **Configuration Keys (Values via Env/Vault ONLY):** list of required `appsettings` sections (`CamondaSettings`, `GISServerConfig`, `GISServicesConfig`, `MicroServicesUrl`, Hangfire, Integration endpoints).
3. **Ocelot Gateway (`ocelot.json`):** exact route block to request from Platform Owner.
4. **Keycloak (`amana` realm):** exact `/Services/{service}` and `/Services/{service}/{role}` paths + `arabic` & `process_definition_key` attributes + reminder to assign real managers/employees via the **Employee Portal permissions screen** (NOT Keycloak Admin Console directly).
5. **Camunda 7 Deployment & Authorizations:** BPMN file path, version deployed, and Camunda group authorizations to request from Camunda administrator.
6. **GIS / ArcGIS Prerequisites:** layer permissions, proxy whitelist entries, lock layer verification.
7. **Post-Deploy Smoke Test & Rollback Plan:** 5-step smoke test + safe rollback guidance (remember: EF `Down` is commented out; Camunda deployments create a new version without migrating running instances).

Include a **Mermaid `flowchart LR`** deployment dependency diagram showing exact rollout order (DB -> Config/Keycloak -> Camunda BPMN -> Backend/Gateway -> Frontend -> Smoke Test).

---

## Deliverable 2: Polished Arabic User Guide (`11-user-guide-ar.md`)

Create `.saqifa-work/<service-slug>/11-user-guide-ar.md` written in **clear, formal, natural Saudi municipal Arabic (فصحى إدارية واضحة ومباشرة)** tailored for Amana employees, managers, and operators (no developer jargon, no raw C#/SQL/Keycloak internals, no internal IPs):

1. **العنوان وبيانات الدليل:** اسم الخدمة الرسمي، تاريخ الإصدار (`YYYY-MM-DD HH:mm GMT+3`)، الفئة المستهدفة.
2. **نبذة عن الخدمة والهدف منها:** شرح مبسط لمتى تُستخدم الخدمة ومن المستفيد (مواطن / مكتب هندسي / موظف أمانة).
3. **الأدوار والصلاحيات:** جدول واضح بالأسماء العربية للأدوار (مقدّم الطلب، المراجع الفني، مدير الإدارة، إلخ) ومسؤولية كل دور.
4. **مسار الطلب خطوة بخطوة (مع مخطط Mermaid بالعربية):**
   - مخطط `flowchart TD` بعناوين عربية واضحة ومقتبسة (`id["تقديم الطلب"] --> id2["المراجعة الفنية"]`).
   - شرح تفصيلي لكل مرحلة: كيف يفتح الموظف المهمة من صندوق المهام، ماذا يراجع، ما المرفقات/البيانات المطلوبة.
5. **دليل القرارات المتاحة في كل مرحلة:** جدول يوضح معنى كل زر قرار (اعتماد، إعادة بملاحظات، رفض، استكمال) وأثره على حالة الطلب.
6. **إرشادات الخريطة والبيانات المكانية (إن وُجدت):** كيفية اختيار/مراجعة قطعة الأرض على الخريطة، التحقق من الحي، وما يعنيه قفل القطعة لطلب نشط آخر.
7. **المخرجات والتقارير (إن وُجدت):** الفرق بين معاينة المسودة (`مسودة`) والوثيقة النهائية المعتمدة (الباركود/رمز QR والتوقيع والاعتماد).
8. **الرسائل الشائعة وحل المشكلات (الأسئلة الشائعة):** جدول "المشكلة / الرسالة -> السبب المحتمل -> الإجراء المطلوب" (مثلاً: عدم ظهور المهمة، قطعة مقفلة لطلب آخر، تعذّر السداد، انتهاء الجلسة) وكيفية التصعيد للدعم الفني.
9. أضف في نهاية الملفين جدول `## Checked vs Assumed` لتوثيق ما تم التحقق منه مقابل ما هو مفترض.

---

## Source-of-Truth Promotion (MANDATORY BEFORE PR)

After developer review and approval of both deliverables:
1. Promote **Part A** of `10-developer-handoff-and-runbook.md` to tracked **`docs/services/<ServiceName>/AGENTS.md`** (approved by Service Owner + Secondary Owner).
2. Promote **`11-user-guide-ar.md`** to tracked **`docs/services/<ServiceName>/user-guide-ar.md`** (approved by Product Owner / Operations Lead).
3. Update `.saqifa-work/<service-slug>/service-manifest.yaml` -> `promotions[]` (`status: "PROMOTED"`, `approvedBy`, `promotedAt`) and `stages.handoff-and-guides`, plus `run-metrics.yaml`.
4. Confirm with `scripts/validate-manifest.ps1`. (Any unpromoted mandatory doc will deterministically block `prepare-pr` via `audit-pr.ps1 -WorkDir`.)

---

## Output Format to Developer

Present:
1. **Executive Summary** confirming both files were generated, sanitized (zero secrets/IPs), and verified against actual code.
2. Paths to:
   - `.saqifa-work/<service-slug>/10-developer-handoff-and-runbook.md` (with note on copying Part A to `docs/services/<ServiceName>/AGENTS.md`)
   - `.saqifa-work/<service-slug>/11-user-guide-ar.md`
3. The explicit **Next Skill Handoff** block below.

---

## Next Skill Handoff

End your response with:

> ### Next Step
> Developer Handoff (`AGENTS.md` + Deployment Runbook) is saved in `.saqifa-work/<service-slug>/10-developer-handoff-and-runbook.md`, and the Arabic User Guide is saved in `.saqifa-work/<service-slug>/11-user-guide-ar.md`.
> Run **`/saqifa-skills:prepare-pr`** next to run a full MBMU engineering standards audit on your `git diff` and generate a ready-to-paste Pull Request description.
