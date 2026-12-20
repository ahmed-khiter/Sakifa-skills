# `saqifa-skills`

> **An installable, Matt Pocock-style AI skills plugin for end-to-end MBMU / Saqifa service delivery — 13 skills covering BOTH a chained 12-step new-service pipeline (`BA Handoff -> SRS Grilling -> DB/BPMN/IAM/GIS/UI Blueprints -> Gated Implementation -> 5-MCP Verification -> Dev/Arabic User Guides -> Automated PR Audit`) AND a daily existing-service enhancement / UI redesign / bug-fix workflow aligned with the Amana / Saqifa Design System for both Employee & Citizen Portals.**
>
> **حزمة مهارات احترافية قابلة للتثبيت بأسلوب Matt Pocock** تقود المطوّر والوكيل الذكي خطوة بخطوة — سواءً عند بناء **خدمة جديدة بالكامل** من متطلبات الـ BA (`User Story + SRS + GIS Layers + Camunda + Figma/UI`) حتى فتح الـ Pull Request، أو في **الشغل اليومي لتعديل خدمة قائمة أو تصميم وتعديل واجهات بوابة الموظفين وبوابة المواطن** وفق هوية وديزاين الأمانة (سقيفة) — مع ربط مباشر بـ **5 خوادم MCP** وفحص حتمي آلي للـ PR وتطبيق صارم لمعايير هندسة منصة سقيفة (MBMU).

