<#
.SYNOPSIS
    Validates a run-metrics.yaml file against schemas/run-metrics.schema.json rules.
.PARAMETER Path
    Path to run-metrics.yaml.
.PARAMETER Json
    Output validation result as JSON.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Path,

    [switch]$Json
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Import-Module (Join-Path (Join-Path $ScriptDir 'lib') 'YamlLite.psm1') -Force

$errors = New-Object System.Collections.Generic.List[string]
function Add-Err { param([string]$Msg) $errors.Add($Msg) }

function Check-NonNegInt {
    param([object]$Val, [string]$Field)
    if ($null -eq $Val -or ($Val -isnot [int64] -and $Val -isnot [int]) -or [int64]$Val -lt 0) {
        Add-Err "$Field must be a non-negative integer, got '$Val'."
    }
}

if (-not (Test-Path -LiteralPath $Path)) {
    Add-Err "Metrics file not found: $Path"
} else {
    try {
        $doc = ConvertFrom-YamlLite -Content (Get-Content -Raw -LiteralPath $Path)
    } catch {
        Add-Err "YAML parse error: $($_.Exception.Message)"
        $doc = $null
    }

    if ($null -ne $doc) {
        foreach ($k in @('schemaVersion','serviceSlug','startedAt','completedAt','stages','questions','prAudit')) {
            if (-not $doc.Contains($k)) { Add-Err "Missing required key: $k" }
        }
        if ($errors.Count -eq 0) {
            if ([string]$doc['schemaVersion'] -ne '1.0') { Add-Err "schemaVersion must be '1.0'." }
            if ([string]$doc['serviceSlug'] -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') { Add-Err "Invalid serviceSlug '$($doc['serviceSlug'])'." }

            foreach ($s in @($doc['stages'])) {
                if ($null -eq $s) { continue }
                foreach ($sk in @('stage','startedAt','finishedAt','durationMinutes','reRunCount','gateFailures')) {
                    if (-not $s.Contains($sk)) { Add-Err "stages[] missing key '$sk'." }
                }
                if ($s.Contains('reRunCount')) { Check-NonNegInt -Val $s['reRunCount'] -Field "stages[$($s['stage'])].reRunCount" }
                if ($s.Contains('gateFailures')) { Check-NonNegInt -Val $s['gateFailures'] -Field "stages[$($s['stage'])].gateFailures" }
                if ($s.Contains('durationMinutes') -and $null -ne $s['durationMinutes'] -and [double]$s['durationMinutes'] -lt 0) {
                    Add-Err "stages[$($s['stage'])].durationMinutes cannot be negative."
                }
            }

            $q = $doc['questions']
            Check-NonNegInt -Val $q['openedTotal'] -Field 'questions.openedTotal'
            Check-NonNegInt -Val $q['closedTotal'] -Field 'questions.closedTotal'
            if ($null -ne $q['openedTotal'] -and $null -ne $q['closedTotal'] -and [int64]$q['closedTotal'] -gt [int64]$q['openedTotal']) {
                Add-Err 'questions.closedTotal cannot exceed questions.openedTotal.'
            }
            $byO = $q['byOwner']
            $sumOpened = 0
            $sumClosed = 0
            foreach ($o in @('BA','GIS','Security','Platform','UIUX','Developer')) {
                if (-not $byO.Contains($o)) { Add-Err "questions.byOwner missing '$o'."; continue }
                $oc = $byO[$o]
                Check-NonNegInt -Val $oc['opened'] -Field "questions.byOwner.$o.opened"
                Check-NonNegInt -Val $oc['closed'] -Field "questions.byOwner.$o.closed"
                if ($null -ne $oc['opened']) { $sumOpened += [int64]$oc['opened'] }
                if ($null -ne $oc['closed']) { $sumClosed += [int64]$oc['closed'] }
            }
            if ($null -ne $q['openedTotal'] -and $sumOpened -ne [int64]$q['openedTotal']) {
                Add-Err "questions.openedTotal ($($q['openedTotal'])) does not equal sum of byOwner.opened ($sumOpened)."
            }
            if ($null -ne $q['closedTotal'] -and $sumClosed -ne [int64]$q['closedTotal']) {
                Add-Err "questions.closedTotal ($($q['closedTotal'])) does not equal sum of byOwner.closed ($sumClosed)."
            }

            $pa = $doc['prAudit']
            Check-NonNegInt -Val $pa['runs'] -Field 'prAudit.runs'
            Check-NonNegInt -Val $pa['blockingCaughtBeforePr'] -Field 'prAudit.blockingCaughtBeforePr'
            Check-NonNegInt -Val $pa['advisoryCaughtBeforePr'] -Field 'prAudit.advisoryCaughtBeforePr'
            if ($null -ne $pa['finalVerdict'] -and @('READY_FOR_PR','ACTION_REQUIRED') -notcontains [string]$pa['finalVerdict']) {
                Add-Err "prAudit.finalVerdict invalid: '$($pa['finalVerdict'])'."
            }
        }
    }
}

$valid = ($errors.Count -eq 0)
$res = [pscustomobject]@{ path = $Path; valid = $valid; errorCount = $errors.Count; errors = $errors.ToArray() }
if ($Json) { $res | ConvertTo-Json -Depth 4 }
else {
    if ($valid) { Write-Host "[OK] Metrics valid: $Path" -ForegroundColor Green }
    else {
        Write-Host "[FAIL] Metrics invalid: $Path ($($errors.Count) error(s))" -ForegroundColor Red
        foreach ($e in $errors) { Write-Host "  - $e" -ForegroundColor Red }
    }
}
if (-not $valid) { exit 1 } else { exit 0 }
