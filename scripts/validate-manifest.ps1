<#
.SYNOPSIS
    Validates a machine-readable service-manifest.yaml file against schemas/service-manifest.schema.json rules.
.PARAMETER Path
    Path to the service-manifest.yaml file.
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

function Add-Err {
    param([string]$Msg)
    $errors.Add($Msg)
}

function Require-Keys {
    param([object]$Map, [string[]]$Keys, [string]$Prefix)
    if ($null -eq $Map -or $Map -isnot [System.Collections.IDictionary]) {
        Add-Err "$Prefix must be a YAML mapping."
        return $false
    }
    $ok = $true
    foreach ($k in $Keys) {
        if (-not $Map.Contains($k)) {
            Add-Err "Missing required key: $Prefix.$k"
            $ok = $false
        }
    }
    return $ok
}

function Check-Enum {
    param([object]$Val, [string[]]$Allowed, [string]$Field, [bool]$AllowNull = $false)
    if ($null -eq $Val) {
        if (-not $AllowNull) { Add-Err "$Field cannot be null (allowed: $($Allowed -join ', '))." }
        return
    }
    if ($Allowed -notcontains [string]$Val) {
        Add-Err "$Field has invalid value '$Val' (allowed: $($Allowed -join ', '))."
    }
}

function Check-Bool {
    param([object]$Val, [string]$Field, [bool]$AllowNull = $false)
    if ($null -eq $Val) {
        if (-not $AllowNull) { Add-Err "$Field must be boolean (cannot be null)." }
        return
    }
    if ($Val -isnot [bool]) {
        Add-Err "$Field must be boolean, got '$Val'."
    }
}

