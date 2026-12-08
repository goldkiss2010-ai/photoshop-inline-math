# Experimental manual-assisted driver; no COM, no automatic font deletion.
# Run only with a disposable test PSD and the V1/V2 test OTFs.
param(
    [ValidateSet("1", "2")]
    [string]$Version,
    [string]$FontRoot = "$env:TEMP\PaperMathFontTest",
    [switch]$UseExperimentalUXP
)
$ErrorActionPreference = "Stop"
if (-not $Version) { $Version = Read-Host "Install version (1 or 2)" }
if ($Version -notin @("1","2")) { throw "Invalid version" }
$font = Join-Path $FontRoot "V$Version.otf"
$missing = Join-Path $PSScriptRoot "InvokeMissingFonts.psjs"
$refresh = Join-Path $PSScriptRoot "RefreshAllText.jsx"
if ($UseExperimentalUXP) {
    $refresh = Join-Path $PSScriptRoot "RefreshAllText.psjs"
    Write-Warning "UXP refresh is untested."
}
foreach ($path in @($font, $missing, $refresh)) {
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "File not found: $path"
    }
}
if (-not (Get-Process Photoshop -ErrorAction SilentlyContinue)) {
    throw "Photoshop is not running."
}
if ((Read-Host "Only a disposable test PSD is open, and both OTF originals are retained? (y/n)") -ne "y") { return }

Write-Host "[1/4] Uninstall only Paper Math Refresh Test"
Start-Process "ms-settings:fonts"
if ((Read-Host "Old test font uninstalled? (y/n)") -ne "y") { return }

Write-Host "[2/4] Run missing-font command in Photoshop"
Set-Clipboard -Value $missing
Write-Host "File > Scripts > Browse, paste path: $missing"
Write-Host "If a replacement dialog opens, close without replacing."
if ((Read-Host "Script completed without replacement? (y/n)") -ne "y") {
    Write-Warning "Font may be absent. Reinstall the original OTF manually before retrying."
    return
}

Write-Host "[3/4] Install replacement test font"
Start-Process $font
if ((Read-Host "Installation completed? (y/n)") -ne "y") {
    Write-Warning "Font may be absent. Reinstall original OTF manually before retrying."
    return
}

Write-Host "[4/4] Refresh text layers in Photoshop"
Set-Clipboard -Value $refresh
Write-Host "File > Scripts > Browse, paste path: $refresh"
if ((Read-Host "All layers visually verified and no failures? (y/n)") -ne "y") {
    Write-Warning "Do not assume success; inspect all text layers before saving."
    return
}
Write-Host "User confirmed visual refresh. No automatic validation was performed."
