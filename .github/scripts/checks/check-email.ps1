<#
.SYNOPSIS
    Email check for Perry scheduler. Wraps the Outlook agent.
#>
param([Parameter(Mandatory)][string]$RepoRoot)

$script = Join-Path $RepoRoot ".github\scripts\outlook-agent.ps1"
if (Test-Path $script) {
    & $script -RepoRoot $RepoRoot -SkipCalendar 2>&1 | Out-String | Write-Host
} else {
    Write-Host "[check-email] outlook-agent.ps1 not found"
}
