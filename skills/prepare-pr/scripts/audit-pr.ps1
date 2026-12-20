<#
.SYNOPSIS
    Deterministic MBMU / Saqifa standards scanner for git diff (added lines) and working tree hygiene.

.DESCRIPTION
    Used by /saqifa-skills:prepare-pr to catch blocking MBMU engineering rule violations before a human reviewer
    sees the Pull Request. Scans added lines in git diff against a base ref (or unstaged/staged changes).

.PARAMETER BaseRef
    Optional git base branch/ref to diff against (e.g. 'origin/production', 'origin/StageNew', 'HEAD').
    When omitted, scans staged + unstaged working tree changes (and commits ahead of origin/production if clean).

.PARAMETER WorkDir
    Optional path to .saqifa-work/<service-slug>. When provided, enforces Source-of-Truth promotion rules
    from service-manifest.yaml (blocking PR if required tracked docs were not promoted).

.PARAMETER Json
    Output structured JSON instead of a formatted console report.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File .\skills\prepare-pr\scripts\audit-pr.ps1
    powershell -NoProfile -ExecutionPolicy Bypass -File .\skills\prepare-pr\scripts\audit-pr.ps1 -BaseRef origin/production -Json
#>
[CmdletBinding()]
param(
    [string]$BaseRef,
    [string]$WorkDir,
    [switch]$Json
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Invoke-Git {
    param([string[]]$GitArgs)
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $out = @(& git @GitArgs 2>$null)
        return [pscustomobject]@{ ExitCode = $LASTEXITCODE; Lines = $out }
    } finally {
        $ErrorActionPreference = $prev
    }
}

# Ensure we are inside a git repository
$rootRes = Invoke-Git @('rev-parse', '--show-toplevel')
$repoRoot = ($rootRes.Lines -join '').Trim()
if ($rootRes.ExitCode -ne 0 -or [string]::IsNullOrWhiteSpace($repoRoot)) {
    throw "Current directory is not inside a Git repository."
}

$branch = ((Invoke-Git @('branch', '--show-current')).Lines -join '').Trim()
$findings = New-Object System.Collections.Generic.List[object]

function Add-Finding {
    param(
        [ValidateSet('BLOCKING', 'ADVISORY')]
        [string]$Severity,
        [string]$Category,
        [string]$Location,
        [string]$Rule,
        [string]$Detail
    )
    $findings.Add([pscustomobject]@{
        severity = $Severity
        category = $Category
        location = $Location
        rule     = $Rule
        detail   = $Detail
    })
}

# 1. Branch naming check (HB 6)
$protectedBranches = @('production', 'main', 'master', 'StageNew', 'amro/work', 'amro/tests')
if ($protectedBranches -contains $branch) {
    Add-Finding -Severity 'BLOCKING' -Category 'Git Hygiene' -Location "branch:$branch" `
        -Rule 'HB 6 Branch Protection' -Detail "Do not work or open a feature PR directly from '$branch'. Use feature/<Service>/<WorkItemId>-<description>."
} elseif ($branch -and $branch -notmatch '^(feature|fix|hotfix|release)/.+') {
    Add-Finding -Severity 'ADVISORY' -Category 'Git Hygiene' -Location "branch:$branch" `
        -Rule 'HB 6 Branch Naming' -Detail "Branch '$branch' does not match recommended pattern feature/<Service>/<WorkItemId>-<description>."
}

# 2. Untracked / staged scratch or artifact files check
$statusLines = (Invoke-Git @('status', '--porcelain')).Lines
foreach ($line in $statusLines) {
    if ($line.Length -lt 4) { continue }
    $path = $line.Substring(3).Trim()
    if ($path -match '(^|[/\\])(\.saqifa-work|bin|obj|TestResults|temp)([/\\]|$)' -or ($path -match '\.env(\..+)?$' -and $path -notmatch '\.env\.example$')) {
        Add-Finding -Severity 'BLOCKING' -Category 'Git Hygiene' -Location $path `
            -Rule 'Rules Section 12 Workspace Hygiene / Secrets' -Detail "Scratch, build output, .saqifa-work, or .env file detected in git status. Keep out of PR."
    }
    if ($path -match '(^|[/\\])(ocelot\.json|SharedConfig[/\\])') {
        Add-Finding -Severity 'ADVISORY' -Category 'Approval Gate' -Location $path `
            -Rule 'HB 19 Rule 7 Human Approval Gate' -Detail "Modified restricted platform file '$path' -- confirm Platform Owner approval before merging."
    }
}

