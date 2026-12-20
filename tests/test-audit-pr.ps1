<#
.SYNOPSIS
    Deterministic test suite for skills/prepare-pr/scripts/audit-pr.ps1.
.DESCRIPTION
    Creates an isolated temporary git repository inside tests/.tmp-audit-test (cleaned up in finally)
    and verifies:
      1. Clean feature branch diff -> PASS (exit 0, READY_FOR_PR, 0 blocking).
      2. Seeded violations diff (13 blocking patterns including Saqifa UI rules) -> FAIL (exit 1, ACTION_REQUIRED, all rules caught).
      3. Protected branch (main) -> FAIL (HB 6 Branch Protection).
      4. Pending promotion via -WorkDir -> FAIL (Source of Truth Promotion Rule).
#>
[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$TestDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $TestDir
$AuditScript = Join-Path (Join-Path (Join-Path (Join-Path $RepoRoot 'skills') 'prepare-pr') 'scripts') 'audit-pr.ps1'
$TmpRepo = Join-Path $TestDir '.tmp-audit-test'
$PsExe = if ($PSVersionTable.PSEdition -eq 'Core') { 'pwsh' } else { 'powershell' }

function Invoke-GitQuiet {
    param([string[]]$GitArgs)
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $out = & git @GitArgs 2>&1
        if ($LASTEXITCODE -ne 0) { throw "git $($GitArgs -join ' ') failed: $($out -join ' ')" }
    } finally {
        $ErrorActionPreference = $prev
    }
}

function Run-AuditJson {
    param([string[]]$ExtraArgs)
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $baseArgs = if ($PSVersionTable.PSEdition -eq 'Core') { @('-NoProfile', '-File', $AuditScript) } else { @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $AuditScript) }
        $raw = & $PsExe @baseArgs @ExtraArgs -Json 2>$null
        $code = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prev
    }
    $parsed = ($raw -join "`n") | ConvertFrom-Json
    return [pscustomobject]@{ ExitCode = $code; Result = $parsed }
}

if (Test-Path -LiteralPath $TmpRepo) { Remove-Item -LiteralPath $TmpRepo -Recurse -Force }
New-Item -ItemType Directory -Path $TmpRepo -Force | Out-Null

