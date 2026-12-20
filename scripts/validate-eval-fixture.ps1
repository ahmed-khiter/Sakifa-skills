<#
.SYNOPSIS
    Behavior & eval validator for the fixture service scenario in tests/fixtures/sample-service/.
.DESCRIPTION
    Verifies:
      1. All known fixture inputs exist (SRS excerpt, GIS layers, business BPMN draft).
      2. Structured state (service-manifest.yaml) and metrics (run-metrics.yaml) pass schema validators.
      3. Every stage artifact (01..12) exists, is complete, has GMT+3 timestamp, Checked vs Assumed section,
         and contains its mandatory stage sections/decisions.
      4. Positive gate eval: check-stage-gate.ps1 PASSES for all 11 gated stages in sequence (plus standalone design-ui).
      5. Negative gate evals (in isolated temporary copy inside tests/.tmp-eval-neg, deleted in finally):
         - Phase 0 DRAFT blocks design-db (exit 2)
         - Non-DEV without human confirmation blocks grill-srs (exit 2)
         - Keycloak VERSION_BLOCKED (< 21) blocks design-iam (exit 2)
         - Missing prerequisite artifact blocks design-workflow (exit 2)
         - Missing 07-ui-design.md blocks plan-implementation (exit 2)
#>
[CmdletBinding()]
param(
    [string]$FixtureDir
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $ScriptDir
if ([string]::IsNullOrWhiteSpace($FixtureDir)) {
    $FixtureDir = Join-Path (Join-Path (Join-Path $RepoRoot 'tests') 'fixtures') 'sample-service'
}

$InputsDir = Join-Path $FixtureDir 'inputs'
$WorkDir = Join-Path $FixtureDir 'expected-work'

$ValidateManifest = Join-Path $ScriptDir 'validate-manifest.ps1'
$ValidateMetrics = Join-Path $ScriptDir 'validate-metrics.ps1'
$CheckGate = Join-Path $ScriptDir 'check-stage-gate.ps1'
$PsExe = if ($PSVersionTable.PSEdition -eq 'Core') { 'pwsh' } else { 'powershell' }

function Invoke-PsScript {
    param([string]$Script, [string[]]$ScriptArgs)
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $baseArgs = if ($PSVersionTable.PSEdition -eq 'Core') { @('-NoProfile', '-File', $Script) } else { @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Script) }
        $out = & $PsExe @baseArgs @ScriptArgs 2>&1
        return [pscustomobject]@{ ExitCode = $LASTEXITCODE; Output = ($out -join "`n") }
    } finally {
        $ErrorActionPreference = $prev
    }
}

Write-Host "=== 1. Verify fixture inputs ===" -ForegroundColor Cyan
foreach ($inp in @('srs-excerpt.md','gis-layers.md','business-draft.bpmn')) {
    $p = Join-Path $InputsDir $inp
    if (-not (Test-Path -LiteralPath $p)) { throw "Missing fixture input: $p" }
    if ((Get-Content -Raw -LiteralPath $p).Trim().Length -lt 100) { throw "Fixture input too short: $p" }
    Write-Host "[OK] Input: $inp" -ForegroundColor Green
}

Write-Host "=== 2. Validate structured manifest & metrics ===" -ForegroundColor Cyan
$mRes = Invoke-PsScript -Script $ValidateManifest -ScriptArgs @('-Path', (Join-Path $WorkDir 'service-manifest.yaml'))
if ($mRes.ExitCode -ne 0) { throw "Fixture manifest validation failed:`n$($mRes.Output)" }
Write-Host "[OK] service-manifest.yaml schema valid" -ForegroundColor Green

$metRes = Invoke-PsScript -Script $ValidateMetrics -ScriptArgs @('-Path', (Join-Path $WorkDir 'run-metrics.yaml'))
if ($metRes.ExitCode -ne 0) { throw "Fixture metrics validation failed:`n$($metRes.Output)" }
Write-Host "[OK] run-metrics.yaml schema valid" -ForegroundColor Green

