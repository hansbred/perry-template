# Perry Extended Audit Checks
# Checks NOT covered by check-consistency.ps1 or audit-customer-folders.py:
#   1. Bidirectional Related links
#   2. Knowledge note atomicity (Customer Applications section)
#   3. Orphaned files in knowledge/ and reference/projects/
#   4. Stale README entries (links to nonexistent files)
#
# Outputs JSON to stdout for agent consumption.
# Usage: & ".github/scripts/run-audit.ps1"

$ErrorActionPreference = "Continue"
# Scripts live in .github/scripts/ — repo root is two levels up
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$findings = [System.Collections.ArrayList]::new()

function Add-Finding {
    param(
        [string]$Category,
        [string]$Severity,
        [string]$Path,
        [string]$Message,
        [bool]$Fixable = $false,
        [string]$FixAction = ""
    )
    [void]$findings.Add(@{
        category  = $Category
        severity  = $Severity
        path      = $Path
        message   = $Message
        fixable   = $Fixable
        fixAction = $FixAction
    })
}

# ─── 1. BIDIRECTIONAL RELATED LINKS ─────────────────────────────────

$contentDirs = [System.Collections.ArrayList]::new()
[void]$contentDirs.Add("$repoRoot\knowledge")

Get-ChildItem "$repoRoot\reference\projects" -Directory -ErrorAction SilentlyContinue | ForEach-Object {
    [void]$contentDirs.Add($_.FullName)
}
Get-ChildItem "$repoRoot\reference\customers" -Directory -ErrorAction SilentlyContinue | ForEach-Object {
    [void]$contentDirs.Add($_.FullName)
}

# Build map: relative-path -> list of relative paths linked in Related section
$relatedLinks = @{}

