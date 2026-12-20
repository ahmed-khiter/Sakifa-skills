<#
.SYNOPSIS
    Deterministic stage gate enforcer for the 12-step Saqifa Delivery Pipeline.
.DESCRIPTION
    Verifies before a stage starts that:
      1. service-manifest.yaml exists and passes schema validation.
      2. Environment safety hard stops (non-DEV or read-write outside DEV) have explicit recorded human confirmation.
      3. Every prerequisite stage artifact exists, is non-empty, and contains required sections.
      4. Phase 0 is LOCKED (with zero open blocking questions) before any design/plan/build stage runs.
      5. MCP version gates (Keycloak >= 21, Camunda >= 7.15, ArcGIS >= 10.6) are not VERSION_BLOCKED for stages that depend on them.
.PARAMETER WorkDir
    Path to .saqifa-work/<service-slug>.
.PARAMETER Stage
    Target stage about to start (grill-srs .. prepare-pr).
.PARAMETER Standalone
    Allow design-ui, verify-and-debug, or prepare-pr to run standalone outside a full greenfield pipeline.
.PARAMETER Json
    Output machine-readable JSON result.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$WorkDir,

    [Parameter(Mandatory = $true)]
    [ValidateSet(
        'grill-srs',
        'design-db',
        'design-workflow',
        'design-iam',
        'design-gis',
        'design-ui',
        'plan-implementation',
        'implement-phase',
        'verify-and-debug',
        'handoff-and-guides',
        'prepare-pr'
    )]
    [string]$Stage,

    [switch]$Standalone,
    [switch]$Json
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Import-Module (Join-Path (Join-Path $ScriptDir 'lib') 'YamlLite.psm1') -Force
$PsExe = if ($PSVersionTable.PSEdition -eq 'Core') { 'pwsh' } else { 'powershell' }

$reasons = New-Object System.Collections.Generic.List[string]

function Add-Block {
    param([string]$Msg)
    $reasons.Add($Msg)
}

function Require-Artifact {
    param(
        [string]$FileName,
        [string[]]$RequiredPatterns
    )
    $full = Join-Path $WorkDir $FileName
    if (-not (Test-Path -LiteralPath $full)) {
        Add-Block "Missing prerequisite artifact: $FileName"
        return
    }
    $content = Get-Content -Raw -LiteralPath $full
    if ([string]::IsNullOrWhiteSpace($content) -or $content.Trim().Length -lt 80) {
        Add-Block "Prerequisite artifact is empty or incomplete: $FileName"
        return
    }
    foreach ($pat in $RequiredPatterns) {
        if ($content -notmatch $pat) {
            Add-Block "Artifact '$FileName' is missing required section/pattern: $pat"
        }
    }
}

if ($Standalone -and ($Stage -eq 'design-ui' -or $Stage -eq 'verify-and-debug' -or $Stage -eq 'prepare-pr')) {
    $res = [pscustomobject]@{
        stage   = $Stage
        workDir = $WorkDir
        passed  = $true
        mode    = 'standalone'
        reasons = @()
    }
    if ($Json) { $res | ConvertTo-Json -Depth 4 }
    else { Write-Host "[OK] Gate passed (standalone mode) for stage: $Stage" -ForegroundColor Green }
    exit 0
}

$manifestPath = Join-Path $WorkDir 'service-manifest.yaml'
if (-not (Test-Path -LiteralPath $manifestPath)) {
    Add-Block "Missing required structured state file: service-manifest.yaml (run /saqifa-skills:start-service first)."
    $doc = $null
} else {
    # Validate manifest schema first
    $valScript = Join-Path $ScriptDir 'validate-manifest.ps1'
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $psArgs = if ($PSVersionTable.PSEdition -eq 'Core') { @('-NoProfile', '-File', $valScript, '-Path', $manifestPath, '-Json') } else { @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $valScript, '-Path', $manifestPath, '-Json') }
        $valOut = & $PsExe @psArgs 2>$null
        $valExit = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prev
    }
    if ($valExit -ne 0) {
        Add-Block "service-manifest.yaml failed schema validation. Fix manifest errors before starting '$Stage'."
    }
    try {
        $doc = ConvertFrom-YamlLite -Content (Get-Content -Raw -LiteralPath $manifestPath)
    } catch {
        Add-Block "Could not parse service-manifest.yaml: $($_.Exception.Message)"
        $doc = $null
    }
}

