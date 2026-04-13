<#
.SYNOPSIS
    Parses calendar.json and creates/updates session log files with ## Scheduled sections.

.DESCRIPTION
    Reads Power Automate calendar export (JSON array), extracts events per workday,
    and writes/updates session log markdown files under sessions/{YYYY-MM}/.

    Preserves any existing content in session logs (## Update sections, etc).
    Only touches the ## Scheduled section.

.PARAMETER CalendarPath
    Path to calendar.json file. Default: inbox/calendar.json (relative to repo root).

.PARAMETER RepoRoot
    Path to the Perry repository root. Default: script's grandparent directory.

.PARAMETER WeeksAhead
    Number of weeks ahead to pre-create session logs. Default: 2.

.PARAMETER MoveToProcessed
    If set, moves calendar.json to inbox/processed/ after processing.

.EXAMPLE
    .\update-session-logs.ps1
    .\update-session-logs.ps1 -CalendarPath "C:\path\to\calendar.json" -WeeksAhead 3
#>

param(
    [string]$CalendarPath,
    [string]$RepoRoot,
    [int]$WeeksAhead = 2,
    [switch]$MoveToProcessed
)

# Resolve repo root
if (-not $RepoRoot) {
    $RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
}

if (-not $CalendarPath) {
    $CalendarPath = Join-Path $RepoRoot "inbox\calendar.json"
}

if (-not (Test-Path $CalendarPath)) {
    Write-Host "No calendar file found at $CalendarPath — skipping."
    exit 0
}

# Parse calendar
$events = Get-Content $CalendarPath -Raw | ConvertFrom-Json

if (-not $events -or $events.Count -eq 0) {
    Write-Host "Calendar file empty — skipping."
    exit 0
}

# Calculate date range: today through WeeksAhead
$today = (Get-Date).Date
$endDate = $today.AddDays($WeeksAhead * 7)

# Group events by workday
$eventsByDate = @{}

foreach ($evt in $events) {
    try {
        $start = [datetime]$evt.startWithTimeZone
    } catch {
        continue
    }
    $date = $start.Date

    # Skip if outside range
    if ($date -lt $today -or $date -gt $endDate) { continue }

    # Skip weekends
    if ($date.DayOfWeek -eq 'Saturday' -or $date.DayOfWeek -eq 'Sunday') { continue }

    $dateKey = $date.ToString('yyyy-MM-dd')
    if (-not $eventsByDate.ContainsKey($dateKey)) {
        $eventsByDate[$dateKey] = @()
    }

    $eventsByDate[$dateKey] += @{
        Subject    = $evt.subject
        Start      = $start
        End        = [datetime]$evt.endWithTimeZone
        IsAllDay   = [bool]$evt.isAllDay
        Required   = if ($evt.requiredAttendees) { $evt.requiredAttendees } else { "" }
        Optional   = if ($evt.optionalAttendees) { $evt.optionalAttendees } else { "" }
    }
}

# Also ensure all workdays in range have entries (even if no events)
$d = $today
while ($d -le $endDate) {
    if ($d.DayOfWeek -ne 'Saturday' -and $d.DayOfWeek -ne 'Sunday') {
        $dateKey = $d.ToString('yyyy-MM-dd')
        if (-not $eventsByDate.ContainsKey($dateKey)) {
            $eventsByDate[$dateKey] = @()
        }
    }
    $d = $d.AddDays(1)
}

function Format-Attendees {
    param([string]$AttendeesString, [int]$Max = 5)

    if (-not $AttendeesString -or $AttendeesString.Trim() -eq "") { return "" }

    $emails = $AttendeesString -split ";" | Where-Object { $_.Trim() -ne "" }
    $names = $emails | ForEach-Object {
        $parts = $_.Trim() -split "@"
        $parts[0]
    }

    $total = $names.Count
    if ($total -le $Max) {
        return ($names -join ", ")
    } else {
        $shown = $names[0..($Max-1)] -join ", "
        $remaining = $total - $Max
        return "$shown, +$remaining"
    }
}

function Build-ScheduledSection {
    param([array]$Events)

    $lines = @()
    $lines += "## Scheduled"
    $lines += ""
    $lines += "| Time | Title | Attendees |"
    $lines += "|------|-------|-----------|"

    if ($Events.Count -eq 0) {
        $lines += "| | *No meetings scheduled* | |"
        return ($lines -join "`n")
    }

    # Sort: all-day first, then by start time
    $allDay = $Events | Where-Object { $_.IsAllDay } | Sort-Object { $_.Subject }
    $timed = $Events | Where-Object { -not $_.IsAllDay } | Sort-Object { $_.Start }

    foreach ($evt in $allDay) {
        $attendees = Format-Attendees "$($evt.Required);$($evt.Optional)"
        $subject = $evt.Subject -replace "\|", "—"
        $lines += "| All day | $subject | $attendees |"
    }

    foreach ($evt in $timed) {
        $startTime = $evt.Start.ToString("HH:mm")
        $endTime = $evt.End.ToString("HH:mm")
        $attendees = Format-Attendees "$($evt.Required);$($evt.Optional)"
        $subject = $evt.Subject -replace "\|", "—"
        $lines += "| $startTime–$endTime | $subject | $attendees |"
    }

    return ($lines -join "`n")
}

$created = 0
$updated = 0

foreach ($dateKey in ($eventsByDate.Keys | Sort-Object)) {
    $month = $dateKey.Substring(0, 7)
    $sessionsDir = Join-Path $RepoRoot "sessions\$month"
    $filePath = Join-Path $sessionsDir "$dateKey.md"

    # Ensure month directory exists
    if (-not (Test-Path $sessionsDir)) {
        New-Item -ItemType Directory -Path $sessionsDir -Force | Out-Null
    }

    $scheduledSection = Build-ScheduledSection $eventsByDate[$dateKey]

    if (-not (Test-Path $filePath)) {
        # Create new file
        $content = "# Session Log: $dateKey`n`n$scheduledSection`n"
        Set-Content -Path $filePath -Value $content -Encoding UTF8 -NoNewline
        $created++
    } else {
        # Update existing file — replace or insert ## Scheduled
        $existingContent = Get-Content $filePath -Raw -Encoding UTF8

        if ($existingContent -match "(?ms)^## Scheduled\s*\n.*?(?=\n## |\z)") {
            # Replace existing Scheduled section
            $newContent = $existingContent -replace "(?ms)^## Scheduled\s*\n.*?(?=\n## |\z)", "$scheduledSection`n"
            Set-Content -Path $filePath -Value $newContent -Encoding UTF8 -NoNewline
        } elseif ($existingContent -match "^# Session Log:") {
            # Insert after header line
            $newContent = $existingContent -replace "(^# Session Log:[^\n]*\n)", "`$1`n$scheduledSection`n"
            Set-Content -Path $filePath -Value $newContent -Encoding UTF8 -NoNewline
        } else {
            # Append at top (shouldn't happen, but safety net)
            $newContent = "# Session Log: $dateKey`n`n$scheduledSection`n`n$existingContent"
            Set-Content -Path $filePath -Value $newContent -Encoding UTF8 -NoNewline
        }
        $updated++
    }
}

Write-Host "Session logs: $created created, $updated updated ($($eventsByDate.Count) workdays processed)"

# Move calendar to processed
if ($MoveToProcessed) {
    $processedDir = Join-Path $RepoRoot "inbox\processed"
    if (-not (Test-Path $processedDir)) {
        New-Item -ItemType Directory -Path $processedDir -Force | Out-Null
    }
    Move-Item $CalendarPath (Join-Path $processedDir "calendar.json") -Force
    Write-Host "Moved calendar.json to inbox/processed/"
}