foreach ($dir in $contentDirs) {
    Get-ChildItem $dir -File -Filter "*.md" -ErrorAction SilentlyContinue | ForEach-Object {
        $filePath = $_.FullName
        $relPath = $filePath.Replace("$repoRoot\", "").Replace("\", "/")
        $content = Get-Content $filePath -Raw -ErrorAction SilentlyContinue
        if (-not $content) { return }

        # Match ## Related section (capture until next ## or end of file)
        if ($content -match '(?ms)^##\s+Related\s*\r?\n(.*?)(?=\r?\n##\s|\z)') {
            $relatedSection = $Matches[1]
            $links = [regex]::Matches($relatedSection, '\[.*?\]\(([^)]+)\)')
            $linkedFiles = @()
            foreach ($link in $links) {
                $target = $link.Groups[1].Value
                if ($target.StartsWith("http") -or $target.StartsWith("#")) { continue }
                # Remove any anchor fragments
                $target = $target -replace '#.*$', ''
                if (-not $target) { continue }
                # Resolve relative path
                try {
                    $targetFull = [System.IO.Path]::GetFullPath((Join-Path (Split-Path $filePath) $target))
                    $targetRel = $targetFull.Replace("$repoRoot\", "").Replace("\", "/")
                    $linkedFiles += $targetRel
                } catch {
                    # Skip malformed paths
                }
            }
            $relatedLinks[$relPath] = $linkedFiles
        }
    }
}

# Check bidirectionality — only for content files (skip sessions/, state/, .github/)
$nonContentPrefixes = @("sessions/", "state/", ".github/", "inbox/", "outbox/")

# Hub files are navigational indexes — exempt from backlink-back requirements
# They get referenced by many leaf files; expecting them to link back to every leaf is noise.
$hubPatterns = @(
    '-context\.md$',
    '-threads\.md$',
    '-decisions\.md$',
    '-full-context\.md$',
    '-full-context\.md$',
    'map-[^/]+\.md$',
    '-map-[^/]+\.md$',
    '-support-ticket-process\.md$'
)

function Test-HubFile([string]$path) {
    foreach ($pattern in $hubPatterns) {
        if ($path -match $pattern) { return $true }
    }
    return $false
}

foreach ($source in $relatedLinks.Keys) {
    foreach ($target in $relatedLinks[$source]) {
        # Skip targets that aren't content files
        $isNonContent = $false
        foreach ($prefix in $nonContentPrefixes) {
            if ($target.StartsWith($prefix)) { $isNonContent = $true; break }
        }
        if ($isNonContent) { continue }

        # Skip directories (no file extension)
        if ($target -notmatch '\.\w+$') { continue }

        # Skip README.md files — they're indexes, not content
        if ($target -match '(^|/)README\.md$') { continue }

        # Detect absolute paths as errors (path resolution bug in source file)
        if ($target -match '^[A-Z]:[\\/]') {
            Add-Finding -Category "related-links" -Severity "error" `
                -Path $source `
                -Message "Related section contains absolute path '$target' — should be relative" `
                -Fixable $false
            continue
        }

        $targetFull = Join-Path $repoRoot ($target.Replace("/", "\"))
        if (-not (Test-Path $targetFull)) {
            Add-Finding -Category "related-links" -Severity "warning" `
                -Path $source `
                -Message "Related section links to '$target' which doesn't exist" `
                -Fixable $false
            continue
        }

        # Skip hub files from backlink requirements
        if (Test-HubFile $target) { continue }

        if ($relatedLinks.ContainsKey($target)) {
            if ($source -notin $relatedLinks[$target]) {
                Add-Finding -Category "related-links" -Severity "warning" `
                    -Path $target `
                    -Message "Linked from '$source' Related section but doesn't link back" `
                    -Fixable $true -FixAction "add-backlink"
            }
        } else {
            Add-Finding -Category "related-links" -Severity "warning" `
                -Path $target `
                -Message "Linked from '$source' but has no Related section" `
                -Fixable $true -FixAction "add-related-section"
        }
    }
}

# ─── 2. KNOWLEDGE ATOMICITY ─────────────────────────────────────────

Get-ChildItem "$repoRoot\knowledge" -File -Filter "*.md" -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -ne "README.md" } |
    ForEach-Object {
        $content = Get-Content $_.FullName -Raw -ErrorAction SilentlyContinue
        $relPath = $_.FullName.Replace("$repoRoot\", "").Replace("\", "/")

        if ($content -notmatch '##\s+Customer Applications') {
            Add-Finding -Category "knowledge-atomicity" -Severity "warning" `
                -Path $relPath `
                -Message "Missing '## Customer Applications' section" `
                -Fixable $true -FixAction "add-customer-applications-section"
        } elseif ($content -match '(?ms)##\s+Customer Applications\s*\r?\n(.*?)(?=\r?\n##\s|\z)') {
            $section = $Matches[1].Trim()
            if ($section.Length -lt 10) {
                Add-Finding -Category "knowledge-atomicity" -Severity "info" `
                    -Path $relPath `
                    -Message "Customer Applications section appears empty" `
                    -Fixable $false
            }
        }
    }

# ─── 3. ORPHANED FILES (knowledge/, reference/projects/) ──

$foldersToCheck = [System.Collections.ArrayList]::new()
[void]$foldersToCheck.Add("$repoRoot\knowledge")
Get-ChildItem "$repoRoot\reference\projects" -Directory -ErrorAction SilentlyContinue | ForEach-Object {
    [void]$foldersToCheck.Add($_.FullName)
}

foreach ($folder in $foldersToCheck) {
    $readmePath = Join-Path $folder "README.md"
    if (-not (Test-Path $readmePath)) { continue }

    $readmeContent = Get-Content $readmePath -Raw
    $mdFiles = Get-ChildItem $folder -File -Filter "*.md" -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -ne "README.md" }

    foreach ($file in $mdFiles) {
        if ($readmeContent -notmatch [regex]::Escape($file.Name)) {
            $relPath = $file.FullName.Replace("$repoRoot\", "").Replace("\", "/")
            $folderName = Split-Path $folder -Leaf
            Add-Finding -Category "orphaned-file" -Severity "warning" `
                -Path $relPath `
                -Message "Not listed in $folderName/README.md" `
                -Fixable $true -FixAction "add-to-readme"
        }
    }
}

# ─── 4. STALE README ENTRIES ────────────────────────────────────────

$readmeFiles = [System.Collections.ArrayList]::new()

foreach ($path in @(
    "$repoRoot\knowledge\README.md",
    "$repoRoot\content\README.md"
)) {
    if (Test-Path $path) { [void]$readmeFiles.Add($path) }
}

Get-ChildItem "$repoRoot\reference\projects" -Directory -ErrorAction SilentlyContinue | ForEach-Object {
    $rp = Join-Path $_.FullName "README.md"
    if (Test-Path $rp) { [void]$readmeFiles.Add($rp) }
}
Get-ChildItem "$repoRoot\reference\customers" -Directory -ErrorAction SilentlyContinue | ForEach-Object {
    $rp = Join-Path $_.FullName "README.md"
    if (Test-Path $rp) { [void]$readmeFiles.Add($rp) }
}

foreach ($readmePath in $readmeFiles) {
    $readmeContent = Get-Content $readmePath -Raw
    $readmeDir = Split-Path $readmePath

    $links = [regex]::Matches($readmeContent, '\[.*?\]\(([^)]+)\)')
    foreach ($link in $links) {
        $target = $link.Groups[1].Value
        if ($target.StartsWith("http") -or $target.StartsWith("#")) { continue }
        # Remove anchor fragments
        $cleanTarget = $target -replace '#.*$', ''
        if (-not $cleanTarget) { continue }
        $targetFull = Join-Path $readmeDir $cleanTarget
        if (-not (Test-Path $targetFull)) {
            $relPath = $readmePath.Replace("$repoRoot\", "").Replace("\", "/")
            Add-Finding -Category "stale-readme" -Severity "error" `
                -Path $relPath `
                -Message "Links to '$target' which doesn't exist" `
                -Fixable $true -FixAction "remove-stale-entry"
        }
    }
}

# ─── OUTPUT ──────────────────────────────────────────────────────────

$report = @{
    timestamp = (Get-Date).ToUniversalTime().ToString("o")
    findings  = @($findings)
    summary   = @{
        total    = $findings.Count
        errors   = @($findings | Where-Object { $_.severity -eq "error" }).Count
        warnings = @($findings | Where-Object { $_.severity -eq "warning" }).Count
        info     = @($findings | Where-Object { $_.severity -eq "info" }).Count
        fixable  = @($findings | Where-Object { $_.fixable -eq $true }).Count
    }
}

$report | ConvertTo-Json -Depth 10
