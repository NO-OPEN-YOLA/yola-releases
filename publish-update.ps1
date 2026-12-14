#!/usr/bin/env pwsh
# Publica el feed de autoupdate de YOLA (latest.json) para un release de GitHub.
# Uso: ./publish-update.ps1 -Version 0.1.6 -Notes "lo nuevo..." -AssetsDir ./artefactos
# Subí a mano los instaladores + este latest.json al release de yola-releases.
# El secreto TAURI_SIGNING_PRIVATE_KEY vive en GitHub (CI) o ~/.tauri/yola.key (local).
param(
  [Parameter(Mandatory = $true)][string]$Version,
  [string]$Notes = "",
  [string]$AssetsDir = ".",
  [string]$Repo = "NO-OPEN-YOLA/yola-releases"
)
$ErrorActionPreference = "Stop"
$base = "https://github.com/$Repo/releases/download/v$Version"
$msi = Get-ChildItem (Join-Path $AssetsDir "*.msi") | Select-Object -First 1
$nsis = Get-ChildItem (Join-Path $AssetsDir "*setup.exe") | Select-Object -First 1
if (-not $msi -or -not $nsis) { throw "faltan .msi o *setup.exe en $AssetsDir" }
$msiSig = Get-Content ($msi.FullName + ".sig") -Raw
$nsisSig = Get-Content ($nsis.FullName + ".sig") -Raw
$feed = [ordered]@{
  version = $Version
  notes = $Notes
  pub_date = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
  platforms = [ordered]@{
    "windows-x86_64" = [ordered]@{
      signature = $nsisSig.Trim()
      url = "$base/$($nsis.Name)"
    }
  }
}
$msiNote = "MSI sin autoupdate diferencial (instalador completo): $($msi.Name)"
$out = Join-Path $AssetsDir "latest.json"
$feed | ConvertTo-Json -Depth 5 | Set-Content $out -Encoding UTF8
Write-Host "latest.json listo en $out"
Write-Host "MSi: $($msi.Name) (firma .sig incluida)"
