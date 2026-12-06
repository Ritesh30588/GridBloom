param(
    [Parameter(Mandatory = $true)]
    [string]$Version,

    [Parameter(Mandatory = $true)]
    [int]$Code,

    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

if ($Version -notmatch '^\d+\.\d+\.\d+$') {
    throw "Version '$Version' invalid. Use format 1.2.0"
}
if ($Code -lt 1) {
    throw "Version code must be 1 or higher."
}

$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$changed = 0

function Update-GridBloomFile {
    param(
        [string]$RelativePath,
        [string]$Pattern,
        [string]$Replacement,
        [string]$Label
    )

    $fullPath = Join-Path $root $RelativePath
    if (-not (Test-Path $fullPath)) {
        throw "Missing file: $fullPath"
    }

    $text = [System.IO.File]::ReadAllText($fullPath)
    $regex = New-Object System.Text.RegularExpressions.Regex(
        $Pattern,
        [System.Text.RegularExpressions.RegexOptions]::Multiline
    )
    $matchCount = $regex.Matches($text).Count
    if ($matchCount -ne 1) {
        throw "$Label : expected exactly 1 match in $RelativePath, found $matchCount"
    }

    $newText = $regex.Replace($text, $Replacement, 1)
    if ($newText -eq $text) {
        Write-Host ("  no change  " + $RelativePath)
        return
    }

    if (-not $DryRun) {
        [System.IO.File]::WriteAllText($fullPath, $newText, $utf8)
    }
    Write-Host ("  updated    " + $RelativePath)
    $script:changed++
}

Write-Host ""
Write-Host "GridBloom version bump -> v$Version (code $Code)"
if ($DryRun) {
    Write-Host "DRY RUN: no files will be written."
}
Write-Host ""

Update-GridBloomFile `
    -RelativePath "project.godot" `
    -Pattern 'config/version="[0-9]+\.[0-9]+\.[0-9]+"' `
    -Replacement ('config/version="' + $Version + '"') `
    -Label "project.godot config/version"

Update-GridBloomFile `
    -RelativePath "export_presets.cfg" `
    -Pattern 'version/name="[0-9]+\.[0-9]+\.[0-9]+"' `
    -Replacement ('version/name="' + $Version + '"') `
    -Label "export_presets.cfg version/name"

Update-GridBloomFile `
    -RelativePath "export_presets.cfg" `
    -Pattern '^version/code=\d+' `
    -Replacement ('version/code=' + $Code) `
    -Label "export_presets.cfg version/code"

Update-GridBloomFile `
    -RelativePath "scenes/Home.tscn" `
    -Pattern '(text = "v)[0-9]+\.[0-9]+\.[0-9]+' `
    -Replacement ('${1}' + $Version) `
    -Label "Home.tscn VersionLabel"

Update-GridBloomFile `
    -RelativePath "README.md" `
    -Pattern '(\*\*Version )[0-9]+\.[0-9]+\.[0-9]+' `
    -Replacement ('${1}' + $Version) `
    -Label "README.md version heading"

Write-Host ""
if ($DryRun) {
    Write-Host "Dry run complete. Files changed would be: $changed"
} else {
    Write-Host "Done. Files changed: $changed"
}
Write-Host ""
Write-Host "Reminders:"
Write-Host "  - Theme text/assets alag se check karo (Christmas vs Classic)."
Write-Host "  - Tests chalao, phir commit + tag + push."
Write-Host "  - Play Store version code kabhi reuse mat karo."
Write-Host ""
