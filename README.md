# `saqifa-skills`

> **An installable, Matt Pocock-style AI skills plugin for end-to-end municipal / enterprise service delivery — chaining 10 slash commands from BA handoff (`User Story + SRS + GIS Layers + Camunda Draft`) all the way to live 5-MCP verification, Developer/Arabic User Guides, and an audited Pull Request.**
>
> **حزمة مهارات احترافية قابلة للتثبيت بأسلوب Matt Pocock** تقود المطوّر والوكيل الذكي خطوة بخطوة من لحظة استلام متطلبات الـ Business Analyst (`User Story + SRS + GIS Layers + Camunda`) حتى فتح الـ Pull Request، مع ربط مباشر بـ **5 خوادم MCP** (Camunda، Keycloak، ArcGIS، SQL Server، Elasticsearch) وتطبيق صارم لمعايير هندسة منصة سقيفة (MBMU).

![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)
![Skills: 10 Chained](https://img.shields.io/badge/Skills-10%20Chained-brightgreen.svg)
![MCP Servers: 5](https://img.shields.io/badge/MCP%20Servers-5%20(npm%20%26%20NuGet)-orange.svg)
![Compatible](https://img.shields.io/badge/Works%20With-Claude%20Code%20%7C%20Antigravity%20%7C%20Cursor%20%7C%20Codex-purple.svg)

---

## لماذا `saqifa-skills`؟ | Why This Exists

عند استلام خدمة جديدة من الـ Business Analyst، يقضي المطوّر أياماً في قراءة الـ SRS المتفرّق، اكتشاف أسئلة غامضة متأخراً أثناء الكود، مطابقة طبقات الـ GIS يدوياً، رسم الـ ERD والـ BPMN وهيكل مجموعات Keycloak، ثم كتابة الـ Handoff ودليل المستخدم ومراجعة الـ PR.

**`saqifa-skills` تحوّل هذه الرحلة إلى 10 مهارات متسلسلة كل مهارة فيها:**
1. **تقرأ مخرجات المهارة السابقة** تلقائياً من `.saqifa-work/<service-slug>/`.
2. **تتصل حياً ببيئة DEV** عبر الـ 5 MCPs لاكتشاف الأخطاء والفجوات قبل كتابة سطر كود واحد.
3. **تشيل العبء الثقيل عن المطوّر** وتنتج ملف Blueprint منظّم مع رسومات `Mermaid` + ملخص تنفيذي قصير.
4. **تنتهي بتسليم صريح (`Next Skill Handoff`)** يخبر المطوّر بالأمر التالي مباشرةً.

---

## التثبيت السريع (دقيقتين فقط) | Quick Install

### 1. Claude Code Plugin Marketplace *(موصى به — يظهر `/saqifa-skills:*` مثل Matt Pocock)*

```text
/plugin marketplace add <YOUR_GITHUB_ORG_OR_USER>/saqifa-skills
/plugin install saqifa-skills@saqifa-skills
```

بعد التثبيت، اكتب `/` داخل Claude Code لتظهر لك كل المهارات العشر مباشرةً (`/saqifa-skills:start-service`, `/saqifa-skills:grill-srs`, ...).

### 2. Cross-Agent CLI (`npx skills add`) *(Claude Code, Cursor, Codex, Windsurf, Antigravity)*

```bash
npx skills add <YOUR_GITHUB_ORG_OR_USER>/saqifa-skills
```

### 3. Antigravity Plugin أو التثبيت المحلي الفوري (Windows PowerShell)

```powershell
# تثبيت محلي لجميع الأدوات (Claude Code + Antigravity + داخل الريبو)
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-local.ps1 -Target all -RepoPath "D:\path\to\MBMU_System" -Force
```

> **لـ Antigravity فقط:** استخدم `-Target antigravity` (ينسخ الإضافة إلى `%USERPROFILE%\.gemini\config\plugins\saqifa-skills`).

---

## مسار التسليم المتسلسل | The 10-Step Chained Pipeline

```mermaid
flowchart TD
    BA["BA Deliverables<br/>User Story + SRS + GIS Layers + Business BPMN"]
    S1["1. /saqifa-skills:start-service<br/>Intake & 5-MCP Preflight<br/>-> 01-service-intake.md"]
    S2["2. /saqifa-skills:grill-srs<br/>Live DEV Cross-Check & Relentless Grilling<br/>-> 02-ba-clarification-brief.md<br/>-> 02-phase-0-decision-log.md"]
    G0{"Phase 0 Gate<br/>All Ambiguities Resolved?"}
    S3["3. /saqifa-skills:design-db<br/>ERD, EF Core Entities, DTOs & Guarded Migrations<br/>-> 03-database-design.md"]
    S4["4. /saqifa-skills:design-workflow<br/>HB 11 Camunda 7 BPMN & Deploy Preview<br/>-> 04-workflow-design.md"]
    S5["5. /saqifa-skills:design-iam<br/>Keycloak Realm amana, Groups.cs & Auth Matrix<br/>-> 05-iam-design.md"]
    S6["6. /saqifa-skills:design-gis<br/>ArcGIS Live Layers, WKID 9357, DISTRICT_ID & Locks<br/>-> 06-gis-design.md"]
    S7["7. /saqifa-skills:plan-implementation<br/>Gated Full-Stack Delivery Plan & Test Strategy<br/>-> 07-implementation-plan.md"]
    S8["8. /saqifa-skills:verify-and-debug<br/>Live 5-MCP E2E Verification & Root-Cause Triage<br/>-> 08-verification-report.md"]
    S9["9. /saqifa-skills:handoff-and-guides<br/>Developer AGENTS.md + Runbook + Arabic User Guide<br/>-> 09-developer-handoff-and-runbook.md<br/>-> 10-user-guide-ar.md"]
    S10["10. /saqifa-skills:prepare-pr<br/>MBMU Diff Audit & Ready-to-Paste PR Description<br/>-> 11-pr-audit-and-description.md"]

    BA --> S1 --> S2 --> G0
    G0 -- "Open Questions -> Send Brief to BA / GIS / Security" --> S2
    G0 -- "Decisions Locked" --> S3
    S3 --> S4 --> S5 --> S6 --> S7 --> S8 --> S9 --> S10
```

---

## دليل المهارات العشر | Command Reference

| # | الأمر (Slash Command) | الوظيفة الأساسية | الـ MCPs المستخدمة | ملف المخرج (`.saqifa-work/<slug>/`) |
|---|---|---|---|---|
| 1 | `/saqifa-skills:start-service` | استلام ملفات الـ BA، اختيار الخدمة المرجعية، فحص اتصال الـ 5 MCPs، التأكد من الفرع | All 5 (Preflight) | `01-service-intake.md` |
| 2 | `/saqifa-skills:grill-srs` | مطابقة الـ SRS حياً مع DEV، استجواب صارم سؤالاً بسؤال بأسلوب `grill-me`، توليد خطاب استفسارات للـ BA/GIS/Security، وقفل سجل قرارات **Phase 0** | Camunda, Keycloak, ArcGIS, SQL | `02-ba-clarification-brief.md` + `02-phase-0-decision-log.md` |
| 3 | `/saqifa-skills:design-db` | رسم الـ ERD، تصميم كيانات EF Core والـ DTOs والهجرات المحمية (`Up` محمي + `Down` معلّق) مع فحص حي لـ SQL Server | SQL Server | `03-database-design.md` |
| 4 | `/saqifa-skills:design-workflow` | تحويل مسودة الـ Business إلى BPMN مطابق لقواعد **HB 11** (`${decision == 2}`, `DecisionStatusEnum`, `formKey="details"`) + معاينة النشر | Camunda, Keycloak | `04-workflow-design.md` |
| 5 | `/saqifa-skills:design-iam` | تصميم شجرة مجموعات Keycloak (`amana`)، ثوابت `Groups.cs`، ومصفوفة `[GroupAuthorize]` و `HasReadAccess`/`HasEditAccess` | Keycloak, Camunda | `05-iam-design.md` |
| 6 | `/saqifa-skills:design-gis` | التحقق الحي من كل طبقة وحقل و Domain في ArcGIS، فرض `WKID 9357` و `DISTRICT_ID` و `returnTrueCurves: false` وقفل القطع وتكامل Angular | ArcGIS / GIS | `06-gis-design.md` |
| 7 | `/saqifa-skills:plan-implementation` | دمج كل التصميمات السابقة في خطة تنفيذ مرحلية Full-Stack (DB → BusinessShared → API → Workflow/GIS/Jobs → Ocelot → Angular → Tests) | Optional read | `07-implementation-plan.md` |
| 8 | `/saqifa-skills:verify-and-debug` | تحقق حي وتتبع أي طلب (شاملاً قلب رقم الطلب RTL) عبر الأنظمة الخمسة وتحديد السبب الجذري بالأدلة | All 5 MCPs | `08-verification-report.md` |
| 9 | `/saqifa-skills:handoff-and-guides` | توليد دليل المطوّر (`AGENTS.md` + Runbook النشر) + **دليل مستخدم عربي احترافي** للموظفين | Camunda, Keycloak, ArcGIS | `09-developer-handoff-and-runbook.md` + `10-user-guide-ar.md` |
| 10 | `/saqifa-skills:prepare-pr` | تدقيق شامل لـ `git diff` ضد قواعد MBMU (الأمان، `ex.Message`، المعاملات، GIS، اكتمال الطبقات، الاختبارات) وتوليد وصف PR جاهز | Git diff | `11-pr-audit-and-description.md` |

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

### خطوات الربط السريع
1. راجع المتغيرات المطلوبة في [`.env.example`](.env.example) واضبطها في بيئتك المحلية (**لا ترفع أي كلمة مرور أو Token أبداً**).
2. اختر القالب المناسب وانسخه إلى جذر مشروعك باسم `.mcp.json`:
   - **مستخدمو npm / Node.js:** [`mcp-templates/.mcp.npm.json`](mcp-templates/.mcp.npm.json)
   - **مستخدمو .NET 10 / NuGet:** [`mcp-templates/.mcp.nuget.json`](mcp-templates/.mcp.nuget.json)
   - **مستخدمو Antigravity Plugin:** يُقرأ [`mcp_config.json`](mcp_config.json) تلقائياً عند تفعيل الإضافة.

---

## سيناريو عملي سريع | End-to-End Walkthrough

```text
1. تسلّم ملفات الـ BA في مجلد المشروع (مثلاً docs/services/MyNewService/srs.md)
2. افتح Claude Code أو Antigravity واكتب:
   /saqifa-skills:start-service
   "عندي خدمة جديدة اسمها MyNewService وده مسار الـ SRS والـ BPMN وطبقات الـ GIS..."

3. بعد ما يجهز ملف الاستلام، شغّل:
   /saqifa-skills:grill-srs
   -> الوكيل يفحص DEV حياً (ArcGIS + Camunda + Keycloak + SQL)
   -> يناقشك سؤال بسؤال لحد ما يغطي كل حالة غامضة
   -> يطلعلك ملف أسئلة جاهز تبعته للـ BA + يقفل Phase 0 Decision Log

4. كمّل السلسلة خطوة بخطوة:
   /saqifa-skills:design-db
   /saqifa-skills:design-workflow
   /saqifa-skills:design-iam
   /saqifa-skills:design-gis
   /saqifa-skills:plan-implementation

5. بعد تنفيذ المراحل على DEV:
   /saqifa-skills:verify-and-debug
   /saqifa-skills:handoff-and-guides
   /saqifa-skills:prepare-pr
```

---

## ضمانات الأمان والمعايير الهندسية | Safety & Guardrails

- **قراءة فقط افتراضياً (`MCP_MODE=read-only`):** خوادم SQL و ArcGIS و Elasticsearch لا تملك أي أدوات كتابة على الإطلاق.
- **حماية الكتابة بخطوتين (DEV فقط):** أي تعديل على Camunda أو Keycloak يتم دائماً عبر `preview` → مراجعة وموافقة صريحة من المطوّر → `execute`. يُحظر التنفيذ ضد Stage أو Production نهائياً.
- **عدم تسريب الأسرار:** لا تحتوي الحزمة على أي عناوين داخلية أو كلمات مرور أو Tokens، وتفحص مهارة `prepare-pr` الـ diff للتأكد من خلو الكود والسجلات من الأسرار و `base64` وتسريب `ex.Message`.
- **توافق كامل مع معايير MBMU / Saqifa:** راجع الملخص المرجعي في [`references/mbmu-standards-cheatsheet.md`](references/mbmu-standards-cheatsheet.md) (المعمارية الطبقية، قواعد البيانات، HB 11 BPMN، Keycloak `amana`، `WKID 9357` و `DISTRICT_ID`، `CreateExecutionStrategy()`، `[AutomaticRetry(Attempts = 0)]` على الـ Interface، وواجهة عربية RTL بدون محرك ترجمة).
- **عمل مرن بدون اتصال (Graceful Offline Fallback):** إذا كان أحد الـ MCPs غير متاح مؤقتاً، تسجّل المهارة ذلك بوضوح كـ `NOT CHECKED` وتكمل الفحص من الكود والأنظمة المتاحة دون افتراضات وهمية.

---

## هيكل المستودع | Repository Structure

```text
saqifa-skills/
├── .claude-plugin/
│   ├── marketplace.json               # Claude Code Plugin Marketplace manifest
│   └── plugin.json                    # Claude Code Plugin manifest
├── plugin.json                        # Antigravity Plugin manifest
├── mcp_config.json                    # Antigravity 5-MCP config (npx -y, ${ENV_VAR})
├── .env.example                       # Placeholder env vars for all 5 MCPs
├── .gitignore                         # Ignores .env, .mcp.json, .saqifa-work/
├── LICENSE                            # MIT License
├── mcp-templates/
│   ├── .mcp.npm.json                  # Ready-to-copy .mcp.json (npm / npx)
│   └── .mcp.nuget.json                # Ready-to-copy .mcp.json (NuGet / dnx)
├── references/
│   ├── mcp-tool-map.md                # Unified npm & NuGet 5-MCP tool mapping
│   └── mbmu-standards-cheatsheet.md   # Distilled MBMU / Saqifa engineering rules
├── scripts/
│   └── install-local.ps1              # Local installer (-Target claude|antigravity|repo|all)
├── skills/
│   ├── start-service/SKILL.md
│   ├── grill-srs/SKILL.md
│   ├── design-db/SKILL.md
│   ├── design-workflow/SKILL.md
│   ├── design-iam/SKILL.md
│   ├── design-gis/SKILL.md
│   ├── plan-implementation/SKILL.md
│   ├── verify-and-debug/SKILL.md
│   ├── handoff-and-guides/SKILL.md
│   └── prepare-pr/SKILL.md
└── README.md
```

---

## المساهمة وتطوير مهارة جديدة | Contributing

1. أنشئ مجلداً جديداً تحت `skills/<skill-name>/` باسم `kebab-case`.
2. أضف ملف `SKILL.md` يبدأ بـ YAML Frontmatter (`name` مطابق لاسم المجلد، و `description` واضح يحدّد متى تُستدعى المهارة).
3. تأكد أن المهارة:
   - تقرأ المدخلات من `.saqifa-work/<service-slug>/`
   - لا تحتوي على أي أسرار أو عناوين داخلية
   - تنتهي بقسم `## Next Skill Handoff` يربطها بسلسلة التسليم
4. أضف المهارة لجدول الأوامر في `README.md` وافتح Pull Request.
