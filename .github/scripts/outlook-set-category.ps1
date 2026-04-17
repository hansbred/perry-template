<#
.SYNOPSIS
    Adds a Cust: category to an Outlook email by EntryID.

.DESCRIPTION
    Finds an email in Outlook by EntryID (and optional StoreID), adds the specified
    Cust: category, and saves. Used by Perry to auto-assign customer categories
    when inference confidence is high.

.PARAMETER EntryId
    The Outlook EntryID of the email.

.PARAMETER StoreId
    The Outlook StoreID (optional but recommended for reliability).

.PARAMETER CategoryName
    The full category name to add (e.g., "Cust:Fagron").

.PARAMETER DryRun
    Show what would happen without making changes.
#>

param(
    [Parameter(Mandatory)][string]$EntryId,
    [string]$StoreId,
    [Parameter(Mandatory)][string]$CategoryName,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

# Connect to Outlook
$outlook = $null
try {
    $outlook = [System.Runtime.InteropServices.Marshal]::GetActiveObject("Outlook.Application")
} catch {
    $outlook = New-Object -ComObject Outlook.Application
}
$namespace = $outlook.GetNamespace("MAPI")

# Find the item
$item = $null
try {
    if ($StoreId) {
        $item = $namespace.GetItemFromID($EntryId, $StoreId)
    } else {
        $item = $namespace.GetItemFromID($EntryId)
    }
} catch {
    Write-Host "[outlook-set-category] ERROR: Could not find item with EntryID: $EntryId"
    Write-Host "[outlook-set-category] $_"
    exit 1
}

if (-not $item) {
    Write-Host "[outlook-set-category] ERROR: Item not found."
    exit 1
}

# Get current categories and add the new one if not present
# Outlook COM uses ", " (comma-space) as category separator
$catSep = ", "

$currentCats = if ($item.Categories) { $item.Categories } else { "" }
[string[]]$catArray = if ($currentCats) {
    $currentCats -split ",\s*|;\s*" | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" }
} else {
    @()
}

if ($catArray -contains $CategoryName) {
    Write-Host "[outlook-set-category] Category '$CategoryName' already present on: $($item.Subject)"
    exit 0
}

$catArray += $CategoryName
$newCats = [string]::Join(", ", $catArray)

if ($DryRun) {
    Write-Host "[outlook-set-category] DRY RUN: Would set categories to '$newCats' on: $($item.Subject)"
    exit 0
}

$item.Categories = $newCats
$item.Save()

Write-Host "[outlook-set-category] Added '$CategoryName' to: $($item.Subject)"
Write-Host "[outlook-set-category] Categories now: $newCats"
