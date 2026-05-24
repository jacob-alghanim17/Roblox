# serve-rojo.ps1 — safely start Rojo (checks port 34872 first)
param(
    [switch]$Restart
)

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path $PSScriptRoot -Parent
$RojoExe = Join-Path $PSScriptRoot "rojo.exe"
$ProjectFile = Join-Path $ProjectRoot "default.project.json"
$Port = 34872

$connections = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue

if ($connections) {
    $ownerPid = $connections[0].OwningProcess

    if ($Restart) {
        Stop-Process -Id $ownerPid -Force -ErrorAction SilentlyContinue
        Start-Sleep -Milliseconds 500
    }
    else {
        Write-Host ""
        Write-Host "Rojo is ALREADY running on localhost:$Port (PID $ownerPid)." -ForegroundColor Yellow
        Write-Host "In Studio: Plugins -> Rojo -> Connect to localhost:$Port" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "To restart fresh, run:" -ForegroundColor Gray
        Write-Host "  .\tools\serve-rojo.ps1 -Restart" -ForegroundColor Gray
        Write-Host ""
        exit 0
    }
}

Write-Host "Starting Rojo on localhost:$Port ..."
Write-Host "(Leave this window open while you work in Studio.)" -ForegroundColor Gray
Set-Location $ProjectRoot
& $RojoExe serve $ProjectFile
