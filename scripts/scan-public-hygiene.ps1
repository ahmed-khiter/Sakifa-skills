<#
.SYNOPSIS
    Scans the repository for internal/organization-specific details that should not appear in a public repository.
.DESCRIPTION
    Report-only scanner (never rewrites files). Produces exact file:line findings grouped by category
    with a concrete proposed generic replacement for each finding.
.PARAMETER OutMarkdown
    Optional path to write the formatted Markdown hygiene report.
.PARAMETER IncludeSyncedCopies
    Include duplicated matches under skills/*/references/ (omitted by default to keep report focused on canonical files, with note).
#>
[CmdletBinding()]
param(
    [string]$OutMarkdown,
    [switch]$IncludeSyncedCopies
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $ScriptDir

$rules = @(
    @{ Category = 'Internal URL / IP'; Risk = 'CRITICAL'; Pattern = '(?i)\bamcde\.com\b'; Replacement = 'example.com / <INTERNAL_DOMAIN>' },
    @{ Category = 'Internal URL / IP'; Risk = 'CRITICAL'; Pattern = '\b(10\.\d{1,3}\.\d{1,3}\.\d{1,3}|192\.168\.\d{1,3}\.\d{1,3}|172\.(1[6-9]|2\d|3[01])\.\d{1,3}\.\d{1,3})\b'; Replacement = '<ENV_HOST> (never commit private IPs)' },
    @{ Category = 'Internal Service / Codebase Name'; Risk = 'HIGH'; Pattern = '\b(ShopSigns|SplitAndMerge|UpdateApprovedPlanned|RegulateGovernmentalParcel(\.API)?|OrganizedAndPlannedZawayidPurchasing|LandAcquisitionCompensation|SuspendedDeed|AbandonedBuildings|FinalizeUpdateGISBackgroundJob|SqlDistributedLockService)\b'; Replacement = '<ServiceName> / <ReferenceSibling> / <BackgroundJob>' },
    @{ Category = 'Internal Service / Codebase Name'; Risk = 'HIGH'; Pattern = '\b(CoreAPI|Gateways\.Ocelot|CitizenSPA|AmanaServices|AmanaServiceRecords|MDMBU|BusinessShared|ParcelRequestLock|sp_CamundaGetTasks|CustomAPIResponseGenaric|RequsterFile|ServerConfiguations|ArchivesDocsAndDesgin|xtp/engineering offices)\b'; Replacement = '<CoreApi> / <ApiGateway> / <PortalApp> / <ServiceCatalog> / <LockLayer> / <SharedContract>' },
    @{ Category = 'Internal Branch / Bug Code'; Risk = 'MEDIUM'; Pattern = '\b(amro/work|amro/tests|StageNew|RID-014|User Stories V0\.4)\b'; Replacement = '<working-branch> / <staging-branch> / <BUG-ID> / <SpecVersion>' },
    @{ Category = 'Keycloak Realm / Org Brand'; Risk = 'HIGH'; Pattern = '\b(amana|MBMU|MBMU_|Madinah|Saqifa|Sakifa)\b'; Replacement = '<KEYCLOAK_REALM> / <PLATFORM_NAME> / <ORG_PREFIX>' },
    @{ Category = 'GIS WKID / Spatial Contract'; Risk = 'MEDIUM'; Pattern = '\b(9357|32637|KSA-GRF17|DISTRICTCODE|DISTRICT_ID|CURRENTREQUEST_ID)\b'; Replacement = '<DEFAULT_WKID> / <SPATIAL_REF> / <DISTRICT_KEY_FIELD> / <LOCK_REQUEST_FIELD>' },
    @{ Category = 'Internal Handbook / ADR Rule'; Risk = 'MEDIUM'; Pattern = '\b(HB\s+\d+(\.\d+)?|HB\s+Appendix\s+[A-Z0-9\.]+|D239|D33)\b'; Replacement = '<EngineeringStandard Section X> / <ADR-ID>' }
)

$findings = New-Object System.Collections.Generic.List[object]
$skippedSyncedFiles = 0

$files = Get-ChildItem -LiteralPath $RepoRoot -Recurse -File | Sort-Object FullName
foreach ($f in $files) {
    $rel = $f.FullName.Substring($RepoRoot.Length + 1).Replace('\', '/')
    if ($rel -match '^\.git/') { continue }
    if ($rel -eq 'scripts/scan-public-hygiene.ps1') { continue }
    if ($rel -eq 'docs/public-repo-hygiene-report.md') { continue }
    if ($rel -eq '.github/workflows/validate.yml') { continue }
    if ($rel -eq 'skills/prepare-pr/scripts/audit-pr.ps1') { continue }
    if ($rel -eq 'tests/test-audit-pr.ps1') { continue }
    if (-not $IncludeSyncedCopies -and $rel -match '^skills/[^/]+/references/') {
        $skippedSyncedFiles++
        continue
    }

    $lines = Get-Content -LiteralPath $f.FullName
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $lineText = $lines[$i]
        foreach ($r in $rules) {
            $ms = [regex]::Matches($lineText, $r.Pattern)
            if ($ms.Count -gt 0) {
                $terms = ($ms | ForEach-Object { $_.Value } | Select-Object -Unique) -join ', '
                $findings.Add([pscustomobject]@{
                    file        = $rel
                    line        = $i + 1
                    category    = $r.Category
                    risk        = $r.Risk
                    matched     = $terms
                    replacement = $r.Replacement
                })
            }
        }
    }
}

$byCategory = $findings | Group-Object category | Sort-Object Count -Descending
$byRisk = $findings | Group-Object risk | Sort-Object Name
$uniqueFiles = @($findings | Select-Object -ExpandProperty file -Unique).Count

if (-not [string]::IsNullOrWhiteSpace($OutMarkdown)) {
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('# Public-Repo Hygiene Report (Report Only -- No Files Rewritten)')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('**Generated:** 2026-12-19 GMT+3  ')
    [void]$sb.AppendLine('**Mode:** Audit & Report ONLY (no source files were modified).  ')
    [void]$sb.AppendLine('**Recommendation:** Keep `ahmed-khiter/Sakifa-skills` **Private** unless and until every `CRITICAL` and `HIGH` finding below is parameterized or replaced with generic placeholders.')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('---')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('## Executive Summary')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine("- **Total canonical findings:** $($findings.Count) across **$uniqueFiles** canonical files (excluding $skippedSyncedFiles auto-synced copies under ``skills/*/references/`` which inherit canonical ``references/`` fixes automatically via ``scripts/sync-skill-refs.ps1``).")
    foreach ($rg in $byRisk) {
        [void]$sb.AppendLine("- **Risk $($rg.Name):** $($rg.Count) finding(s)")
    }
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('### Findings by Category')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('| Category | Count |')
    [void]$sb.AppendLine('|---|---:|')
    foreach ($cg in $byCategory) {
        [void]$sb.AppendLine("| $($cg.Name) | $($cg.Count) |")
    }
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('---')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('## Recommended Parameterization Strategy (Before Any Public Release)')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('1. **Keep two layers cleanly separated:**')
    [void]$sb.AppendLine('   - **Generic public core:** Pipeline structure, state manifest schema, stage gates, version gates, environment safety hard stops, and `audit-pr.ps1` framework.')
    [void]$sb.AppendLine('   - **Private organization profile (`org-profile.yaml`):** Realm name, default WKID, district key field, reference siblings, service catalog table names, and handbook citations -- loaded from the consuming private repository rather than committed to a public skills repo.')
    [void]$sb.AppendLine('2. **Zero secrets/IPs confirmed:** Check `CRITICAL` count above (must stay `0` even in a Private repo).')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('---')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('## Detailed Findings (`file:line` + Proposed Generic Replacement)')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine('| Location (`file:line`) | Risk | Category | Matched Internal Detail(s) | Proposed Generic Replacement |')
    [void]$sb.AppendLine('|---|---|---|---|---|')
    foreach ($item in $findings) {
        $safeMatch = $item.matched.Replace('|', '\|')
        $safeRepl = $item.replacement.Replace('|', '\|')
        [void]$sb.AppendLine("| ``$($item.file):$($item.line)`` | $($item.risk) | $($item.category) | ``$safeMatch`` | ``$safeRepl`` |")
    }

    $outDir = Split-Path -Parent $OutMarkdown
    if (-not [string]::IsNullOrWhiteSpace($outDir) -and -not (Test-Path -LiteralPath $outDir)) {
        New-Item -ItemType Directory -Path $outDir -Force | Out-Null
    }
    [System.IO.File]::WriteAllText($OutMarkdown, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "[OK] Wrote public-repo hygiene report: $OutMarkdown ($($findings.Count) findings across $uniqueFiles canonical files)" -ForegroundColor Green
} else {
    Write-Host "Found $($findings.Count) findings across $uniqueFiles canonical files." -ForegroundColor Yellow
    foreach ($cg in $byCategory) { Write-Host "  $($cg.Name): $($cg.Count)" }
}
