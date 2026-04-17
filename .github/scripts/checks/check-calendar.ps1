<#
.SYNOPSIS
    Calendar check for Perry scheduler. Reads today's session log for
    upcoming meetings and writes notifications for the scheduler to display.
#>
param([Parameter(Mandatory)][string]$RepoRoot)

$ErrorActionPreference = "Continue"

# Get local time
$localNow = Get-Date
$today = $localNow.ToString("yyyy-MM-dd")
$month = $localNow.ToString("yyyy-MM")

# Find today's session log
$sessionLog = Join-Path $RepoRoot "sessions\$month\$today.md"
if (-not (Test-Path $sessionLog)) {
    Write-Host "[check-calendar] No session log for $today"
    exit 0
}

# Parse the Scheduled table
$content = Get-Content $sessionLog -Raw
$meetings = @()

# Match table rows: | HH:MM-HH:MM | Title | Attendees |
$pattern = '\|\s*(\d{2}:\d{2})[–-](\d{2}:\d{2})\s*\|\s*(.+?)\s*\|\s*(.+?)\s*\|'
$matches = [regex]::Matches($content, $pattern)

foreach ($m in $matches) {
    $startTime = $m.Groups[1].Value
    $endTime = $m.Groups[2].Value
    $title = $m.Groups[3].Value.Trim()
    $attendees = $m.Groups[4].Value.Trim()

    # Parse meeting start as local time today
    $meetingStart = [datetime]::Parse("$today $startTime")

    # Skip personal events
    $personalKeywords = @("gym", "lunch", "drinks", "personal growth", "hit the gym")
    $isPersonal = $false
    foreach ($kw in $personalKeywords) {
        if ($title -match [regex]::Escape($kw)) { $isPersonal = $true; break }
    }
    if ($isPersonal) { continue }

    $meetings += [PSCustomObject]@{
        Start     = $meetingStart
        StartStr  = $startTime
        EndStr    = $endTime
        Title     = $title
        Attendees = $attendees
    }
}

# Check which meetings are approaching
$notifications = @()
$stateDir = Join-Path $RepoRoot "state"
$notifiedPath = Join-Path $stateDir "scheduler-notified-calendar.json"

# Load already-notified meetings (avoid repeat toasts)
$notified = @{}
if (Test-Path $notifiedPath) {
    $notifiedData = Get-Content $notifiedPath -Raw | ConvertFrom-Json
    foreach ($prop in $notifiedData.PSObject.Properties) {
        $notified[$prop.Name] = $prop.Value
    }
}

foreach ($mtg in $meetings) {
    $minutesUntil = ($mtg.Start - $localNow).TotalMinutes
    $key = "$($mtg.StartStr)-$($mtg.Title)"

    # Within 10 minutes and not yet notified
    if ($minutesUntil -gt 0 -and $minutesUntil -le 10 -and -not $notified[$key]) {
        $minRound = [Math]::Round($minutesUntil)
        # Trim attendees to first 3 names
        $attendeeList = ($mtg.Attendees -split ',')[0..2] -join ', '
        if (($mtg.Attendees -split ',').Count -gt 3) { $attendeeList += ", ..." }

        $notifications += [PSCustomObject]@{
            title   = "📅 Meeting in ~$minRound min"
            message = "$($mtg.Title) at $($mtg.StartStr) — $attendeeList"
        }
        $notified[$key] = (Get-Date -Format "o")
        Write-Host "[check-calendar] Notifying: $($mtg.Title) at $($mtg.StartStr) (~$minRound min)"
    }
}

# Write notifications for scheduler to pick up
if ($notifications.Count -gt 0) {
    $notifyPath = Join-Path $stateDir "scheduler-notify-calendar.json"
    $notifications | ConvertTo-Json -Depth 3 | Set-Content $notifyPath
}

# Save notified state
$notified | ConvertTo-Json -Depth 3 | Set-Content $notifiedPath

if ($notifications.Count -eq 0) {
    Write-Host "[check-calendar] No upcoming meetings within 10 min"
}
