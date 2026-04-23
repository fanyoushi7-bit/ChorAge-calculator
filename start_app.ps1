# PowerShell helper to launch backend (FastAPI) and frontend (static HTTP server)
param(
    [int]$ApiPort = 8000,
    [int]$FrontendPort = 5500
)

$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$backendDir = Join-Path $repoRoot "backend"
$frontendDir = Join-Path $repoRoot "frontend"

Write-Host "BioAge Calculator root: $repoRoot" -ForegroundColor Cyan
Write-Host "Backend port: $ApiPort, Frontend port: $FrontendPort"
Write-Host "If no private assets are configured, the app will run in public demo mode." -ForegroundColor Yellow

if (-not (Get-Command python -ErrorAction SilentlyContinue)) {
    Write-Error "Python not found in PATH."
    exit 1
}
if (-not (Test-Path (Join-Path $backendDir "app.py"))) {
    Write-Error "Cannot find backend/app.py. Please run from repo root."
    exit 1
}
if (-not (Test-Path (Join-Path $frontendDir "index.html"))) {
    Write-Error "Cannot find frontend/index.html. Please check directory structure."
    exit 1
}

# launch FastAPI in dedicated PowerShell window
$backendCmd = "Set-Location `"$backendDir`"; uvicorn app:app --reload --host 127.0.0.1 --port $ApiPort"
Start-Process powershell -ArgumentList "-NoExit", "-Command", $backendCmd
Write-Host "Backend started. Visit http://127.0.0.1:$ApiPort/docs to verify." -ForegroundColor Green

# launch static server for frontend
$frontendCmd = "Set-Location `"$frontendDir`"; python -m http.server $FrontendPort"
Start-Process powershell -ArgumentList "-NoExit", "-Command", $frontendCmd
Write-Host "Frontend started. Open http://127.0.0.1:$FrontendPort/index.html" -ForegroundColor Green

# Automatically open the browser
Start-Sleep -Seconds 2  # Give the server a moment to start
Start-Process "http://127.0.0.1:$FrontendPort/index.html"

Write-Host "Customize ports with: powershell -ExecutionPolicy Bypass -File start_app.ps1 -ApiPort 8001 -FrontendPort 5600" -ForegroundColor Yellow
