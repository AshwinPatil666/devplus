# Simple Start - No Nodemon
Write-Host "DevPulse Simple Start (No Nodemon)" -ForegroundColor Cyan
Write-Host ""

$root = "c:\Users\ashwi\workplace\kirocrew-workspace\dashboard_chat-4-1795356708\devpulse"

# Check Docker
Write-Host "Docker check..." -ForegroundColor Yellow
docker compose ps | Select-String "postgres.*Up","redis.*Up"
Write-Host ""

# Backend
Write-Host "Backend terminal khol rahe hain..." -ForegroundColor Cyan
$backendCmd = @"
Write-Host 'Backend Starting (Simple Mode)' -ForegroundColor Green
Set-Location '$root\backend'
node start-simple.js
"@

$backendFile = Join-Path $env:TEMP "backend-simple.ps1"
$backendCmd | Out-File $backendFile -Encoding UTF8
Start-Process powershell -ArgumentList "-NoExit","-ExecutionPolicy","Bypass","-File",$backendFile

Write-Host "Backend window khul gaya" -ForegroundColor Green
Start-Sleep -Seconds 2

# Frontend
Write-Host "Frontend terminal khol rahe hain..." -ForegroundColor Cyan
$frontendCmd = @"
Write-Host 'Frontend Starting' -ForegroundColor Green
Set-Location '$root\frontend'
npm run dev
"@

$frontendFile = Join-Path $env:TEMP "frontend-simple.ps1"
$frontendCmd | Out-File $frontendFile -Encoding UTF8
Start-Process powershell -ArgumentList "-NoExit","-ExecutionPolicy","Bypass","-File",$frontendFile

Write-Host "Frontend window khul gaya" -ForegroundColor Green
Write-Host ""

Write-Host "Done!" -ForegroundColor Green
Write-Host "30 seconds ruko, phir browser kholo: http://localhost:5173" -ForegroundColor Yellow
Write-Host ""
Write-Host "Press Enter for browser..."
$null = Read-Host

Start-Process "http://localhost:5173"
Write-Host "Browser khul gaya!" -ForegroundColor Green