![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)
![Version: 1.3.0](https://img.shields.io/badge/Version-1.3.0-informational.svg)
![Skills: 13](https://img.shields.io/badge/Skills-13%20(12%20Pipeline%20%2B%20Daily%20Enhance)-brightgreen.svg)
![MCP Servers: 5](https://img.shields.io/badge/MCP%20Servers-5%20(npm%20%26%20NuGet)-orange.svg)
![Compatible](https://img.shields.io/badge/Works%20With-Claude%20Code%20%7C%20Antigravity%20%7C%20Cursor%20%7C%20Codex-purple.svg)

---

## لماذا `saqifa-skills`؟ | Why This Exists

عند استلام خدمة جديدة أو تذكرة تطوير يومية، يقضي المطوّر وقتاً طويلاً في قراءة الـ SRS المتفرّق، اكتشاف أسئلة غامضة متأخراً أثناء الكود، مطابقة طبقات الـ GIS يدوياً، رسم الـ ERD والـ BPMN وهيكل مجموعات Keycloak، ثم كتابة الـ Handoff ودليل المستخدم ومراجعة الـ PR.

**`saqifa-skills` تحوّل هذا كله إلى مهارات متسلسلة ذاتية الاكتفاء — كل مهارة فيها:**
1. **تقرأ مخرجات المهارة السابقة** تلقائياً من `.saqifa-work/<service-slug>/`.
2. **تتصل حياً ببيئة DEV** عبر الـ 5 MCPs لاكتشاف الفجوات والتعارضات قبل كتابة سطر كود واحد.
3. **تشيل العبء الثقيل عن المطوّر** وتنتج ملفات Blueprint منظّمة بمخططات `Mermaid` + ملخص تنفيذي قصير.
4. **تنتهي بتسليم صريح (`Next Skill Handoff`)** يخبر المطوّر بالأمر التالي مباشرةً.
5. **محمولة 100%:** كل مهارة تضم نسخها المرجعية داخل مجلدها (`skills/<name>/references/`) فتعمل بدون أي روابط مكسورة سواء ثبّتها عبر Claude Code Marketplace أو `npx skills add` أو Antigravity.

---

## التثبيت السريع (دقيقتين فقط) | Quick Install

### 1. Claude Code Plugin Marketplace *(موصى به — يظهر `/saqifa-skills:*` مثل Matt Pocock)*

```text
/plugin marketplace add ahmed-khiter/Sakifa-skills
/plugin install saqifa-skills@saqifa-skills
```

*(ملاحظة: اسم مستودع GitHub هو `Sakifa-skills` بينما اسم الـ Plugin والـ Slash Commands هو `saqifa-skills`.)*

### 2. Cross-Agent CLI (`npx skills add`) *(Claude Code, Cursor, Codex, Windsurf, Antigravity)*

```bash
npx skills add ahmed-khiter/Sakifa-skills
```

### 3. Antigravity Plugin أو التثبيت المحلي الفوري (Windows PowerShell)

```powershell
# تثبيت محلي لجميع الأدوات (Claude Code + Antigravity + داخل الريبو)
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-local.ps1 -Target all -RepoPath "D:\path\to\MBMU_System" -Force
```

> **لـ Antigravity فقط:** استخدم `-Target antigravity` (ينسخ الإضافة شاملاً `rules/AGENTS.md` و `mcp_config.json` إلى `%USERPROFILE%\.gemini\config\plugins\saqifa-skills`).

---

## مساران متكاملان | Two Complete Workflows

### المسار الأول: بناء خدمة جديدة بالكامل (12-Step Chained Pipeline)

```mermaid
flowchart TD
    BA["BA Deliverables<br/>User Story + SRS + GIS Layers + Business BPMN + Figma"]
    S1["1. /saqifa-skills:start-service<br/>Intake & 5-MCP Preflight<br/>-> 01-service-intake.md"]
    S2["2. /saqifa-skills:grill-srs<br/>Live DEV Cross-Check & Relentless Grilling<br/>-> 02-ba-clarification-brief.md<br/>-> 02-phase-0-decision-log.md"]
    G0{"Phase 0 Gate<br/>All Ambiguities Resolved?"}
    S3["3. /saqifa-skills:design-db<br/>ERD, EF Core Entities, DTOs & Guarded Migrations<br/>-> 03-database-design.md"]
    S4["4. /saqifa-skills:design-workflow<br/>HB 11 Camunda 7 BPMN & Deploy Preview<br/>-> 04-workflow-design.md"]
    S5["5. /saqifa-skills:design-iam<br/>Keycloak Realm amana, Groups.cs & Auth Matrix<br/>-> 05-iam-design.md"]
    S6["6. /saqifa-skills:design-gis<br/>ArcGIS Live Layers, WKID 9357, DISTRICT_ID & Locks<br/>-> 06-gis-design.md"]
    S7["7. /saqifa-skills:design-ui<br/>Saqifa Design System: Employee ux2025 & CitizenSPA<br/>-> 07-ui-design.md"]
    S8["8. /saqifa-skills:plan-implementation<br/>Gated Full-Stack Delivery Plan & Test Strategy<br/>-> 08-implementation-plan.md"]
    S9["9. /saqifa-skills:implement-phase<br/>Execute ONE Gated Phase + Tests + Build Proof<br/>-> Updates 08-implementation-plan.md"]
    G9{"More Phases?"}
    S10["10. /saqifa-skills:verify-and-debug<br/>Live 5-MCP E2E Verification & Root-Cause Triage<br/>-> 09-verification-report.md"]
    S11["11. /saqifa-skills:handoff-and-guides<br/>Developer AGENTS.md + Runbook + Arabic User Guide<br/>-> 10-developer-handoff-and-runbook.md<br/>-> 11-user-guide-ar.md"]
    S12["12. /saqifa-skills:prepare-pr<br/>Deterministic audit-pr.ps1 + MBMU PR Description<br/>-> 12-pr-audit-and-description.md"]

    BA --> S1 --> S2 --> G0
    G0 -- "Open Questions -> Send Brief to BA / GIS / Security / UIUX" --> S2
    G0 -- "Decisions Locked" --> S3
    S3 --> S4 --> S5 --> S6 --> S7 --> S8 --> S9 --> G9
    G9 -- "Next Phase (PR every 2-3 phases)" --> S9
    G9 -- "All Phases Done" --> S10 --> S11 --> S12
```

### المسار الثاني: الشغل اليومي على خدمة قائمة أو تعديل الواجهات (`/saqifa-skills:enhance-service` & `/saqifa-skills:design-ui`)

```mermaid
flowchart LR
    T["Daily Ticket / UI Update / Bug Fix<br/>Existing Service"] --> UI["Optional: /saqifa-skills:design-ui<br/>Standalone Saqifa UI Blueprint<br/>Employee ux2025 & CitizenSPA"]
    UI --> E["/saqifa-skills:enhance-service<br/>Read AGENTS.md + Saqifa Design + 5-MCP Baseline<br/>Characterization Tests + Minimal Fix"]
    T --> E
    E --> V["/saqifa-skills:verify-and-debug<br/>Live 5-MCP Check (Optional)"]
    V --> P["/saqifa-skills:prepare-pr<br/>audit-pr.ps1 + PR Description"]
    E --> P
```

---

## دليل المهارات الـ 13 | Command Reference

| # | الأمر (Slash Command) | الوظيفة الأساسية | الـ MCPs المستخدمة | ملف المخرج (`.saqifa-work/<slug>/`) |
|---|---|---|---|---|
| 1 | `/saqifa-skills:start-service` | استلام ملفات الـ BA، اختيار الخدمة المرجعية، فحص اتصال الـ 5 MCPs، التأكد من الفرع | All 5 (Preflight) | `01-service-intake.md` |
| 2 | `/saqifa-skills:grill-srs` | مطابقة الـ SRS حياً مع DEV، استجواب صارم سؤالاً بسؤال بأسلوب `grill-me`، توليد أسئلة للـ BA/GIS/Security/UIUX، وقفل سجل قرارات **Phase 0** | Camunda, Keycloak, ArcGIS, SQL | `02-ba-clarification-brief.md` + `02-phase-0-decision-log.md` |
| 3 | `/saqifa-skills:design-db` | رسم الـ ERD، تصميم كيانات EF Core والـ DTOs والهجرات المحمية (`Up` محمي + `Down` معلّق) مع فحص حي لـ SQL Server | SQL Server | `03-database-design.md` |
| 4 | `/saqifa-skills:design-workflow` | تحويل مسودة الـ Business إلى BPMN مطابق لقواعد **HB 11** (`${decision == 2}`, `DecisionStatusEnum`, `formKey="details"`) + معاينة النشر | Camunda, Keycloak | `04-workflow-design.md` |
| 5 | `/saqifa-skills:design-iam` | تصميم شجرة مجموعات Keycloak (`amana`)، ثوابت `Groups.cs`، ومصفوفة `[GroupAuthorize]` و `HasReadAccess`/`HasEditAccess` | Keycloak, Camunda | `05-iam-design.md` |
| 6 | `/saqifa-skills:design-gis` | التحقق الحي من كل طبقة وحقل و Domain في ArcGIS، فرض `WKID 9357` و `DISTRICT_ID` و `returnTrueCurves: false` وقفل القطع وتكامل Angular | ArcGIS / GIS | `06-gis-design.md` |
| 7 | `/saqifa-skills:design-ui` | **تصميم واجهات سقيفة (بوابة الموظفين `ux2025` + بوابة المواطن `CitizenSPA`):** الألوان والخطوط (`#007167`, `TheSansArabPlain`)، شارات الحالات، المكونات المشتركة، الـ BFF، RTL و WCAG 2.2 AA، وتفادي مصائد الـ CSS (يعمل داخل المسار أو منفرداً `Standalone`) | Codebase & Standards | `07-ui-design.md` |
| 8 | `/saqifa-skills:plan-implementation` | دمج التصميمات في خطة تنفيذ مرحلية Full-Stack شاملة PDF/Payments/Integrations/`AmanaServiceRecords`/Ocelot/Angular Saqifa UI/Tests | Optional read | `08-implementation-plan.md` |
| 9 | `/saqifa-skills:implement-phase` | تنفيذ **مرحلة واحدة فقط** مع الاختبارات، فحص بوابات الموافقة البشرية وتطبيق نظام تصميم سقيفة، تشغيل Build/Tests، وتسجيل إثبات `Done When` ثم التوقف للمراجعة | Optional read | Updates `08-implementation-plan.md` |
| 10 | `/saqifa-skills:verify-and-debug` | تحقق حي وتتبع أي طلب (شاملاً قلب رقم الطلب RTL) عبر الأنظمة الخمسة وتحديد السبب الجذري بالأدلة | All 5 MCPs | `09-verification-report.md` |
| 11 | `/saqifa-skills:handoff-and-guides` | توليد دليل المطوّر (`AGENTS.md` + Runbook النشر) + **دليل مستخدم عربي احترافي** للموظفين | Camunda, Keycloak, ArcGIS | `10-developer-handoff-and-runbook.md` + `11-user-guide-ar.md` |
| 12 | `/saqifa-skills:prepare-pr` | تشغيل الفاحص الحتمي [`audit-pr.ps1`](skills/prepare-pr/scripts/audit-pr.ps1) + تدقيق شامل لـ `git diff` وتوليد وصف PR جاهز | Git diff | `12-pr-audit-and-description.md` |
| ★ | `/saqifa-skills:enhance-service` | **المسار اليومي للخدمات القائمة وتعديلات الواجهات وإصلاح الأخطاء:** قراءة `AGENTS.md` ومرجع ديزاين سقيفة وسجل الأخطاء، فحص DEV، اختبارات توصيفية أولاً، تعديل محصور نظيف | All 5 (Read-only) | `enhance-<work-item>.md` |

---

## ربط خوادم الـ 5 MCPs | Connecting the 5 Enterprise MCPs

تعمل جميع المهارات بنفس الكفاءة سواء اخترت **نسخة npm (`npx -y`)** أو **نسخة NuGet (.NET 10 `dnx --yes`)**. راجع خريطة الأدوات الكاملة في [`references/mcp-tool-map.md`](references/mcp-tool-map.md).

| النظام | حزمة npm (`npx -y`) | حزمة NuGet (`dnx --yes`) | الوضع الافتراضي |
|---|---|---|---|
| **Camunda 7/8** | `@ahmed-khiter/camunda-workflow-mcp` | `GenericMcp.Camunda` | `read-only` (كتابة محمية على DEV فقط) |
| **Keycloak 21+** | `@ahmed-khiter/keycloak-iam-mcp` | `GenericMcp.Keycloak` | `read-only` (كتابة محمية على DEV فقط) |
| **ArcGIS REST** | `arcgis-server-mcp` | `GenericMcp.ArcGis` | قراءة فقط بشكل صارم |
| **SQL Server** | `sqlserver-readonly-mcp` | `GenericMcp.SqlServer` | قراءة فقط بشكل صارم (`SELECT` فقط) |
| **Elasticsearch** | `elasticsearch-logs-mcp` | `GenericMcp.Elasticsearch` | قراءة فقط بشكل صارم |

### خطوات الربط السريع وسياسة فصل بيانات الدخول حسب البيئة (Per-Environment Credential Separation)
1. **مبدأ الأمان الحاسم:** خوادم MCP لا تملك مفهوماً داخلياً لـ DEV مقابل Stage أو Production — الحماية تعتمد على **الحسابات والـ URLs التي تمررها**. لذلك:
   - خصّص **حساباً منفصلاً لكل بيئة** (`dev-mcp-reader` منفصل عن `stage-mcp-reader` و `prod-mcp-reader`).
   - اجعل الوضع الافتراضي دائماً **`read-only`** (`MCP_MODE=read-only`). لا تفعّل `read-write` إلا على DEV/local بحساب DEV محدود الصلاحيات فقط.
   - حسابات SQL (`db_datareader` فقط) و ArcGIS و Elasticsearch يجب أن تكون للقراءة فقط دائماً.
   - عند اكتشاف أي بيئة غير DEV أو وضع `read-write` خارج DEV، يتوقف `/saqifa-skills:start-service` فوراً (**Hard Stop**) ويمنع `check-stage-gate.ps1` أي مرحلة لاحقة حتى يتم تسجيل موافقة بشرية صريحة.
2. راجع المتغيرات المطلوبة في [`.env.example`](.env.example) واضبطها في بيئتك المحلية (**لا ترفع أي كلمة مرور أو Token أبداً**).
3. اختر القالب المناسب وانسخه إلى جذر مشروعك باسم `.mcp.json`:
   - **مستخدمو npm / Node.js:** [`mcp-templates/.mcp.npm.json`](mcp-templates/.mcp.npm.json)
   - **مستخدمو .NET 10 / NuGet:** [`mcp-templates/.mcp.nuget.json`](mcp-templates/.mcp.nuget.json)
   - **مستخدمو Antigravity Plugin:** يُقرأ [`mcp_config.json`](mcp_config.json) تلقائياً عند تفعيل الإضافة.

---

## النضج الهندسي والتحقق الآلي | Engineering Maturity, State, Gates & Docs

- **حالة مهيكلة (`service-manifest.yaml`):** مخطط [`schemas/service-manifest.schema.json`](schemas/service-manifest.schema.json) + قالب [`templates/service-manifest.yaml`](templates/service-manifest.yaml) + مدقّق [`scripts/validate-manifest.ps1`](scripts/validate-manifest.ps1) (القيم المجهولة تبقى `null` دائماً).
- **بوابات حتمية (`check-stage-gate.ps1`):** لا تبدأ أي مرحلة بدون وجود وتحقق مخرج المرحلة السابقة، وقفل Phase 0 (`LOCKED`)، وتجاوز بوابات الإصدارات (`Keycloak 21+`, `Camunda 7.15+`, `ArcGIS 10.6+`)، وموافقة الأمان عند أي بيئة غير DEV.
- **قواعد الترقية ومصدر الحقيقة:** [`docs/promotion-rules.md`](docs/promotion-rules.md) (ما يُرقّى إلى `docs/services/<ServiceName>/` مقابل ما يبقى مؤقتاً في `.saqifa-work/`).
- **قواعد الفشل والاستئناف و `Checked vs Assumed`:** [`references/failure-and-resume-rules.md`](references/failure-and-resume-rules.md).
- **مقاييس الأداء لكل تشغيل (`run-metrics.yaml`):** [`schemas/run-metrics.schema.json`](schemas/run-metrics.schema.json) + [`scripts/validate-metrics.ps1`](scripts/validate-metrics.ps1).
- **اختبارات سلوكية و Eval Fixtures:** [`tests/fixtures/sample-service/`](tests/fixtures/sample-service/) + [`scripts/validate-eval-fixture.ps1`](scripts/validate-eval-fixture.ps1) + [`tests/test-audit-pr.ps1`](tests/test-audit-pr.ps1).
- **وثائق المنتج والإصدارات:** [`CHANGELOG.md`](CHANGELOG.md) | [`COMPATIBILITY.md`](COMPATIBILITY.md) | [`docs/worked-example.md`](docs/worked-example.md) | [`docs/update-policy.md`](docs/update-policy.md) | [`docs/public-repo-hygiene-report.md`](docs/public-repo-hygiene-report.md) *(تقرير فقط بدون إعادة كتابة)*.

---

## الفاحص الحتمي للـ PR | Deterministic PR Scanner (`audit-pr.ps1`)

يمكن تشغيل الفاحص المرفق مع مهارة `prepare-pr` مباشرةً من أي فرع تطوير في مشروع MBMU قبل فتح الـ PR:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<path-to-saqifa-skills>\skills\prepare-pr\scripts\audit-pr.ps1" -BaseRef origin/production
```

يفحص الفاحص تلقائياً الأسطر المضافة في `git diff` ويكشف بدقة:
- تسريب `ex.Message` أو استخدام `SetErrorDetails` / `LoadErrorDetails` / `Generate_ErrorResponse`
- استدعاءات `.Result` / `.Wait()` / `GetAwaiter().GetResult()` و `Database.Migrate()` و `new TransactionScope`
- استخدام `DISTRICTCODE` بدل `DISTRICT_ID` أو `returnTrueCurves: true`
- تسريب الأسرار أو IPs الداخلية أو `base64` في السجلات
- Controller جديد بدون `[GroupAuthorize]` / `[UserAuthorize]` أو عناصر BPMN ممنوعة في HB 11
- مخالفات نظام تصميم سقيفة والواجهات: استيراد Google Fonts أو CDNs أجنبية، استخدام `@ngx-translate`/`jhiTranslate`، استخدام `ngb-pagination` في بوابة الموظفين، مصيدة `.card-body` (`height: 339px !important`) في بوابة المواطن، `::ng-deep` و `[innerHTML]`
- وجود ملفات `.saqifa-work/` أو `bin/` / `obj/` / `.env` في `git status`

---

## ضمانات الأمان والمعايير الهندسية | Safety & Guardrails

- **قواعد دائمة التفعيل ([`rules/AGENTS.md`](rules/AGENTS.md)):** تبقى فعّالة طوال تشغيل الإضافة في Antigravity (تشمل ضمانات نظام تصميم سقيفة لبوابتي الموظفين والمواطن).
- **مرجع نظام تصميم سقيفة ([`references/saqifa-design-system.md`](references/saqifa-design-system.md)):** مرجع موثّق من الكود الفعلي للألوان (`#007167`/`#1F514D`/`#00958A`)، خط `TheSansArabPlain`، شارات `statuses_request`، مخططات `ux2025` و `CitizenSPA` (معالج Figma بعمودين والنماذج الكلاسيكية)، المكونات المشتركة، ومصائد الـ CSS في كل بوابة.
- **تغطية قدرات سقيفة المتقدمة ([`references/mbmu-capabilities-checklist.md`](references/mbmu-capabilities-checklist.md)):** تقارير PDF (مسودة `مسودة` مقابل نهائي)، الفواتير والدفع (`hasToPay`/`hasAlreadyPayedInvoice`)، التكاملات الخارجية (`BusinessShared/Integrations` و `SuspendedDeed` و `Holidays`)، وتسجيل `AmanaServiceRecords` و `ocelot.json`.
- **تحقق آلي مستمر (CI — [`.github/workflows/validate.yml`](.github/workflows/validate.yml)):** يفحص تلقائياً مع كل Push/PR صحة ملفات JSON، تزامن مراجع المهارات الذاتية (`sync-skill-refs.ps1 -Check`)، صحة Frontmatter والروابط، صياغة PowerShell، وخلو الريبو من الأسرار أو IPs الداخلية.

---

## هيكل المستودع | Repository Structure

```text
Sakifa-skills/
├── .claude-plugin/
│   ├── marketplace.json               # Claude Code Plugin Marketplace manifest
│   └── plugin.json                    # Claude Code Plugin manifest
├── .github/workflows/
│   └── validate.yml                   # Automated CI validation (JSON, frontmatter, links, PS1, secrets)
├── plugin.json                        # Antigravity Plugin manifest
├── mcp_config.json                    # Antigravity 5-MCP config (npx -y, ${ENV_VAR})
├── rules/
│   └── AGENTS.md                      # Always-on Antigravity plugin safety guardrails
├── .env.example                       # Placeholder env vars for all 5 MCPs
├── .gitignore                         # Ignores .env, .mcp.json, .saqifa-work/
├── LICENSE                            # MIT License
├── mcp-templates/
│   ├── .mcp.npm.json                  # Ready-to-copy .mcp.json (npm / npx)
│   └── .mcp.nuget.json                # Ready-to-copy .mcp.json (NuGet / dnx)
├── references/                        # Canonical reference sources (synced into each skill)
│   ├── mcp-tool-map.md                # Unified npm & NuGet 5-MCP tool mapping
│   ├── mbmu-standards-cheatsheet.md   # Distilled MBMU / Saqifa engineering rules
│   ├── mbmu-capabilities-checklist.md # PDF, Payments, Integrations & CoreAPI/Ocelot checklist
│   ├── saqifa-design-system.md        # Code-verified Employee & Citizen Portal UI design system
│   └── failure-and-resume-rules.md    # Failure recovery, resume & Checked-vs-Assumed rules
├── scripts/
│   ├── install-local.ps1              # Local installer (-Target claude|antigravity|repo|all)
│   └── sync-skill-refs.ps1            # Keeps skills/<name>/references/ synced for npx skills add
├── skills/                            # 13 self-contained skills (each with own references/)
│   ├── start-service/
│   ├── grill-srs/
│   ├── design-db/
│   ├── design-workflow/
│   ├── design-iam/
│   ├── design-gis/
│   ├── design-ui/                     # NEW: Employee ux2025 & CitizenSPA Saqifa UI Design Blueprint
│   ├── plan-implementation/
│   ├── implement-phase/               # Gated phase-by-phase code + tests execution
│   ├── verify-and-debug/
│   ├── handoff-and-guides/
│   ├── prepare-pr/                    # Includes deterministic scripts/audit-pr.ps1
│   └── enhance-service/               # Daily workflow for existing services, UI updates & bug fixes
└── README.md
```

---

## المساهمة وتطوير مهارة جديدة | Contributing

1. أنشئ مجلداً جديداً تحت `skills/<skill-name>/` باسم `kebab-case`.
2. أضف `SKILL.md` بـ YAML Frontmatter (`name` مطابق للمجلد، `description` واضح) وقسم `## Next Skill Handoff`.
3. إذا عدّلت أي ملف في `references/`، شغّل `powershell -NoProfile -File .\scripts\sync-skill-refs.ps1` لتحديث النسخ الذاتية داخل المهارات.
4. تأكد من مرور كل فحوصات `.github/workflows/validate.yml` قبل فتح Pull Request.
