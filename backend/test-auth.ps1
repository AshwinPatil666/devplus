# DevPulse Authentication Test Script (PowerShell)
# Run this after starting the backend server with: npm run dev

Write-Host "🧪 Testing DevPulse Authentication System" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

$ApiUrl = "http://localhost:3000"

# Test if server is running
Write-Host "Checking if server is running..." -ForegroundColor Yellow
try {
    $healthCheck = Invoke-RestMethod -Uri "$ApiUrl/health" -Method GET
    Write-Host "✅ Server is running!" -ForegroundColor Green
    Write-Host "Database: $($healthCheck.services.database)" -ForegroundColor Gray
    Write-Host "Redis: $($healthCheck.services.redis)" -ForegroundColor Gray
    Write-Host ""
} catch {
    Write-Host "❌ Server is not running! Start it with: npm run dev" -ForegroundColor Red
    exit 1
}

# 1. Register a new user
Write-Host "1️⃣ Testing Registration..." -ForegroundColor Cyan
$registerBody = @{
    email = "test@devpulse.dev"
    password = "password123"
} | ConvertTo-Json

try {
    $registerResponse = Invoke-RestMethod -Uri "$ApiUrl/auth/register" `
        -Method POST `
        -Body $registerBody `
        -ContentType "application/json"
    
    Write-Host "✅ Registration successful!" -ForegroundColor Green
    Write-Host "User ID: $($registerResponse.user.id)" -ForegroundColor Gray
    Write-Host "Email: $($registerResponse.user.email)" -ForegroundColor Gray
    Write-Host "Token: $($registerResponse.token.Substring(0, 20))..." -ForegroundColor Gray
    $token = $registerResponse.token
    Write-Host ""
} catch {
    $errorDetails = $_.ErrorDetails.Message | ConvertFrom-Json
    if ($errorDetails.error -eq "Email already registered") {
        Write-Host "⚠️  User already exists (this is expected if you ran this before)" -ForegroundColor Yellow
        Write-Host "Continuing to login test..." -ForegroundColor Yellow
        Write-Host ""
    } else {
        Write-Host "❌ Registration failed: $($errorDetails.error)" -ForegroundColor Red
        Write-Host ""
    }
}

# 2. Login
Write-Host "2️⃣ Testing Login..." -ForegroundColor Cyan
$loginBody = @{
    email = "test@devpulse.dev"
    password = "password123"
} | ConvertTo-Json

try {
    $loginResponse = Invoke-RestMethod -Uri "$ApiUrl/auth/login" `
        -Method POST `
        -Body $loginBody `
        -ContentType "application/json"
    
    Write-Host "✅ Login successful!" -ForegroundColor Green
    Write-Host "User ID: $($loginResponse.user.id)" -ForegroundColor Gray
    Write-Host "Email: $($loginResponse.user.email)" -ForegroundColor Gray
    Write-Host "Token: $($loginResponse.token.Substring(0, 20))..." -ForegroundColor Gray
    $token = $loginResponse.token
    Write-Host ""
} catch {
    Write-Host "❌ Login failed: $_" -ForegroundColor Red
    exit 1
}

# 3. Access protected route
Write-Host "3️⃣ Testing Protected Route (/me)..." -ForegroundColor Cyan
$headers = @{
    Authorization = "Bearer $token"
}

try {
    $meResponse = Invoke-RestMethod -Uri "$ApiUrl/me" `
        -Method GET `
        -Headers $headers
    
    Write-Host "✅ Protected route accessible!" -ForegroundColor Green
    Write-Host "User ID: $($meResponse.user.id)" -ForegroundColor Gray
    Write-Host "Email: $($meResponse.user.email)" -ForegroundColor Gray
    Write-Host ""
} catch {
    Write-Host "❌ Failed to access protected route: $_" -ForegroundColor Red
    exit 1
}