# 3. Build unified diff (added lines only, 0 context lines so line numbers map cleanly)
$diffLines = @()
if ($BaseRef) {
    $d = Invoke-Git @('diff', '--unified=0', "$BaseRef...HEAD")
    if ($d.ExitCode -ne 0) {
        $d = Invoke-Git @('diff', '--unified=0', $BaseRef)
    }
    $diffLines = $d.Lines
} else {
    $d = Invoke-Git @('diff', '--unified=0', 'HEAD')
    $diffLines = $d.Lines
    if ($diffLines.Count -eq 0) {
        $diffLines = (Invoke-Git @('diff', '--unified=0', '--cached')).Lines
    }
}

# Rules to scan on added code/config lines
$scanRules = @(
    @{ Severity = 'BLOCKING'; Category = 'Error Handling'; Rule = 'HB 7.6 No ex.Message Leak'; Pattern = '\b(SetErrorDetails|LoadErrorDetails|Generate_ErrorResponse)\s*\('; FileRegex = '\.cs$'; Detail = 'Forbidden Core helper that leaks ex.Message to clients.' },
    @{ Severity = 'BLOCKING'; Category = 'Error Handling'; Rule = 'HB 7.6 No ex.Message Leak'; Pattern = '(Message|ErrorMessage|Error)\s*=\s*.*ex\.Message'; FileRegex = '\.cs$'; Detail = 'Potential ex.Message assigned to API response; return a user-friendly Arabic message instead.' },
    @{ Severity = 'BLOCKING'; Category = 'Async'; Rule = 'HB 7.7 No Blocking Async'; Pattern = '\.(Result|Wait\(\)|GetAwaiter\(\)\.GetResult\(\))\b'; FileRegex = '\.cs$'; Detail = 'Blocking async call (.Result / .Wait / GetResult); use async/await.' },
    @{ Severity = 'BLOCKING'; Category = 'Database'; Rule = 'HB 10.2 No Startup Migrate'; Pattern = '\.Database\.Migrate(Async)?\s*\('; FileRegex = '\.cs$'; Detail = 'Database.Migrate() at startup is forbidden; apply EF migrations via deployment pipeline.' },
    @{ Severity = 'BLOCKING'; Category = 'Transactions'; Rule = 'HB 7.8 No TransactionScope'; Pattern = '\bnew\s+TransactionScope\b'; FileRegex = '\.cs$'; Detail = 'Use _context.Database.CreateExecutionStrategy() + explicit EF transaction instead of TransactionScope.' },
    @{ Severity = 'BLOCKING'; Category = 'GIS'; Rule = 'GIS District Contract'; Pattern = '\bDISTRICTCODE\b'; FileRegex = '\.(cs|ts|html|sql|json)$'; Detail = 'Never store or send DISTRICTCODE as district ID (not unique); use zero-padded DISTRICT_ID.' },
    @{ Severity = 'BLOCKING'; Category = 'GIS'; Rule = 'GIS TrueCurves Guard'; Pattern = 'returnTrueCurves\s*[:=]\s*true'; FileRegex = '\.(cs|ts)$'; Detail = 'returnTrueCurves must be false (NTS parser crashes on true-curve geometries).' },
    @{ Severity = 'BLOCKING'; Category = 'Security'; Rule = 'HB 13.1 No Hardcoded Secrets'; Pattern = '(?i)(Password|Pwd|ClientSecret|ApiKey|Bearer)\s*[:=]\s*[\x22\x27]?(?!\$\{|\<|your-|placeholder|example|dummy)[A-Za-z0-9_\-\.!@#\$%\^&\*]{8,}'; FileRegex = '\.(cs|ts|json|yml|yaml|config|xml)$'; Detail = 'Possible hardcoded credential/secret detected; supply via environment variables or secret store.' },
    @{ Severity = 'BLOCKING'; Category = 'Security'; Rule = 'Rules Section 5 No Internal IPs'; Pattern = '\b(10\.\d{1,3}\.\d{1,3}\.\d{1,3}|192\.168\.\d{1,3}\.\d{1,3}|172\.(1[6-9]|2\d|3[01])\.\d{1,3}\.\d{1,3})\b'; FileRegex = '\.(cs|ts|json|md|yml|yaml)$'; Detail = 'Private/internal IP literal detected; move host settings to runtime configuration and never commit IPs.' },
    @{ Severity = 'BLOCKING'; Category = 'Logging'; Rule = 'HB 17 No Base64 in Logs'; Pattern = '(?i)Log(Information|Debug|Warning|Error|Trace)\s*\([^)]*(Base64|FileContent|PdfBytes|ImageData)'; FileRegex = '\.cs$'; Detail = 'Possible base64/file payload logged; log size only: [base64, size: N chars].' },
    @{ Severity = 'BLOCKING'; Category = 'Frontend'; Rule = 'Web Delivery No Foreign Fonts'; Pattern = 'fonts\.(googleapis|gstatic)\.com'; FileRegex = '\.(html|css|scss|ts)$'; Detail = 'Do not load Google Fonts or foreign font CDNs; self-host TheSansArabPlain from local assets/fonts.' },
    @{ Severity = 'BLOCKING'; Category = 'Frontend'; Rule = 'HB 8.5 Arabic-Only No i18n Engine'; Pattern = '\bjhiTranslate\b|@ngx-translate/'; FileRegex = '\.(html|ts)$'; Detail = 'UI is Arabic-only RTL without a translation engine; write Arabic text directly in templates.' },
    @{ Severity = 'BLOCKING'; Category = 'Frontend'; Rule = 'Employee Portal No ngb-pagination'; Pattern = '<ngb-pagination\b'; FileRegex = 'Web[/\\]ClientApp[/\\].*\.html$'; Detail = 'Employee Portal lacks @angular/localize so ngb-pagination throws at runtime; use mat-paginator or custom pagination.' },
    @{ Severity = 'ADVISORY'; Category = 'HTTP Client'; Rule = 'HB 7 No Raw HttpClient'; Pattern = '\bnew\s+HttpClient\s*\('; FileRegex = '\.cs$'; Detail = 'Avoid new HttpClient(); inject IHttpClientFactory or Core adapter.' },
    @{ Severity = 'ADVISORY'; Category = 'Frontend'; Rule = 'Rules Section 4 Strict TypeScript'; Pattern = ':\s*any\b|\bas\s+any\b'; FileRegex = '\.ts$'; Detail = 'Avoid TypeScript any; specify explicit interfaces/types.' },
    @{ Severity = 'ADVISORY'; Category = 'Frontend'; Rule = 'HB 8.7 No Unsafe HTML Binding'; Pattern = '\[innerHTML\]|bypassSecurityTrust'; FileRegex = '\.(html|ts)$'; Detail = 'Avoid innerHTML or bypassSecurityTrust* with user-supplied data (XSS risk).' },
    @{ Severity = 'ADVISORY'; Category = 'Frontend'; Rule = 'Saqifa UI Avoid ng-deep'; Pattern = '::ng-deep\b'; FileRegex = '\.(css|scss)$'; Detail = 'Avoid deprecated ::ng-deep; use scoped SCSS classes or global Saqifa layout tokens.' },
    @{ Severity = 'ADVISORY'; Category = 'Frontend'; Rule = 'CitizenSPA Card-Body Height Trap'; Pattern = '\bcard-body\b'; FileRegex = 'CitizenSPA[/\\].*\.(html|css|scss)$'; Detail = 'CitizenSPA style-ar.css forces .card-body { height: 339px !important; } globally; use .white-container or scoped .card-box instead.' },
    @{ Severity = 'ADVISORY'; Category = 'BPMN'; Rule = 'HB 11 Forbidden BPMN Elements'; Pattern = '<(bpmn:)?(parallelGateway|inclusiveGateway|subProcess|boundaryEvent|timerEventDefinition|errorEventDefinition|intermediateThrowEvent)\b'; FileRegex = '\.bpmn$'; Detail = 'BPMN element forbidden under HB 11; verify allowed element set.' }
)