Write-Host "=== 3. Verify all stage artifacts and required sections ===" -ForegroundColor Cyan
$stageSpecs = @(
    @{ File = '01-service-intake.md'; Patterns = @('GMT\+3', '(?i)Preflight', '(?i)Checked vs Assumed', '(?i)Version|Safety') },
    @{ File = '02-ba-clarification-brief.md'; Patterns = @('GMT\+3', 'Q-001', '(?i)Checked vs Assumed') },
    @{ File = '02-phase-0-decision-log.md'; Patterns = @('GMT\+3', 'LOCKED', 'D-001', '(?i)Checked vs Assumed') },
    @{ File = '03-database-design.md'; Patterns = @('GMT\+3', 'erDiagram', 'IsDeleted', 'CreateExecutionStrategy', '(?i)Checked vs Assumed') },
    @{ File = '04-workflow-design.md'; Patterns = @('GMT\+3', 'flowchart LR', '\$\{decision == 2\}', 'DecisionStatusEnum', '(?i)Checked vs Assumed') },
    @{ File = '05-iam-design.md'; Patterns = @('GMT\+3', 'flowchart TD', 'Groups\.cs', 'GroupAuthorize', '(?i)Checked vs Assumed') },
    @{ File = '06-gis-design.md'; Patterns = @('GMT\+3', 'DISTRICT_ID', 'returnTrueCurves', 'GISServicesConfig', '(?i)Checked vs Assumed') },
    @{ File = '07-ui-design.md'; Patterns = @('GMT\+3', '#007167', 'TheSansArabPlain', 'ux2025', 'CitizenSPA', '(?i)Checked vs Assumed') },
    @{ File = '08-implementation-plan.md'; Patterns = @('GMT\+3', '(?i)Phase 1', '(?i)Done When', '(?i)Checked vs Assumed') },
    @{ File = '09-verification-report.md'; Patterns = @('GMT\+3', '(?i)Verification', '(?i)Camunda', '(?i)Checked vs Assumed') },
    @{ File = '10-developer-handoff-and-runbook.md'; Patterns = @('GMT\+3', 'AGENTS\.md', '(?i)Runbook|Deployment', '(?i)Checked vs Assumed') },
    @{ File = '11-user-guide-ar.md'; Patterns = @('GMT\+3', 'flowchart TD', '(?i)Checked vs Assumed') },
    @{ File = '12-pr-audit-and-description.md'; Patterns = @('GMT\+3', 'READY_FOR_PR|READY FOR PR', 'audit-pr\.ps1', '(?i)Checked vs Assumed') }
)

foreach ($spec in $stageSpecs) {
    $fp = Join-Path $WorkDir $spec.File
    if (-not (Test-Path -LiteralPath $fp)) { throw "Missing expected stage artifact: $($spec.File)" }
    $raw = Get-Content -Raw -LiteralPath $fp
    if ($raw.Trim().Length -lt 250) { throw "Artifact '$($spec.File)' is unexpectedly short (< 250 chars)." }
    foreach ($pat in $spec.Patterns) {
        if ($raw -notmatch $pat) {
            throw "Artifact '$($spec.File)' failed required section/pattern check: $pat"
        }
    }
    Write-Host "[OK] Artifact complete: $($spec.File)" -ForegroundColor Green
}

Write-Host "=== 4. Positive stage gate checks (all 11 gated stages + standalone design-ui) ===" -ForegroundColor Cyan
$gatedStages = @('grill-srs','design-db','design-workflow','design-iam','design-gis','design-ui','plan-implementation','implement-phase','verify-and-debug','handoff-and-guides','prepare-pr')
foreach ($st in $gatedStages) {
    $gRes = Invoke-PsScript -Script $CheckGate -ScriptArgs @('-WorkDir', $WorkDir, '-Stage', $st, '-Json')
    if ($gRes.ExitCode -ne 0) {
        throw "Positive gate check FAILED for stage '$st':`n$($gRes.Output)"
    }
    Write-Host "[PASS] Stage gate allowed: $st" -ForegroundColor Green
}
$gStandaloneUi = Invoke-PsScript -Script $CheckGate -ScriptArgs @('-WorkDir', $WorkDir, '-Stage', 'design-ui', '-Standalone', '-Json')
if ($gStandaloneUi.ExitCode -ne 0) {
    throw "Positive standalone gate check FAILED for design-ui:`n$($gStandaloneUi.Output)"
}
Write-Host "[PASS] Stage gate allowed (standalone): design-ui" -ForegroundColor Green