Push-Location $TmpRepo
try {
    Invoke-GitQuiet @('init', '-b', 'main')
    Invoke-GitQuiet @('config', 'user.name', 'Test Runner')
    Invoke-GitQuiet @('config', 'user.email', 'test@example.invalid')

    Set-Content -Path 'README.md' -Value '# Fixture Repo' -Encoding ASCII
    Invoke-GitQuiet @('add', 'README.md')
    Invoke-GitQuiet @('commit', '-m', 'chore: base commit')

    # --- TEST 3: Protected branch check on main ---
    $tMain = Run-AuditJson -ExtraArgs @()
    if ($tMain.ExitCode -eq 0 -or $tMain.Result.verdict -ne 'ACTION_REQUIRED') {
        throw "Test 3 FAILED: expected ACTION_REQUIRED on branch 'main'."
    }
    $hasBranchRule = @($tMain.Result.findings | Where-Object { $_.rule -eq 'HB 6 Branch Protection' }).Count -gt 0
    if (-not $hasBranchRule) { throw "Test 3 FAILED: missing HB 6 Branch Protection finding." }
    Write-Host "[PASS] Test 1/4: Protected branch (main) blocked cleanly." -ForegroundColor Green

    # --- TEST 1: Clean feature branch diff ---
    Invoke-GitQuiet @('checkout', '-b', 'feature/PermitRenewal/1042-clean-diff')
    New-Item -ItemType Directory -Path 'src/Services/PermitRenewal/Controllers' -Force | Out-Null
    $cleanCtrl = @'
using Microsoft.AspNetCore.Mvc;
namespace PermitRenewal.Controllers;

[ApiController]
[GroupAuthorize(Groups.PermitRenewal.Reviewer)]
public class PermitController : ControllerBase
{
    public async Task<IActionResult> GetAsync(CancellationToken ct)
    {
        await Task.CompletedTask;
        return Ok();
    }
}
'@
    Set-Content -Path 'src/Services/PermitRenewal/Controllers/PermitController.cs' -Value $cleanCtrl -Encoding ASCII
    Invoke-GitQuiet @('add', 'src/Services/PermitRenewal/Controllers/PermitController.cs')
    Invoke-GitQuiet @('commit', '-m', 'feat(PermitRenewal): add clean controller')

    $tClean = Run-AuditJson -ExtraArgs @('-BaseRef', 'main')
    if ($tClean.ExitCode -ne 0 -or $tClean.Result.verdict -ne 'READY_FOR_PR' -or $tClean.Result.blockingCount -ne 0) {
        throw "Test 1 FAILED: clean feature diff should pass. Got exit=$($tClean.ExitCode), findings=$($tClean.Result.findings | ConvertTo-Json -Compress)"
    }
    Write-Host "[PASS] Test 2/4: Clean feature branch diff passed (0 blocking)." -ForegroundColor Green

    # --- TEST 2: Seeded violations diff ---
    Invoke-GitQuiet @('checkout', 'main')
    Invoke-GitQuiet @('checkout', '-b', 'feature/PermitRenewal/1043-seeded-violations')
    New-Item -ItemType Directory -Path 'src/Services/PermitRenewal/Controllers' -Force | Out-Null
    $badCtrl = @'
using System.Transactions;
using Microsoft.AspNetCore.Mvc;
namespace PermitRenewal.Controllers;

[ApiController]
public class LeakyController : ControllerBase
{
    public void BadMethod(Exception ex, dynamic db, dynamic logger, string pdfBytes)
    {
        var resp = SetErrorDetails(ex);
        var msg = new { Message = ex.Message };
        var r = Task.FromResult(1).Result;
        db.Database.Migrate();
        using var scope = new TransactionScope();
        var dist = "DISTRICTCODE";
        var tc = new { returnTrueCurves = true };
        var pwd = "Password=SuperSecretValue1234";
        var ip = "10.24.18.99";
        logger.LogInformation("pdf {PdfBytes}", pdfBytes);
    }
}
'@
    Set-Content -Path 'src/Services/PermitRenewal/Controllers/LeakyController.cs' -Value $badCtrl -Encoding ASCII
    New-Item -ItemType Directory -Path 'src/Web/ClientApp/src/app/workflow/permit' -Force | Out-Null
    $badEmpHtml = @'
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Cairo">
<span jhiTranslate="app.title">Title</span>
<ngb-pagination [collectionSize]="50" [(page)]="page"></ngb-pagination>
'@
    Set-Content -Path 'src/Web/ClientApp/src/app/workflow/permit/list.component.html' -Value $badEmpHtml -Encoding ASCII
    New-Item -ItemType Directory -Path 'src/CitizenSPA/ClientApp/src/app/workflow-services/permit' -Force | Out-Null
    Set-Content -Path 'src/CitizenSPA/ClientApp/src/app/workflow-services/permit/apply.component.html' -Value '<div class="card"><div class="card-body">Form</div></div>' -Encoding ASCII
    Invoke-GitQuiet @('add', 'src/Services/PermitRenewal/Controllers/LeakyController.cs', 'src/Web/ClientApp/src/app/workflow/permit/list.component.html', 'src/CitizenSPA/ClientApp/src/app/workflow-services/permit/apply.component.html')
    Invoke-GitQuiet @('commit', '-m', 'test: seeded violations')

    $tBad = Run-AuditJson -ExtraArgs @('-BaseRef', 'main')
    if ($tBad.ExitCode -eq 0 -or $tBad.Result.verdict -ne 'ACTION_REQUIRED') {
        throw "Test 2 FAILED: seeded violations should fail with ACTION_REQUIRED."
    }

    $expectedRules = @(
        'HB 7.6 No ex.Message Leak',
        'HB 7.7 No Blocking Async',
        'HB 10.2 No Startup Migrate',
        'HB 7.8 No TransactionScope',
        'GIS District Contract',
        'GIS TrueCurves Guard',
        'HB 13.1 No Hardcoded Secrets',
        'Rules Section 5 No Internal IPs',
        'HB 17 No Base64 in Logs',
        'HB 13.1 Controller Authorization',
        'Web Delivery No Foreign Fonts',
        'HB 8.5 Arabic-Only No i18n Engine',
        'Employee Portal No ngb-pagination',
        'CitizenSPA Card-Body Height Trap'
    )
    $caughtRules = @($tBad.Result.findings | ForEach-Object { $_.rule } | Select-Object -Unique)
    foreach ($er in $expectedRules) {
        if ($caughtRules -notcontains $er) {
            throw "Test 2 FAILED: seeded violation rule NOT caught: $er"
        }
    }
    Write-Host "[PASS] Test 3/4: All $($expectedRules.Count) seeded violation rules caught ($($tBad.Result.blockingCount) blocking findings)." -ForegroundColor Green

    # --- TEST 4: Promotion enforcement via -WorkDir ---
    Invoke-GitQuiet @('checkout', 'feature/PermitRenewal/1042-clean-diff')
    $workDir = Join-Path $TmpRepo 'work-outside-git'
    New-Item -ItemType Directory -Path $workDir -Force | Out-Null
    $promoManifest = @'
schemaVersion: "1.0"
service:
  name: "PermitRenewal"
  slug: "permit-renewal"
  arabicName: null
  processDefinitionKey: null
  serviceId: null
  gatewayPrefix: null
  port: null
  workItemId: "1042"
  referenceSibling: null
  branch: "feature/PermitRenewal/1042-clean-diff"
  mode: "new-service"
environmentSafety:
  targetEnvironment: "dev"
  nonDevDetected: false
  readWriteOutsideDev: false
  humanConfirmationRequired: false
  humanConfirmationRecorded: false
  confirmedBy: null
  confirmedAt: null
mcpPreflight:
  camunda:
    status: "NOT_CHECKED"
  keycloak:
    status: "NOT_CHECKED"
  arcgis:
    status: "NOT_CHECKED"
  sql:
    status: "NOT_CHECKED"
  elasticsearch:
    status: "NOT_CHECKED"
capabilities:
  workflow: true
  identity: true
  gis: false
  data: true
  integrations: false
  reports: false
  jobs: false
phase0:
  status: "LOCKED"
  lockedAt: "2026-12-19 10:00 GMT+3"
  approvedBy: "Product Owner"
openQuestions: []
lockedDecisions: []
stages: {}
promotions:
  - sourceArtifact: "09-developer-handoff-and-runbook.md"
    targetPath: "docs/services/PermitRenewal/AGENTS.md"
    gate: "handoff-and-guides"
    approvedBy: null
    promotedAt: null
    status: "PENDING"
'@
    Set-Content -Path (Join-Path $workDir 'service-manifest.yaml') -Value $promoManifest -Encoding ASCII
    $tPromo = Run-AuditJson -ExtraArgs @('-BaseRef', 'main', '-WorkDir', $workDir)
    if ($tPromo.ExitCode -eq 0 -or @($tPromo.Result.findings | Where-Object { $_.category -eq 'Source of Truth' }).Count -eq 0) {
        throw "Test 4 FAILED: PENDING promotion should block PR."
    }
    Write-Host "[PASS] Test 4/4: Pending Source-of-Truth promotion blocked PR cleanly." -ForegroundColor Green

    Write-Host "`nAll 4 audit-pr.ps1 tests passed!" -ForegroundColor Green
} finally {
    Pop-Location
    if (Test-Path -LiteralPath $TmpRepo) { Remove-Item -LiteralPath $TmpRepo -Recurse -Force }
}
