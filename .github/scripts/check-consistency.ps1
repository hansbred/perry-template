# Perry System Consistency Checker
# Run from repo root: .\scripts\check-consistency.ps1
# Checks structural integrity, index completeness, and convention compliance.

param(
    [switch]$Fix  # When set, offers to fix simple issues (like stale dates)
)

$ErrorActionPreference = "Continue"
$script:errors = @()
$script:warnings = @()
$script:passes = @()
# Scripts live in .github/scripts/ — repo root is two levels up
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent

function Pass($msg) { $script:passes += $msg }
function Warn($msg) { $script:warnings += $msg }
function Fail($msg) { $script:errors += $msg }

# ─── 1. INDEX INTEGRITY ──────────────────────────────────────────────

Write-Host "`n=== 1. Index Integrity ===" -ForegroundColor Cyan

# Check that content subfolders have README.md
$contentFolders = Get-ChildItem "$repoRoot\content" -Directory -Recurse -ErrorAction SilentlyContinue
foreach ($folder in $contentFolders) {
    if (-not (Test-Path $folder.FullName)) { continue }
    $files = Get-ChildItem $folder.FullName -File -Filter "*.md" -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne "README.md" }
    $readmePath = Join-Path $folder.FullName "README.md"
    if ($files.Count -ge 3 -and -not (Test-Path $readmePath)) {
        Fail "Missing README.md in $($folder.FullName) ($($files.Count) files)"
    } elseif (Test-Path $readmePath) {
        # Check that README references all .md files in the folder
        $readmeContent = Get-Content $readmePath -Raw
        foreach ($file in $files) {
            if ($readmeContent -notmatch [regex]::Escape($file.Name)) {
                Warn "File '$($file.Name)' not listed in $($folder.Name)/README.md"
            }
        }
        Pass "Index OK: $($folder.Name)/README.md"
    }
}

# ─── 2. SKILLS & PROMPTS CONSISTENCY ────────────────────────────────

Write-Host "`n=== 2. Skills & Prompts Consistency ===" -ForegroundColor Cyan

$instructionsPath = "$repoRoot\.github\copilot-instructions.md"
$instructionsContent = Get-Content $instructionsPath -Raw

# Check all skills in .github/skills/ (excluding _template)
$skillFolders = Get-ChildItem "$repoRoot\.github\skills" -Directory | Where-Object { $_.Name -ne "_template" }
foreach ($skill in $skillFolders) {
    $skillFile = Join-Path $skill.FullName "SKILL.md"
    if (-not (Test-Path $skillFile)) {
        Fail "Skill folder '$($skill.Name)' has no SKILL.md"
    } else {
        # Check if skill is listed in copilot-instructions.md
        if ($instructionsContent -notmatch "skills/$($skill.Name)/") {
            Warn "Skill '$($skill.Name)' exists but not listed in copilot-instructions.md skills table"
        } else {
            Pass "Skill registered: $($skill.Name)"
        }

        # Validate frontmatter
        $skillContent = Get-Content $skillFile -Raw
        if ($skillContent -match '(?s)^[`]*skill\s*\n---\s*\n(.*?)\n---') {
            $frontmatter = $Matches[1]
            # Check for unquoted description with special chars
            if ($frontmatter -match 'description:\s*[^"''].*[|]') {
                Warn "Skill '$($skill.Name)' has unquoted description with special characters - may break YAML parser"
            }
            # Check valid category
            $validCategories = @("session", "work", "content", "research", "meta")
            if ($frontmatter -match 'perry-category:\s*(\S+)') {
                $cat = $Matches[1]
                if ($cat -notin $validCategories) {
                    Warn "Skill '$($skill.Name)' has unknown category: $cat"
                }
            }
        }
    }
}

# Check all prompt files
$promptFiles = Get-ChildItem "$repoRoot\.github\prompts" -File -Filter "*.prompt.md"
foreach ($prompt in $promptFiles) {
    $promptName = $prompt.BaseName -replace '\.prompt$', ''
    # Check if listed in workflow table
    if ($instructionsContent -notmatch "#$promptName") {
        Warn "Prompt file '$($prompt.Name)' not listed in copilot-instructions.md workflow table"
    } else {
        Pass "Prompt registered: $promptName"
    }

    # Validate frontmatter keys
    $promptContent = Get-Content $prompt.FullName -Raw
    if ($promptContent -match '(?s)^```prompt\s*\n---\s*\n(.*?)\n---' -or $promptContent -match '(?s)^---\s*\n(.*?)\n---') {
        $fm = $Matches[1]
        $validKeys = @("description", "agent", "model", "tools", "name", "argument-hint")
        $lines = $fm -split "`n"
        foreach ($line in $lines) {
            if ($line -match '^(\w[\w-]*):\s') {
                $key = $Matches[1]
                if ($key -notin $validKeys) {
                    Warn "Prompt '$promptName' has unexpected frontmatter key: '$key'"
                }
            }
        }
    }
}

# ─── 3. STATE FILE HEALTH ───────────────────────────────────────────

Write-Host "`n=== 3. State File Health ===" -ForegroundColor Cyan

$today = Get-Date
$stateFiles = @{
    "current.md"    = 7    # days threshold
    "goals.md"      = 30
}