Write-Host "=== 5. Negative stage gate checks (deterministic blocking) ===" -ForegroundColor Cyan
$TmpNeg = Join-Path (Join-Path $RepoRoot 'tests') '.tmp-eval-neg'
if (Test-Path -LiteralPath $TmpNeg) { Remove-Item -LiteralPath $TmpNeg -Recurse -Force }
try {
    # Helper to clone expected-work cleanly
    function New-NegCopy {
        param([string]$Sub)
        $dest = Join-Path $TmpNeg $Sub
        New-Item -ItemType Directory -Path $dest -Force | Out-Null
        Copy-Item -Path (Join-Path $WorkDir '*') -Destination $dest -Recurse -Force
        return $dest
    }

    # Neg 1: Phase 0 DRAFT blocks design-db
    $n1 = New-NegCopy 'neg-phase0-draft'
    $m1 = Join-Path $n1 'service-manifest.yaml'
    $t1 = (Get-Content -Raw -LiteralPath $m1) -replace 'status: "LOCKED"', 'status: "DRAFT"'
    [System.IO.File]::WriteAllText($m1, $t1, (New-Object System.Text.UTF8Encoding($false)))
    $r1 = Invoke-PsScript -Script $CheckGate -ScriptArgs @('-WorkDir', $n1, '-Stage', 'design-db', '-Json')
    if ($r1.ExitCode -ne 2) { throw "Negative test 1 FAILED: DRAFT Phase 0 did not block design-db (exit $($r1.ExitCode))." }
    Write-Host "[PASS] Neg 1/8: DRAFT Phase 0 deterministically blocked design-db." -ForegroundColor Green

    # Neg 2: Non-DEV without confirmation blocks grill-srs
    $n2 = New-NegCopy 'neg-nondev'
    $m2 = Join-Path $n2 'service-manifest.yaml'
    $t2 = (Get-Content -Raw -LiteralPath $m2) `
        -replace 'nonDevDetected: false', 'nonDevDetected: true' `
        -replace 'humanConfirmationRequired: false', 'humanConfirmationRequired: true'
    [System.IO.File]::WriteAllText($m2, $t2, (New-Object System.Text.UTF8Encoding($false)))
    $r2 = Invoke-PsScript -Script $CheckGate -ScriptArgs @('-WorkDir', $n2, '-Stage', 'grill-srs', '-Json')
    if ($r2.ExitCode -ne 2) { throw "Negative test 2 FAILED: Unconfirmed non-DEV did not block grill-srs (exit $($r2.ExitCode))." }
    Write-Host "[PASS] Neg 2/8: Unconfirmed non-DEV environment deterministically blocked grill-srs." -ForegroundColor Green

    # Neg 3: Keycloak VERSION_BLOCKED (< 21) blocks design-iam
    $n3 = New-NegCopy 'neg-kc-version'
    $m3 = Join-Path $n3 'service-manifest.yaml'
    $t3 = [regex]::Replace((Get-Content -Raw -LiteralPath $m3), '(keycloak:\r?\n\s+status:\s+)"OK"(\r?\n(?:.*\r?\n){0,5}?\s+versionGatePassed:\s+)true', '$1"VERSION_BLOCKED"$2false')
    [System.IO.File]::WriteAllText($m3, $t3, (New-Object System.Text.UTF8Encoding($false)))
    $r3 = Invoke-PsScript -Script $CheckGate -ScriptArgs @('-WorkDir', $n3, '-Stage', 'design-iam', '-Json')
    if ($r3.ExitCode -ne 2) { throw "Negative test 3 FAILED: Keycloak VERSION_BLOCKED did not block design-iam (exit $($r3.ExitCode))." }
    Write-Host "[PASS] Neg 3/8: Keycloak version < 21 deterministically blocked design-iam." -ForegroundColor Green

    # Neg 4: Missing prerequisite artifact blocks design-workflow
    $n4 = New-NegCopy 'neg-missing-db'
    Remove-Item -LiteralPath (Join-Path $n4 '03-database-design.md') -Force
    $r4 = Invoke-PsScript -Script $CheckGate -ScriptArgs @('-WorkDir', $n4, '-Stage', 'design-workflow', '-Json')
    if ($r4.ExitCode -ne 2) { throw "Negative test 4 FAILED: Missing 03-database-design.md did not block design-workflow (exit $($r4.ExitCode))." }
    Write-Host "[PASS] Neg 4/8: Missing prerequisite artifact deterministically blocked design-workflow." -ForegroundColor Green

    # Neg 5: Camunda VERSION_BLOCKED blocks design-workflow
    $n5 = New-NegCopy 'neg-camunda-version'
    $m5 = Join-Path $n5 'service-manifest.yaml'
    $t5 = [regex]::Replace((Get-Content -Raw -LiteralPath $m5), '(camunda:\r?\n\s+status:\s+)"OK"(\r?\n(?:.*\r?\n){0,5}?\s+versionGatePassed:\s+)true', '$1"VERSION_BLOCKED"$2false')
    [System.IO.File]::WriteAllText($m5, $t5, (New-Object System.Text.UTF8Encoding($false)))
    $r5 = Invoke-PsScript -Script $CheckGate -ScriptArgs @('-WorkDir', $n5, '-Stage', 'design-workflow', '-Json')
    if ($r5.ExitCode -ne 2) { throw "Negative test 5 FAILED: Camunda VERSION_BLOCKED did not block design-workflow (exit $($r5.ExitCode))." }
    Write-Host "[PASS] Neg 5/8: Camunda VERSION_BLOCKED deterministically blocked design-workflow." -ForegroundColor Green

    # Neg 6: ArcGIS VERSION_BLOCKED blocks design-gis
    $n6 = New-NegCopy 'neg-arcgis-version'
    $m6 = Join-Path $n6 'service-manifest.yaml'
    $t6 = [regex]::Replace((Get-Content -Raw -LiteralPath $m6), '(arcgis:\r?\n\s+status:\s+)"OK"(\r?\n(?:.*\r?\n){0,5}?\s+versionGatePassed:\s+)true', '$1"VERSION_BLOCKED"$2false')
    [System.IO.File]::WriteAllText($m6, $t6, (New-Object System.Text.UTF8Encoding($false)))
    $r6 = Invoke-PsScript -Script $CheckGate -ScriptArgs @('-WorkDir', $n6, '-Stage', 'design-gis', '-Json')
    if ($r6.ExitCode -ne 2) { throw "Negative test 6 FAILED: ArcGIS VERSION_BLOCKED did not block design-gis (exit $($r6.ExitCode))." }
    Write-Host "[PASS] Neg 6/8: ArcGIS VERSION_BLOCKED deterministically blocked design-gis." -ForegroundColor Green

    # Neg 7: Duplicate openQuestions id fails validate-manifest.ps1
    $n7 = New-NegCopy 'neg-dup-question'
    $m7 = Join-Path $n7 'service-manifest.yaml'
    $t7 = (Get-Content -Raw -LiteralPath $m7) -replace 'id: "Q-002"', 'id: "Q-001"'
    [System.IO.File]::WriteAllText($m7, $t7, (New-Object System.Text.UTF8Encoding($false)))
    $r7 = Invoke-PsScript -Script $ValidateManifest -ScriptArgs @('-Path', $m7, '-Json')
    if ($r7.ExitCode -eq 0) { throw "Negative test 7 FAILED: Duplicate Q-001 id was not rejected by validate-manifest.ps1." }
    Write-Host "[PASS] Neg 7/8: Duplicate question ID (Q-001) deterministically rejected by validate-manifest.ps1." -ForegroundColor Green

    # Neg 8: Missing 07-ui-design.md blocks plan-implementation
    $n8 = New-NegCopy 'neg-missing-ui'
    Remove-Item -LiteralPath (Join-Path $n8 '07-ui-design.md') -Force
    $r8 = Invoke-PsScript -Script $CheckGate -ScriptArgs @('-WorkDir', $n8, '-Stage', 'plan-implementation', '-Json')
    if ($r8.ExitCode -ne 2) { throw "Negative test 8 FAILED: Missing 07-ui-design.md did not block plan-implementation (exit $($r8.ExitCode))." }
    Write-Host "[PASS] Neg 8/8: Missing 07-ui-design.md deterministically blocked plan-implementation." -ForegroundColor Green
} finally {
    if (Test-Path -LiteralPath $TmpNeg) { Remove-Item -LiteralPath $TmpNeg -Recurse -Force }
}

Write-Host "`nAll behavior & stage-gate evals passed!" -ForegroundColor Green