$currentFile = ''
$currentLine = 0
$newControllers = New-Object System.Collections.Generic.HashSet[string]
$controllersWithAuth = New-Object System.Collections.Generic.HashSet[string]

foreach ($raw in $diffLines) {
    if ($raw.StartsWith('+++ b/')) {
        $currentFile = $raw.Substring(6).Trim()
        continue
    }
    if ($raw -match '^@@ -\d+(?:,\d+)? \+(\d+)(?:,\d+)? @@') {
        $currentLine = [int]$Matches[1]
        continue
    }
    if ($raw.StartsWith('+') -and -not $raw.StartsWith('+++')) {
        $text = $raw.Substring(1)
        $loc = "${currentFile}:${currentLine}"

        # Track controllers for auth check
        if ($currentFile -match 'Controller\.cs$') {
            if ($text -match '\bclass\s+\w+Controller\b') { [void]$newControllers.Add($currentFile) }
            if ($text -match '\[(GroupAuthorize|UserAuthorize|Authorize)\b') { [void]$controllersWithAuth.Add($currentFile) }
        }

        # Skip pure comment lines in C#/TS for fewer false positives
        $trimmed = $text.Trim()
        $isComment = $trimmed.StartsWith('//') -or $trimmed.StartsWith('*')
        if (-not $isComment) {
            foreach ($r in $scanRules) {
                if ($currentFile -match $r.FileRegex -and $text -match $r.Pattern) {
                    Add-Finding -Severity $r.Severity -Category $r.Category -Location $loc -Rule $r.Rule -Detail $r.Detail
                }
            }
        }
        $currentLine++
    }
}

