# DevPulse Manual Start Script
# Ye script 2 naye PowerShell windows kholega

Write-Host ""
Write-Host "DevPulse Manual Start" -ForegroundColor Cyan
Write-Host "=====================" -ForegroundColor Cyan
Write-Host ""

$root = "c:\Users\ashwi\workplace\kirocrew-workspace\dashboard_chat-4-1795356708\devpulse"

# Check Docker
Write-Host "Checking Docker..." -ForegroundColor Yellow
Set-Location $root
$dockerOutput = docker compose ps 2>&1
if ($dockerOutput -match "postgres.*Up" -and $dockerOutput -match "redis.*Up") {
    Write-Host "Docker chal raha hai" -ForegroundColor Green
} else {
    Write-Host "Docker start kar rahe hain..." -ForegroundColor Yellow
    docker compose up -d postgres redis
    Write-Host "10 seconds wait..." -ForegroundColor Yellow
    Start-Sleep -Seconds 10
}
Write-Host ""

# Start Backend
Write-Host "Backend window khol rahe hain..." -ForegroundColor Cyan
$backendScript = @"
Write-Host 'DevPulse Backend Starting...' -ForegroundColor Green
Write-Host ''
Set-Location '$root\backend'
npm run dev
"@

$backendScriptPath = Join-Path $env:TEMP "devpulse-backend.ps1"
$backendScript | Out-File -FilePath $backendScriptPath -Encoding UTF8

Start-Process powershell -ArgumentList "-NoExit", "-ExecutionPolicy", "Bypass", "-File", $backendScriptPath

Write-Host "Backend terminal khul gaya!" -ForegroundColor Green
Write-Host ""
Start-Sleep -Seconds 2

# Start Frontend
Write-Host "Frontend window khol rahe hain..." -ForegroundColor Cyan
$frontendScript = @"
Write-Host 'DevPulse Frontend Starting...' -ForegroundColor Green
Write-Host ''
Set-Location '$root\frontend'
npm run dev
"@

$frontendScriptPath = Join-Path $env:TEMP "devpulse-frontend.ps1"
$frontendScript | Out-File -FilePath $frontendScriptPath -Encoding UTF8

Start-Process powershell -ArgumentList "-NoExit", "-ExecutionPolicy", "Bypass", "-File", $frontendScriptPath

Write-Host "Frontend terminal khul gaya!" -ForegroundColor Green
Write-Host ""

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "2 terminals khul gaye!" -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Ab kya kare?" -ForegroundColor Yellow
Write-Host "1. Backend terminal: 'DevPulse API running' dikhe" -ForegroundColor Gray
Write-Host "2. Frontend terminal: 'Local: http://localhost:5173' dikhe" -ForegroundColor Gray
Write-Host "3. 30 seconds ruko" -ForegroundColor Gray
Write-Host "4. Browser kholo: http://localhost:5173" -ForegroundColor Gray
Write-Host ""
Write-Host "Press Enter to open browser..."
$null = Read-Host

Start-Process "http://localhost:5173"
Write-Host "Browser khul gaya!" -ForegroundColor Green
Write-Host ""
Write-Host "Agar kuch dikkat ho to MANUAL-START.md padho" -ForegroundColor Yellow