foreach ($file in $stateFiles.Keys) {
    $path = "$repoRoot\state\$file"
    if (Test-Path $path) {
        $content = Get-Content $path -Raw
        if ($content -match 'Last updated:\s*(\d{4}-\d{2}-\d{2})') {
            $lastUpdated = [DateTime]::ParseExact($Matches[1], "yyyy-MM-dd", $null)
            $daysSince = ($today - $lastUpdated).Days
            $threshold = $stateFiles[$file]
            if ($daysSince -gt $threshold) {
                Warn "state/$file is stale: last updated $($Matches[1]) - $daysSince days ago, threshold: $threshold"
            } else {
                Pass "state/$file is fresh - $daysSince days old"
            }
        } else {
            Fail "state/$file has no 'Last updated:' date"
        }
    } else {
        Fail "state/$file does not exist"
    }
}

# Check for template placeholders
$todosContent = Get-Content "$repoRoot\state\todos.md" -Raw
if ($todosContent -match '\{\{') {
    Fail "state/todos.md contains unresolved template placeholders ({{...}})"
}

# ─── 4. REFERENCED FILES EXIST ──────────────────────────────────────

Write-Host "`n=== 4. Referenced Files Exist ===" -ForegroundColor Cyan

$mustExist = @(
    @{ Path = "state\log.md"; ReferencedBy = "content-shipped skill, end skill, perry skill" }
)

foreach ($item in $mustExist) {
    $fullPath = Join-Path $repoRoot $item.Path
    if (Test-Path $fullPath) {
        Pass "Referenced file exists: $($item.Path)"
    } else {
        Fail "Missing file: $($item.Path) - referenced by $($item.ReferencedBy)"
    }
}

# reports/ removed — weekly reports now go to sessions/{YYYY-MM}/

# ─── 5. SESSION LOG FORMAT ───────────────────────────────────────────

Write-Host "`n=== 5. Session Log Format ===" -ForegroundColor Cyan

# Scan session month folders recursively (sessions/YYYY-MM/*.md)
$sessionFiles = Get-ChildItem "$repoRoot\sessions" -Recurse -File -Filter "*.md" |
    Where-Object { $_.Name -ne "README.md" -and $_.Directory.Name -notmatch '^threads$' }
foreach ($session in $sessionFiles) {
    # Check filename format
    if ($session.Name -notmatch '^\d{4}-\d{2}-\d{2}\.md$') {
        Warn "Session file '$($session.Name)' doesn't match YYYY-MM-DD.md pattern"
    }
    # Check header format
    $firstLine = Get-Content $session.FullName -First 1
    if ($firstLine -notmatch '^# Session Log:') {
        Warn "Session file '$($session.Name)' doesn't start with '# Session Log:' header"
    } else {
        Pass "Session format OK: $($session.Name)"
    }
}

# Check thread file naming (threads live in sessions/YYYY-MM/threads/)
$threadFiles = Get-ChildItem "$repoRoot\sessions" -Recurse -Directory -Filter "threads" -ErrorAction SilentlyContinue |
    ForEach-Object { Get-ChildItem $_.FullName -File -Filter "*.md" -ErrorAction SilentlyContinue } |
    Where-Object { $_.Name -ne "README.md" }
foreach ($thread in $threadFiles) {
    if ($thread.Name -notmatch '^\d{4}-\d{2}-\d{2}-.+\.md$') {
        Warn "Thread file '$($thread.Name)' doesn't match YYYY-MM-DD-slug.md pattern"
    } else {
        Pass "Thread format OK: $($thread.Name)"
    }
}

# ─── 6. CROSS-REFERENCE CHECKS ──────────────────────────────────────

Write-Host "`n=== 6. Cross-Reference Checks ===" -ForegroundColor Cyan

# Check copilot-instructions.md documents both Update and Session formats
if ($instructionsContent -match 'Update:.*checkpoint' -and $instructionsContent -match 'Session:.*end') {
    Pass "Session log format: both Update (checkpoint) and Session (end) documented"
} elseif ($instructionsContent -match 'Session: \{time\}' -and -not ($instructionsContent -match 'Update:')) {
    Warn "copilot-instructions.md only documents Session format, not Update format used by checkpoint skill"
}

# ─── REPORT ──────────────────────────────────────────────────────────

$separator = "=" * 60
Write-Host "`n$separator" -ForegroundColor White
Write-Host "PERRY CONSISTENCY CHECK RESULTS" -ForegroundColor White
Write-Host ("=" * 60) -ForegroundColor White

Write-Host "`nPassed: $($script:passes.Count)" -ForegroundColor Green
foreach ($p in $script:passes) { Write-Host "  OK  $p" -ForegroundColor Green }

if ($script:warnings.Count -gt 0) {
    Write-Host "`nWarnings: $($script:warnings.Count)" -ForegroundColor Yellow
    foreach ($w in $script:warnings) { Write-Host "  WARN  $w" -ForegroundColor Yellow }
}

if ($script:errors.Count -gt 0) {
    Write-Host "`nErrors: $($script:errors.Count)" -ForegroundColor Red
    foreach ($e in $script:errors) { Write-Host "  FAIL  $e" -ForegroundColor Red }
}

Write-Host "`nTotal: $($script:passes.Count) passed, $($script:warnings.Count) warnings, $($script:errors.Count) errors`n"

if ($script:errors.Count -gt 0) { exit 1 } else { exit 0 }