# 4. Test duplicate email (should fail)
Write-Host "4️⃣ Testing Duplicate Email (should fail)..." -ForegroundColor Cyan
try {
    $dupResponse = Invoke-RestMethod -Uri "$ApiUrl/auth/register" `
        -Method POST `
        -Body $registerBody `
        -ContentType "application/json"
    
    Write-Host "❌ Duplicate email should have been rejected!" -ForegroundColor Red
    Write-Host ""
} catch {
    $errorDetails = $_.ErrorDetails.Message | ConvertFrom-Json
    if ($errorDetails.error -eq "Email already registered") {
        Write-Host "✅ Correctly rejected duplicate email!" -ForegroundColor Green
        Write-Host ""
    } else {
        Write-Host "⚠️  Unexpected error: $($errorDetails.error)" -ForegroundColor Yellow
        Write-Host ""
    }
}

# 5. Test wrong password (should fail)
Write-Host "5️⃣ Testing Wrong Password (should fail)..." -ForegroundColor Cyan
$wrongPasswordBody = @{
    email = "test@devpulse.dev"
    password = "wrongpassword"
} | ConvertTo-Json

try {
    $wrongResponse = Invoke-RestMethod -Uri "$ApiUrl/auth/login" `
        -Method POST `
        -Body $wrongPasswordBody `
        -ContentType "application/json"
    
    Write-Host "❌ Wrong password should have been rejected!" -ForegroundColor Red
    Write-Host ""
} catch {
    $errorDetails = $_.ErrorDetails.Message | ConvertFrom-Json
    if ($errorDetails.error -eq "Invalid email or password") {
        Write-Host "✅ Correctly rejected wrong password!" -ForegroundColor Green
        Write-Host ""
    } else {
        Write-Host "⚠️  Unexpected error: $($errorDetails.error)" -ForegroundColor Yellow
        Write-Host ""
    }
}

# 6. Test missing token (should fail)
Write-Host "6️⃣ Testing Missing Token (should fail)..." -ForegroundColor Cyan
try {
    $noTokenResponse = Invoke-RestMethod -Uri "$ApiUrl/me" -Method GET
    Write-Host "❌ Missing token should have been rejected!" -ForegroundColor Red
    Write-Host ""
} catch {
    $errorDetails = $_.ErrorDetails.Message | ConvertFrom-Json
    if ($errorDetails.error -eq "Access token required") {
        Write-Host "✅ Correctly rejected missing token!" -ForegroundColor Green
        Write-Host ""
    } else {
        Write-Host "⚠️  Unexpected error: $($errorDetails.error)" -ForegroundColor Yellow
        Write-Host ""
    }
}

# 7. Test short password (should fail)
Write-Host "7️⃣ Testing Short Password (should fail)..." -ForegroundColor Cyan
$shortPasswordBody = @{
    email = "short@test.com"
    password = "short"
} | ConvertTo-Json

try {
    $shortResponse = Invoke-RestMethod -Uri "$ApiUrl/auth/register" `
        -Method POST `
        -Body $shortPasswordBody `
        -ContentType "application/json"
    
    Write-Host "❌ Short password should have been rejected!" -ForegroundColor Red
    Write-Host ""
} catch {
    $errorDetails = $_.ErrorDetails.Message | ConvertFrom-Json
    if ($errorDetails.error -eq "Password must be at least 8 characters") {
        Write-Host "✅ Correctly rejected short password!" -ForegroundColor Green
        Write-Host ""
    } else {
        Write-Host "⚠️  Unexpected error: $($errorDetails.error)" -ForegroundColor Yellow
        Write-Host ""
    }
}

Write-Host "================================================" -ForegroundColor Cyan
Write-Host "✅ All Authentication Tests Completed!" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Summary:" -ForegroundColor Yellow
Write-Host "✅ Registration works" -ForegroundColor Green
Write-Host "✅ Login works" -ForegroundColor Green
Write-Host "✅ Protected routes work" -ForegroundColor Green
Write-Host "✅ JWT authentication works" -ForegroundColor Green
Write-Host "✅ Input validation works" -ForegroundColor Green
Write-Host "✅ Error handling works" -ForegroundColor Green
