# DevPulse - Start Everything
Write-Host "Starting DevPulse..." -ForegroundColor Cyan
Write-Host ""

$root = "c:\Users\ashwi\workplace\kirocrew-workspace\dashboard_chat-4-1795356708\devpulse"

# Check Docker
Write-Host "Checking Docker..." -ForegroundColor Yellow
docker compose ps
Write-Host ""

# Start Backend
Write-Host "Starting Backend..." -ForegroundColor Yellow
$backendPath = Join-Path $root "backend"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$backendPath'; npm run dev"
Write-Host "Backend starting in new window" -ForegroundColor Green
Write-Host ""

# Wait
Start-Sleep -Seconds 3

# Start Frontend
Write-Host "Starting Frontend..." -ForegroundColor Yellow
$frontendPath = Join-Path $root "frontend"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$frontendPath'; npm run dev"
Write-Host "Frontend starting in new window" -ForegroundColor Green
Write-Host ""

Write-Host "Services:" -ForegroundColor Cyan
Write-Host "  Backend:  http://localhost:3000" -ForegroundColor Gray
Write-Host "  Frontend: http://localhost:5173" -ForegroundColor Gray
Write-Host ""
Write-Host "Wait 30 seconds then open: http://localhost:5173" -ForegroundColor Yellow
Write-Host ""
Write-Host "Press Enter to open browser now..."
$null = Read-Host

Start-Process "http://localhost:5173"
Write-Host "Browser opened!" -ForegroundColor Green