foreach ($ctrl in $newControllers) {
    if (-not $controllersWithAuth.Contains($ctrl)) {
        Add-Finding -Severity 'BLOCKING' -Category 'Authorization' -Location $ctrl `
            -Rule 'HB 13.1 Controller Authorization' -Detail "Controller added/modified without visible [GroupAuthorize] or [UserAuthorize] in diff; verify endpoint authorization."
    }
}

# 4. Optional Source-of-Truth Promotion Enforcement when -WorkDir is supplied
if (-not [string]::IsNullOrWhiteSpace($WorkDir)) {
    $manifestPath = Join-Path $WorkDir 'service-manifest.yaml'
    $repoBase = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)))
    $yamlModule = Join-Path (Join-Path (Join-Path $repoBase 'scripts') 'lib') 'YamlLite.psm1'
    if (-not (Test-Path -LiteralPath $manifestPath)) {
        Add-Finding -Severity 'BLOCKING' -Category 'Source of Truth' -Location $manifestPath `
            -Rule 'Promotion Rule' -Detail 'WorkDir was provided but service-manifest.yaml is missing.'
    } elseif (Test-Path -LiteralPath $yamlModule) {
        Import-Module $yamlModule -Force
        $mDoc = ConvertFrom-YamlLite -Content (Get-Content -Raw -LiteralPath $manifestPath)
        $promos = @($mDoc['promotions'])
        foreach ($p in $promos) {
            if ($null -eq $p) { continue }
            $pStatus = [string]$p['status']
            $target = [string]$p['targetPath']
            if ($pStatus -eq 'PENDING') {
                Add-Finding -Severity 'BLOCKING' -Category 'Source of Truth' -Location $target `
                    -Rule 'Promotion Rule' -Detail "Required tracked artifact from '$($p['sourceArtifact'])' is still PENDING promotion to '$target' (gate: $($p['gate']))."
            } elseif ($pStatus -eq 'PROMOTED') {
                $absTarget = Join-Path $repoRoot $target
                if (-not (Test-Path -LiteralPath $absTarget)) {
                    Add-Finding -Severity 'BLOCKING' -Category 'Source of Truth' -Location $target `
                        -Rule 'Promotion Rule' -Detail "Manifest marks '$target' as PROMOTED, but file does not exist in repository."
                }
            }
        }
    }
}

$blockingCount = @($findings | Where-Object { $_.severity -eq 'BLOCKING' }).Count
$advisoryCount = @($findings | Where-Object { $_.severity -eq 'ADVISORY' }).Count
$verdict = if ($blockingCount -eq 0) { 'READY_FOR_PR' } else { 'ACTION_REQUIRED' }

$result = [pscustomobject]@{
    repoRoot      = $repoRoot
    branch        = $branch
    baseRef       = if ($BaseRef) { $BaseRef } else { 'working-tree' }
    verdict       = $verdict
    blockingCount = $blockingCount
    advisoryCount = $advisoryCount
    findings      = $findings
}

if ($Json) {
    $result | ConvertTo-Json -Depth 5
} else {
    Write-Host "============================================================" -ForegroundColor Cyan
    Write-Host " MBMU / Saqifa PR Standards Audit" -ForegroundColor Cyan
    Write-Host " Branch : $branch" -ForegroundColor Cyan
    Write-Host " Verdict: $verdict (Blocking: $blockingCount | Advisory: $advisoryCount)" -ForegroundColor $(if ($blockingCount -eq 0) { 'Green' } else { 'Red' })
    Write-Host "============================================================" -ForegroundColor Cyan
    if ($findings.Count -eq 0) {
        Write-Host "[PASS] Zero automated findings detected in diff." -ForegroundColor Green
    } else {
        foreach ($f in $findings) {
            $color = if ($f.severity -eq 'BLOCKING') { 'Red' } else { 'Yellow' }
            Write-Host "[$($f.severity)] [$($f.category)] $($f.location) -- $($f.rule): $($f.detail)" -ForegroundColor $color
        }
    }
}

if ($blockingCount -gt 0) { exit 1 } else { exit 0 }