if (-not (Test-Path -LiteralPath $Path)) {
    Add-Err "Manifest file not found: $Path"
} else {
    try {
        $raw = Get-Content -Raw -LiteralPath $Path
        $doc = ConvertFrom-YamlLite -Content $raw
    } catch {
        Add-Err "YAML parse error: $($_.Exception.Message)"
        $doc = $null
    }

    if ($null -ne $doc) {
        $topKeys = @('schemaVersion','service','environmentSafety','mcpPreflight','capabilities','phase0','openQuestions','lockedDecisions','stages','promotions')
        if (Require-Keys -Map $doc -Keys $topKeys -Prefix 'root') {
            if ([string]$doc['schemaVersion'] -ne '1.0') {
                Add-Err "root.schemaVersion must be '1.0', got '$($doc['schemaVersion'])'."
            }

            # service
            $svc = $doc['service']
            $svcKeys = @('name','slug','arabicName','processDefinitionKey','serviceId','gatewayPrefix','port','workItemId','referenceSibling','branch','mode')
            if (Require-Keys -Map $svc -Keys $svcKeys -Prefix 'service') {
                if ([string]::IsNullOrWhiteSpace([string]$svc['name'])) { Add-Err 'service.name must be a non-empty string.' }
                if ([string]$svc['slug'] -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') { Add-Err "service.slug '$($svc['slug'])' must be lowercase kebab-case." }
                Check-Enum -Val $svc['mode'] -Allowed @('new-service','enhance-service') -Field 'service.mode'
                if ($null -ne $svc['port'] -and ($svc['port'] -isnot [int64] -and $svc['port'] -isnot [int])) {
                    Add-Err "service.port must be integer or null, got '$($svc['port'])'."
                }
            }

            # environmentSafety
            $envS = $doc['environmentSafety']
            $envKeys = @('targetEnvironment','nonDevDetected','readWriteOutsideDev','humanConfirmationRequired','humanConfirmationRecorded','confirmedBy','confirmedAt')
            if (Require-Keys -Map $envS -Keys $envKeys -Prefix 'environmentSafety') {
                Check-Enum -Val $envS['targetEnvironment'] -Allowed @('dev','local','stage','production','unknown') -Field 'environmentSafety.targetEnvironment' -AllowNull $true
                Check-Bool -Val $envS['nonDevDetected'] -Field 'environmentSafety.nonDevDetected'
                Check-Bool -Val $envS['readWriteOutsideDev'] -Field 'environmentSafety.readWriteOutsideDev'
                Check-Bool -Val $envS['humanConfirmationRequired'] -Field 'environmentSafety.humanConfirmationRequired'
                Check-Bool -Val $envS['humanConfirmationRecorded'] -Field 'environmentSafety.humanConfirmationRecorded'
                if (($envS['nonDevDetected'] -eq $true -or $envS['readWriteOutsideDev'] -eq $true) -and $envS['humanConfirmationRequired'] -ne $true) {
                    Add-Err 'environmentSafety.humanConfirmationRequired must be true whenever nonDevDetected or readWriteOutsideDev is true.'
                }
                if ($envS['humanConfirmationRecorded'] -eq $true -and ([string]::IsNullOrWhiteSpace([string]$envS['confirmedBy']) -or [string]::IsNullOrWhiteSpace([string]$envS['confirmedAt']))) {
                    Add-Err 'environmentSafety.confirmedBy and confirmedAt are required when humanConfirmationRecorded is true.'
                }
            }

            # mcpPreflight
            $pre = $doc['mcpPreflight']
            $mcps = @('camunda','keycloak','arcgis','sql','elasticsearch')
            if (Require-Keys -Map $pre -Keys $mcps -Prefix 'mcpPreflight') {
                foreach ($m in $mcps) {
                    $mc = $pre[$m]
                    $mKeys = @('status','variant','environment','mode','detectedVersion','minRequiredVersion','versionGatePassed','checkedAt')
                    if (Require-Keys -Map $mc -Keys $mKeys -Prefix "mcpPreflight.$m") {
                        Check-Enum -Val $mc['status'] -Allowed @('OK','NOT_CHECKED','VERSION_BLOCKED','ENV_BLOCKED','ERROR') -Field "mcpPreflight.$m.status"
                        Check-Enum -Val $mc['variant'] -Allowed @('npm','nuget') -Field "mcpPreflight.$m.variant" -AllowNull $true
                        Check-Enum -Val $mc['environment'] -Allowed @('dev','local','stage','production','unknown') -Field "mcpPreflight.$m.environment" -AllowNull $true
                        Check-Enum -Val $mc['mode'] -Allowed @('read-only','read-write') -Field "mcpPreflight.$m.mode" -AllowNull $true
                        Check-Bool -Val $mc['versionGatePassed'] -Field "mcpPreflight.$m.versionGatePassed" -AllowNull $true
                    }
                }
            }

            # capabilities
            $cap = $doc['capabilities']
            $capKeys = @('workflow','identity','gis','data','integrations','reports','jobs','employeePortal','citizenPortal')
            if (Require-Keys -Map $cap -Keys $capKeys -Prefix 'capabilities') {
                foreach ($ck in $capKeys) {
                    Check-Bool -Val $cap[$ck] -Field "capabilities.$ck" -AllowNull $true
                }
            }

            # phase0
            $p0 = $doc['phase0']
            if (Require-Keys -Map $p0 -Keys @('status','lockedAt','approvedBy') -Prefix 'phase0') {
                Check-Enum -Val $p0['status'] -Allowed @('DRAFT','LOCKED') -Field 'phase0.status'
                if ([string]$p0['status'] -eq 'LOCKED' -and ([string]::IsNullOrWhiteSpace([string]$p0['lockedAt']) -or [string]::IsNullOrWhiteSpace([string]$p0['approvedBy']))) {
                    Add-Err 'phase0.lockedAt and phase0.approvedBy are required when phase0.status is LOCKED.'
                }
            }

            # openQuestions (no duplicate IDs!)
            $seenQ = New-Object System.Collections.Generic.HashSet[string]
            $qList = @($doc['openQuestions'])
            foreach ($q in $qList) {
                if ($null -eq $q) { continue }
                if (Require-Keys -Map $q -Keys @('id','domain','owner','question','blocking','status','answer') -Prefix 'openQuestions[]') {
                    $qid = [string]$q['id']
                    if ($qid -notmatch '^Q-[0-9]{3,}$') { Add-Err "Invalid openQuestions id '$qid' (expected Q-001)." }
                    if (-not $seenQ.Add($qid)) { Add-Err "Duplicate openQuestions id detected: $qid" }
                    Check-Enum -Val $q['owner'] -Allowed @('BA','GIS','Security','Platform','UIUX','Developer') -Field "openQuestions[$qid].owner"
                    Check-Bool -Val $q['blocking'] -Field "openQuestions[$qid].blocking"
                    Check-Enum -Val $q['status'] -Allowed @('OPEN','RESOLVED','DEFERRED') -Field "openQuestions[$qid].status"
                }
            }

            # lockedDecisions (no duplicate IDs!)
            $seenD = New-Object System.Collections.Generic.HashSet[string]
            $dList = @($doc['lockedDecisions'])
            foreach ($d in $dList) {
                if ($null -eq $d) { continue }
                if (Require-Keys -Map $d -Keys @('id','domain','decision','rationale','owner','decidedAt') -Prefix 'lockedDecisions[]') {
                    $did = [string]$d['id']
                    if ($did -notmatch '^D-[0-9]{3,}$') { Add-Err "Invalid lockedDecisions id '$did' (expected D-001)." }
                    if (-not $seenD.Add($did)) { Add-Err "Duplicate lockedDecisions id detected: $did" }
                }
            }

            # stages
            $stageNames = @('start-service','grill-srs','design-db','design-workflow','design-iam','design-gis','design-ui','plan-implementation','implement-phase','verify-and-debug','handoff-and-guides','prepare-pr')
            $stMap = $doc['stages']
            if (Require-Keys -Map $stMap -Keys $stageNames -Prefix 'stages') {
                foreach ($sn in $stageNames) {
                    $st = $stMap[$sn]
                    if (Require-Keys -Map $st -Keys @('status','artifact','reRunCount','verifiedCount','assumedCount','lastRunAt') -Prefix "stages.$sn") {
                        Check-Enum -Val $st['status'] -Allowed @('NOT_STARTED','IN_PROGRESS','PARTIAL','COMPLETE','BLOCKED','SKIPPED') -Field "stages.$sn.status"
                    }
                }
            }

            # promotions
            $promList = @($doc['promotions'])
            foreach ($pr in $promList) {
                if ($null -eq $pr) { continue }
                if (Require-Keys -Map $pr -Keys @('sourceArtifact','targetPath','gate','approvedBy','promotedAt','status') -Prefix 'promotions[]') {
                    Check-Enum -Val $pr['status'] -Allowed @('PENDING','PROMOTED','SKIPPED') -Field 'promotions[].status'
                }
            }
        }
    }
}

$valid = ($errors.Count -eq 0)
$out = [pscustomobject]@{
    path       = $Path
    valid      = $valid
    errorCount = $errors.Count
    errors     = $errors.ToArray()
}

if ($Json) {
    $out | ConvertTo-Json -Depth 5
} else {
    if ($valid) {
        Write-Host "[OK] Manifest valid: $Path" -ForegroundColor Green
    } else {
        Write-Host "[FAIL] Manifest invalid: $Path ($($errors.Count) error(s))" -ForegroundColor Red
        foreach ($e in $errors) { Write-Host "  - $e" -ForegroundColor Red }
    }
}

if (-not $valid) { exit 1 } else { exit 0 }
