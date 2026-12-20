<#
.SYNOPSIS
    Syncs canonical reference files from repo-level references/ into each self-contained skills/<name>/references/ folder.
.DESCRIPTION
    Tools such as `npx skills add` copy individual skills/<name>/ folders without repo-level folders outside skills/.
    Running this script keeps every skill 100% self-contained while maintaining a single source of truth in references/.
.PARAMETER Check
    Verify that all skill-local references are in sync with canonical references/ without modifying files (for CI).
#>
[CmdletBinding()]
param(
    [switch]$Check
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $ScriptDir
$CanonicalDir = Join-Path $RepoRoot 'references'
$SkillsDir = Join-Path $RepoRoot 'skills'

# Map each skill to the exact canonical references it cites
$skillRefMap = @{
    'start-service'       = @('mcp-tool-map.md', 'mbmu-standards-cheatsheet.md', 'failure-and-resume-rules.md')
    'grill-srs'           = @('mcp-tool-map.md', 'mbmu-standards-cheatsheet.md', 'mbmu-capabilities-checklist.md', 'saqifa-design-system.md', 'failure-and-resume-rules.md')
    'design-db'           = @('mcp-tool-map.md', 'mbmu-standards-cheatsheet.md', 'failure-and-resume-rules.md')
    'design-workflow'     = @('mcp-tool-map.md', 'mbmu-standards-cheatsheet.md', 'failure-and-resume-rules.md')
    'design-iam'          = @('mcp-tool-map.md', 'mbmu-standards-cheatsheet.md', 'failure-and-resume-rules.md')
    'design-gis'          = @('mcp-tool-map.md', 'mbmu-standards-cheatsheet.md', 'failure-and-resume-rules.md')
    'design-ui'           = @('mbmu-standards-cheatsheet.md', 'mbmu-capabilities-checklist.md', 'saqifa-design-system.md', 'failure-and-resume-rules.md')
    'plan-implementation' = @('mbmu-standards-cheatsheet.md', 'mbmu-capabilities-checklist.md', 'saqifa-design-system.md', 'failure-and-resume-rules.md')
    'implement-phase'     = @('mbmu-standards-cheatsheet.md', 'mbmu-capabilities-checklist.md', 'saqifa-design-system.md', 'failure-and-resume-rules.md')
    'verify-and-debug'    = @('mcp-tool-map.md', 'mbmu-standards-cheatsheet.md', 'failure-and-resume-rules.md')
    'handoff-and-guides'  = @('mbmu-standards-cheatsheet.md', 'failure-and-resume-rules.md')
    'prepare-pr'          = @('mbmu-standards-cheatsheet.md', 'mbmu-capabilities-checklist.md', 'saqifa-design-system.md', 'failure-and-resume-rules.md')
    'enhance-service'     = @('mcp-tool-map.md', 'mbmu-standards-cheatsheet.md', 'mbmu-capabilities-checklist.md', 'saqifa-design-system.md', 'failure-and-resume-rules.md')
}

$driftCount = 0

# Enforce metadata header (Last Reviewed + Owner + Update Trigger) on every canonical reference
foreach ($canon in (Get-ChildItem -LiteralPath $CanonicalDir -Filter '*.md' | Sort-Object Name)) {
    $cRaw = Get-Content -Raw -LiteralPath $canon.FullName
    if ($cRaw -notmatch '\*\*Last Reviewed:\*\*\s*[0-9]{4}-[0-9]{2}-[0-9]{2}') {
        Write-Host "[METADATA] references/$($canon.Name) is missing '**Last Reviewed:** YYYY-MM-DD'." -ForegroundColor Red
        $driftCount++
    }
    if ($cRaw -notmatch '\*\*Owner:\*\*\s*\S+') {
        Write-Host "[METADATA] references/$($canon.Name) is missing '**Owner:** ...'." -ForegroundColor Red
        $driftCount++
    }
    if ($cRaw -notmatch '\*\*Update Trigger:\*\*\s*\S+') {
        Write-Host "[METADATA] references/$($canon.Name) is missing '**Update Trigger:** ...'." -ForegroundColor Red
        $driftCount++
    }
}

foreach ($skill in ($skillRefMap.Keys | Sort-Object)) {
    $targetRefDir = Join-Path (Join-Path $SkillsDir $skill) 'references'
    if (-not $Check -and -not (Test-Path -LiteralPath $targetRefDir)) {
        New-Item -ItemType Directory -Path $targetRefDir -Force | Out-Null
    }

    foreach ($refFile in $skillRefMap[$skill]) {
        $src = Join-Path $CanonicalDir $refFile
        $dst = Join-Path $targetRefDir $refFile

        if (-not (Test-Path -LiteralPath $src)) {
            throw "Canonical reference missing: $src"
        }

        if ($Check) {
            if (-not (Test-Path -LiteralPath $dst)) {
                Write-Host "[MISSING] skills/$skill/references/$refFile" -ForegroundColor Red
                $driftCount++
                continue
            }
            $srcHash = (Get-FileHash -LiteralPath $src -Algorithm SHA256).Hash
            $dstHash = (Get-FileHash -LiteralPath $dst -Algorithm SHA256).Hash
            if ($srcHash -ne $dstHash) {
                Write-Host "[DRIFT] skills/$skill/references/$refFile differs from references/$refFile" -ForegroundColor Red
                $driftCount++
            }
        } else {
            Copy-Item -LiteralPath $src -Destination $dst -Force
        }
    }
}

if ($Check) {
    if ($driftCount -gt 0) {
        throw "Found $driftCount out-of-sync skill reference file(s). Run .\scripts\sync-skill-refs.ps1 to sync."
    }
    Write-Host "[OK] All $($skillRefMap.Count) skills have synchronized, self-contained references/." -ForegroundColor Green
} else {
    Write-Host "[OK] Synced canonical references into all $($skillRefMap.Count) skills." -ForegroundColor Green
}
