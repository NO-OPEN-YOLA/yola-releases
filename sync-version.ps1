param(
    [Parameter(Mandatory=$true)]
    [string]$Version
)

$ErrorActionPreference = "Stop"
$root = "D:\Workspace Miaw\CUERPOS_YOLA"

$repos = @{
    # Rust
    "$root\yola-core\Cargo.toml" = 'version = "\d+\.\d+\.\d+"'
    "$root\yola-daemon\Cargo.toml" = 'version = "\d+\.\d+\.\d+"'
    "$root\yola-agent-runtime\Cargo.toml" = 'version = "\d+\.\d+\.\d+"'
    "$root\yola-tui\Cargo.toml" = 'version = "\d+\.\d+\.\d+"'
    "$root\yola-android\daemon\Cargo.toml" = 'version = "\d+\.\d+\.\d+"'
    "$root\yola-desktop\src-tauri\Cargo.toml" = 'version = "\d+\.\d+\.\d+"'
    # JS/TS
    "$root\yola-desktop\package.json" = '"version": "\d+\.\d+\.\d+"'
    "$root\yola-desktop\src-tauri\tauri.conf.json" = '"version": "\d+\.\d+\.\d+"'
    "$root\yola-client-ts\package.json" = '"version": "\d+\.\d+\.\d+"'
    "$root\yola-client-ts\jsr.json" = '"version": "\d+\.\d+\.\d+"'
    "$root\yola-api\package.json" = '"version": "\d+\.\d+\.\d+"'
    "$root\yola-cli\package.json" = '"version": "\d+\.\d+\.\d+"'
    "$root\yola-cli\jsr.json" = '"version": "\d+\.\d+\.\d+"'
    "$root\si-yola\package.json" = '"version": "\d+\.\d+\.\d+"'
}

Write-Host "🐱 Sincronizando versiones a $Version..." -ForegroundColor Magenta

foreach ($file in $repos.Keys) {
    if (-not (Test-Path $file)) {
        Write-Host "  SKIP: $file (no existe)" -ForegroundColor Yellow
        continue
    }
    $pattern = $repos[$file]
    $content = Get-Content $file -Raw
    $newContent = $content -replace $pattern, ($pattern -replace '\\d\+\\\.\\d\+\\\.\\d\+', $Version)
    if ($newContent -ne $content) {
        Set-Content $file -Value $newContent -NoNewline
        Write-Host "  ✓ $file" -ForegroundColor Green
    } else {
        Write-Host "  = $file (ya en $Version)" -ForegroundColor Gray
    }
}

Write-Host "`nListo. Commiteá los cambios con: git add -A && git commit -m 'chore: bump v$Version'" -ForegroundColor Green
