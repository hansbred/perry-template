<#
.SYNOPSIS
    Perry unified startup script. Does ALL mechanical work and outputs structured context for LLM briefing.

.DESCRIPTION
    Single script that replaces 15+ LLM round-trips with one PowerShell execution:
    1. Syncs from OneDrive inbox
    2. Git pull
    3. Processes calendar → session logs
    4. Reads all state files
    5. Reads today/yesterday session logs
    6. Lists inbox and outbox contents
    
    Outputs structured markdown that the LLM reads once to compile the briefing.

.PARAMETER RepoRoot
    Path to the Perry repository root. Default: script's grandparent directory.
#>

param(
    [string]$RepoRoot
)

$ErrorActionPreference = "Continue"

if (-not $RepoRoot) {
    $RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
}

$today = (Get-Date).Date
$todayStr = $today.ToString("yyyy-MM-dd")
$dayOfWeek = $today.DayOfWeek
$monthStr = $today.ToString("yyyy-MM")

# --- SYNC FROM EXTERNAL SOURCE ---
# Add your own sync logic here. Examples:
# - OneDrive folder sync
# - Cloud storage sync
# - Email-to-folder integration
$syncResults = @()
# Uncomment and customize:
# $externalSrc = "C:\Users\$env:USERNAME\OneDrive\Perry\Inbox"
# if (Test-Path $externalSrc) {
#     $processed = "$externalSrc\processed"
#     if (-not (Test-Path $processed)) { New-Item -ItemType Directory -Path $processed -Force | Out-Null }
#     Get-ChildItem $externalSrc -File | ForEach-Object {
#         Copy-Item $_.FullName -Destination $inboxDir -Force
#         Move-Item $_.FullName -Destination $processed -Force
#         $syncResults += $_.Name
#     }
# }

# --- GIT PULL ---
Push-Location $RepoRoot
$gitResult = ""
try {
    git stash --include-untracked -q 2>$null
    $gitResult = git pull --rebase origin master 2>&1 | Out-String
    git stash pop -q 2>$null
} catch {
    $gitResult = "Pull failed: $_"
}
Pop-Location

# --- CALENDAR PROCESSING ---
$calendarScript = Join-Path $PSScriptRoot "update-session-logs.ps1"
$calendarFile = Join-Path $inboxDir "calendar.json"
$calResult = ""
if (Test-Path $calendarFile) {
    $calOutput = & $calendarScript -RepoRoot $RepoRoot -MoveToProcessed 2>&1 | Out-String
    $calResult = $calOutput.Trim()
} else {
    $calResult = "No calendar.json in inbox — skipped"
}

# --- READ STATE FILES ---
function Read-FileOrMissing {
    param([string]$Path)
    if (Test-Path $Path) {
        return (Get-Content $Path -Raw -Encoding UTF8)
    } else {
        return "[file not found]"
    }
}

$stateCurrent = Read-FileOrMissing (Join-Path $RepoRoot "state\current.md")
$stateTodos = Read-FileOrMissing (Join-Path $RepoRoot "state\todos.md")
$stateProfile = Read-FileOrMissing (Join-Path $RepoRoot "state\profile.md")
$stateGoals = Read-FileOrMissing (Join-Path $RepoRoot "state\goals.md")
$stateLog = Read-FileOrMissing (Join-Path $RepoRoot "state\log.md")

# --- SESSION LOGS ---
$todayLogPath = Join-Path $RepoRoot "sessions\$monthStr\$todayStr.md"
$todayLog = Read-FileOrMissing $todayLogPath

# Find yesterday (skip weekends)
$yesterday = $today.AddDays(-1)
while ($yesterday.DayOfWeek -eq 'Saturday' -or $yesterday.DayOfWeek -eq 'Sunday') {
    $yesterday = $yesterday.AddDays(-1)
}
$yesterdayStr = $yesterday.ToString("yyyy-MM-dd")
$yesterdayMonth = $yesterday.ToString("yyyy-MM")
$yesterdayLogPath = Join-Path $RepoRoot "sessions\$yesterdayMonth\$yesterdayStr.md"
$yesterdayLog = Read-FileOrMissing $yesterdayLogPath

# --- INBOX LISTING ---
$inboxFiles = Get-ChildItem $inboxDir -File | Where-Object {
    $_.Name -ne "README.md" -and $_.Name -ne "calendar.json"
} | Select-Object -ExpandProperty Name

# --- OUTBOX LISTING ---
$outboxDir = Join-Path $RepoRoot "outbox"
$outboxFiles = @()
if (Test-Path $outboxDir) {
    $outboxFiles = Get-ChildItem $outboxDir -File | Where-Object {
        $_.Name -ne "README.md"
    } | Select-Object -ExpandProperty Name
}

# --- OUTPUT STRUCTURED CONTEXT ---
Write-Host @"
=== PERRY STARTUP CONTEXT ===
DATE: $todayStr
DAY: $dayOfWeek

=== SYNC ===
OneDrive: $(if ($syncResults.Count -eq 0) { "No new files" } else { "Synced $($syncResults.Count) file(s): $($syncResults -join ', ')" })
Git: $($gitResult.Trim())
Calendar: $calResult

=== STATE: current.md ===
$stateCurrent
=== STATE: todos.md ===
$stateTodos
=== STATE: profile.md ===
$stateProfile
=== STATE: goals.md ===
$stateGoals
=== STATE: log.md ===
$stateLog
=== SESSION LOG: today ($todayStr) ===
$todayLog
=== SESSION LOG: yesterday ($yesterdayStr) ===
$yesterdayLog
=== INBOX ($($inboxFiles.Count) unprocessed files) ===
$(if ($inboxFiles.Count -eq 0) { "Empty — nothing to process" } else { $inboxFiles | ForEach-Object { "- $_" } | Out-String })
=== OUTBOX ($($outboxFiles.Count) files) ===
$(if ($outboxFiles.Count -eq 0) { "Empty" } else { $outboxFiles | ForEach-Object { "- $_" } | Out-String })
=== END CONTEXT ===
"@