if ($null -ne $doc) {
    # 1. Environment safety hard stop (applies to every stage after start-service)
    $envS = $doc['environmentSafety']
    if ($null -ne $envS) {
        if (($envS['nonDevDetected'] -eq $true -or $envS['readWriteOutsideDev'] -eq $true) -and $envS['humanConfirmationRecorded'] -ne $true) {
            Add-Block "ENVIRONMENT SAFETY HARD STOP: Non-DEV environment or read-write mode outside DEV detected without recorded human confirmation in service-manifest.yaml."
        }
    }

    # 2. Prerequisite artifact chain & Phase 0 lock
    $phase0RequiredStages = @('design-db','design-workflow','design-iam','design-gis','design-ui','plan-implementation','implement-phase','verify-and-debug','handoff-and-guides','prepare-pr')

    # Always require 01-service-intake.md
    Require-Artifact -FileName '01-service-intake.md' -RequiredPatterns @('GMT\+3', '(?i)Preflight|MCP', '(?i)Checked vs Assumed')

    if ($phase0RequiredStages -contains $Stage) {
        Require-Artifact -FileName '02-phase-0-decision-log.md' -RequiredPatterns @('GMT\+3', '(?i)Decision', '(?i)Checked vs Assumed')
        $p0 = $doc['phase0']
        if ($null -eq $p0 -or [string]$p0['status'] -ne 'LOCKED') {
            Add-Block "PHASE 0 GATE BLOCKED: phase0.status must be 'LOCKED' in service-manifest.yaml before running '$Stage' (current: '$($p0['status'])')."
        }
        $openBlocking = @($doc['openQuestions'] | Where-Object { $null -ne $_ -and $_['blocking'] -eq $true -and [string]$_['status'] -eq 'OPEN' })
        if ($openBlocking.Count -gt 0) {
            $ids = ($openBlocking | ForEach-Object { $_['id'] }) -join ', '
            Add-Block "PHASE 0 GATE BLOCKED: $($openBlocking.Count) open blocking question(s) remain unresolved ($ids)."
        }
    }

    $pre = $doc['mcpPreflight']
    $cap = $doc['capabilities']

    switch ($Stage) {
        'design-workflow' {
            Require-Artifact -FileName '03-database-design.md' -RequiredPatterns @('GMT\+3', 'erDiagram', '(?i)Checked vs Assumed')
            if ($null -ne $pre -and $null -ne $pre['camunda']) {
                if ([string]$pre['camunda']['status'] -eq 'VERSION_BLOCKED' -or $pre['camunda']['versionGatePassed'] -eq $false) {
                    Add-Block "VERSION GATE BLOCKED: Camunda version '$($pre['camunda']['detectedVersion'])' is below minimum required '$($pre['camunda']['minRequiredVersion'])'."
                }
            }
        }
        'design-iam' {
            Require-Artifact -FileName '03-database-design.md' -RequiredPatterns @('erDiagram')
            Require-Artifact -FileName '04-workflow-design.md' -RequiredPatterns @('GMT\+3', '(?i)Decision', '(?i)Checked vs Assumed')
            if ($null -ne $pre -and $null -ne $pre['keycloak']) {
                if ([string]$pre['keycloak']['status'] -eq 'VERSION_BLOCKED' -or $pre['keycloak']['versionGatePassed'] -eq $false) {
                    Add-Block "VERSION GATE BLOCKED: Keycloak version '$($pre['keycloak']['detectedVersion'])' is below minimum required '$($pre['keycloak']['minRequiredVersion'])' (keycloak-iam-mcp requires 21+)."
                }
            }
        }
        'design-gis' {
            Require-Artifact -FileName '04-workflow-design.md' -RequiredPatterns @('(?i)Decision')
            Require-Artifact -FileName '05-iam-design.md' -RequiredPatterns @('GMT\+3', '(?i)Groups', '(?i)Checked vs Assumed')
            if ($null -ne $cap -and $cap['gis'] -eq $true -and $null -ne $pre -and $null -ne $pre['arcgis']) {
                if ([string]$pre['arcgis']['status'] -eq 'VERSION_BLOCKED' -or $pre['arcgis']['versionGatePassed'] -eq $false) {
                    Add-Block "VERSION GATE BLOCKED: ArcGIS version '$($pre['arcgis']['detectedVersion'])' is below minimum required '$($pre['arcgis']['minRequiredVersion'])'."
                }
            }
        }
        'design-ui' {
            Require-Artifact -FileName '04-workflow-design.md' -RequiredPatterns @('(?i)Decision')
            Require-Artifact -FileName '05-iam-design.md' -RequiredPatterns @('(?i)Groups')
            Require-Artifact -FileName '06-gis-design.md' -RequiredPatterns @('GMT\+3', '(?i)Checked vs Assumed')
        }
        'plan-implementation' {
            Require-Artifact -FileName '03-database-design.md' -RequiredPatterns @('erDiagram')
            Require-Artifact -FileName '04-workflow-design.md' -RequiredPatterns @('(?i)Decision')
            Require-Artifact -FileName '05-iam-design.md' -RequiredPatterns @('(?i)Groups')
            Require-Artifact -FileName '06-gis-design.md' -RequiredPatterns @('GMT\+3', '(?i)Checked vs Assumed')
            Require-Artifact -FileName '07-ui-design.md' -RequiredPatterns @('GMT\+3', '(?i)Saqifa|RTL|#007167', '(?i)Checked vs Assumed')
        }
        'implement-phase' {
            Require-Artifact -FileName '08-implementation-plan.md' -RequiredPatterns @('GMT\+3', '(?i)Phase 1', '(?i)Done When')
        }
        'verify-and-debug' {
            Require-Artifact -FileName '08-implementation-plan.md' -RequiredPatterns @('(?i)Phase 1')
        }
        'handoff-and-guides' {
            Require-Artifact -FileName '09-verification-report.md' -RequiredPatterns @('GMT\+3', '(?i)Verification', '(?i)Checked vs Assumed')
        }
        'prepare-pr' {
            Require-Artifact -FileName '10-developer-handoff-and-runbook.md' -RequiredPatterns @('GMT\+3', '(?i)AGENTS\.md|Runbook', '(?i)Checked vs Assumed')
            Require-Artifact -FileName '11-user-guide-ar.md' -RequiredPatterns @('GMT\+3')
        }
    }
}

$passed = ($reasons.Count -eq 0)
$output = [pscustomobject]@{
    stage   = $Stage
    workDir = $WorkDir
    passed  = $passed
    mode    = 'pipeline'
    reasons = $reasons.ToArray()
}

if ($Json) {
    $output | ConvertTo-Json -Depth 5
} else {
    if ($passed) {
        Write-Host "[PASS] Stage gate satisfied for '$Stage' ($WorkDir)." -ForegroundColor Green
    } else {
        Write-Host "[BLOCKED] Stage gate refused '$Stage' ($($reasons.Count) reason(s)):" -ForegroundColor Red
        foreach ($r in $reasons) { Write-Host "  - $r" -ForegroundColor Red }
    }
}

if (-not $passed) { exit 2 } else { exit 0 }
