<#
.SYNOPSIS
    Locally installs the saqifa-skills plugin bundle for Claude Code, Antigravity, or a target MBMU repository.

.DESCRIPTION
    Supports installing saqifa-skills before publishing to GitHub or Azure DevOps.
    Targets:
      - claude      : Copies the plugin into "$env:USERPROFILE\.claude\plugins\local\saqifa-skills"
                      and prints the exact Claude Code marketplace/plugin commands.
      - antigravity : Copies the plugin into "$env:USERPROFILE\.gemini\config\plugins\saqifa-skills"
                      so Antigravity automatically discovers its skills and mcp_config.json.
      - repo        : Copies the plugin into "<RepoPath>\.agents\plugins\saqifa-skills"
                      (without modifying any git-tracked repository files).
      - all         : Installs to claude, antigravity, and repo.

.PARAMETER Target
    One of: claude, antigravity, repo, all. Defaults to 'all'.

.PARAMETER RepoPath
    Target repository root when -Target is 'repo' or 'all'. Defaults to the current working directory.

.PARAMETER Force
    Overwrite an existing installation at the destination path.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-local.ps1 -Target antigravity -Force

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-local.ps1 -Target all -RepoPath "D:\Repos\MBMU_System" -Force
#>
[CmdletBinding()]
param(
    [ValidateSet('claude', 'antigravity', 'repo', 'all')]
    [string]$Target = 'all',

    [string]$RepoPath = (Get-Location).Path,

    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$PluginRoot = Split-Path -Parent $ScriptDir

if (-not (Test-Path -LiteralPath (Join-Path $PluginRoot 'plugin.json')) -or
    -not (Test-Path -LiteralPath (Join-Path $PluginRoot '.claude-plugin\plugin.json'))) {
    throw "Cannot locate plugin manifests under '$PluginRoot'. Run this script from inside saqifa-skills."
}

function Copy-PluginBundle {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Destination,

        [Parameter(Mandatory = $true)]
        [string]$Label
    )

    $resolvedSource = (Resolve-Path -LiteralPath $PluginRoot).Path.TrimEnd('\')
    $parentDir = Split-Path -Parent $Destination
    if (-not (Test-Path -LiteralPath $parentDir)) {
        New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
    }

    if (Test-Path -LiteralPath $Destination) {
        $resolvedDest = (Resolve-Path -LiteralPath $Destination).Path.TrimEnd('\')
        if ($resolvedSource -ieq $resolvedDest) {
            Write-Host "[SKIP] $Label destination is the source directory itself: $Destination" -ForegroundColor Yellow
            return
        }
        if (-not $Force) {
            Write-Host "[EXISTS] $Label already installed at: $Destination (re-run with -Force to overwrite)" -ForegroundColor Yellow
            return
        }
        Remove-Item -LiteralPath $Destination -Recurse -Force
    }

    New-Item -ItemType Directory -Path $Destination -Force | Out-Null

    $itemsToCopy = @(
        '.claude-plugin',
        '.env.example',
        'LICENSE',
        'plugin.json',
        'mcp_config.json',
        'mcp-templates',
        'references',
        'rules',
        'skills',
        'README.md'
    )

    foreach ($item in $itemsToCopy) {
        $src = Join-Path $PluginRoot $item
        if (Test-Path -LiteralPath $src) {
            Copy-Item -LiteralPath $src -Destination (Join-Path $Destination $item) -Recurse -Force
        }
    }

    Write-Host "[OK] Installed $Label -> $Destination" -ForegroundColor Green
}

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " saqifa-skills Local Installer" -ForegroundColor Cyan
Write-Host " Source: $PluginRoot" -ForegroundColor Cyan
Write-Host " Target: $Target" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan

if ($Target -eq 'claude' -or $Target -eq 'all') {
    $claudePluginDest = Join-Path $env:USERPROFILE '.claude\plugins\local\saqifa-skills'
    Copy-PluginBundle -Destination $claudePluginDest -Label 'Claude Code plugin'

    Write-Host ""
    Write-Host "  Claude Code quick activation (run inside Claude Code):" -ForegroundColor White
    Write-Host "    /plugin marketplace add `"$claudePluginDest`"" -ForegroundColor Gray
    Write-Host "    /plugin install saqifa-skills@saqifa-skills" -ForegroundColor Gray
    Write-Host ""
}

if ($Target -eq 'antigravity' -or $Target -eq 'all') {
    $agyPluginDest = Join-Path $env:USERPROFILE '.gemini\config\plugins\saqifa-skills'
    Copy-PluginBundle -Destination $agyPluginDest -Label 'Antigravity global plugin'

    Write-Host "  Antigravity note: restart or reload plugins, then configure your" -ForegroundColor Gray
    Write-Host "  environment variables (or copy mcp-templates\.mcp.npm.json / .mcp.nuget.json)." -ForegroundColor Gray
    Write-Host ""
}

if ($Target -eq 'repo' -or $Target -eq 'all') {
    if (-not (Test-Path -LiteralPath $RepoPath)) {
        throw "RepoPath does not exist: $RepoPath"
    }
    $repoPluginDest = Join-Path $RepoPath '.agents\plugins\saqifa-skills'
    Copy-PluginBundle -Destination $repoPluginDest -Label 'Repository workspace plugin'

    Write-Host "  Repository note: .agents\plugins\saqifa-skills is local unless you choose to track it." -ForegroundColor Gray
    Write-Host "  Copy mcp-templates\.mcp.npm.json or .mcp.nuget.json to your .mcp.json to connect the 5 MCPs." -ForegroundColor Gray
    Write-Host ""
}

Write-Host "Done! Try running: /saqifa-skills:start-service" -ForegroundColor Green
