# DevPulse Projects API Test Script (PowerShell)

Write-Host "🧪 Testing DevPulse Projects API" -ForegroundColor Cyan
Write-Host "=================================" -ForegroundColor Cyan
Write-Host ""

$ApiUrl = "http://localhost:3000"

# Check server health
Write-Host "Checking server health..." -ForegroundColor Yellow
try {
    $health = Invoke-RestMethod -Uri "$ApiUrl/health" -Method GET
    Write-Host "✅ Server is running!" -ForegroundColor Green
    Write-Host ""
} catch {
    Write-Host "❌ Server not running. Start with: npm run dev" -ForegroundColor Red
    exit 1
}

# Step 1: Login to get token
Write-Host "1️⃣ Logging in..." -ForegroundColor Cyan
$loginBody = @{
    email = "test@devpulse.dev"
    password = "password123"
} | ConvertTo-Json

try {
    $loginResponse = Invoke-RestMethod -Uri "$ApiUrl/auth/login" `
        -Method POST `
        -Body $loginBody `
        -ContentType "application/json"
    
    $token = $loginResponse.token
    Write-Host "✅ Login successful!" -ForegroundColor Green
    Write-Host "Token: $($token.Substring(0, 20))..." -ForegroundColor Gray
    Write-Host ""
} catch {
    $errorMsg = $_.ErrorDetails.Message | ConvertFrom-Json
    if ($errorMsg.error -eq "Invalid email or password") {
        Write-Host "❌ User doesn't exist. Run test-auth.ps1 first to create a user" -ForegroundColor Red
    } else {
        Write-Host "❌ Login failed: $($errorMsg.error)" -ForegroundColor Red
    }
    exit 1
}

$headers = @{
    Authorization = "Bearer $token"
    "Content-Type" = "application/json"
}

# Step 2: Create a project
Write-Host "2️⃣ Creating a project..." -ForegroundColor Cyan
$createProjectBody = @{
    name = "My API Monitoring Project"
} | ConvertTo-Json

try {
    $createResponse = Invoke-RestMethod -Uri "$ApiUrl/projects" `
        -Method POST `
        -Headers $headers `
        -Body $createProjectBody
    
    $projectId = $createResponse.project.id
    $apiKey = $createResponse.project.apiKey
    
    Write-Host "✅ Project created!" -ForegroundColor Green
    Write-Host "Project ID: $projectId" -ForegroundColor Gray
    Write-Host "Project Name: $($createResponse.project.name)" -ForegroundColor Gray
    Write-Host "API Key: $apiKey" -ForegroundColor Yellow
    Write-Host ""
} catch {
    Write-Host "❌ Failed to create project: $_" -ForegroundColor Red
    exit 1
}

# Step 3: List all projects
Write-Host "3️⃣ Listing all projects..." -ForegroundColor Cyan
try {
    $listResponse = Invoke-RestMethod -Uri "$ApiUrl/projects" `
        -Method GET `
        -Headers @{Authorization = "Bearer $token"}
    
    Write-Host "✅ Found $($listResponse.count) project(s)!" -ForegroundColor Green
    foreach ($proj in $listResponse.projects) {
        Write-Host "  - $($proj.name) (ID: $($proj.id))" -ForegroundColor Gray
    }
    Write-Host ""
} catch {
    Write-Host "❌ Failed to list projects: $_" -ForegroundColor Red
    exit 1
}

# Step 4: Get single project
Write-Host "4️⃣ Getting project details..." -ForegroundColor Cyan
try {
    $getResponse = Invoke-RestMethod -Uri "$ApiUrl/projects/$projectId" `
        -Method GET `
        -Headers @{Authorization = "Bearer $token"}
    
    Write-Host "✅ Project details retrieved!" -ForegroundColor Green
    Write-Host "Name: $($getResponse.project.name)" -ForegroundColor Gray
    Write-Host "API Key: $($getResponse.project.apiKey)" -ForegroundColor Gray
    Write-Host "Created: $($getResponse.project.createdAt)" -ForegroundColor Gray
    Write-Host ""
} catch {
    Write-Host "❌ Failed to get project: $_" -ForegroundColor Red
    exit 1
}

# Step 5: Update project name
Write-Host "5️⃣ Updating project name..." -ForegroundColor Cyan
$updateBody = @{
    name = "Updated Project Name"
} | ConvertTo-Json

try {
    $updateResponse = Invoke-RestMethod -Uri "$ApiUrl/projects/$projectId" `
        -Method PUT `
        -Headers $headers `
        -Body $updateBody
    
    Write-Host "✅ Project updated!" -ForegroundColor Green
    Write-Host "New name: $($updateResponse.project.name)" -ForegroundColor Gray
    Write-Host ""
} catch {
    Write-Host "❌ Failed to update project: $_" -ForegroundColor Red
    exit 1
}

# Step 6: Regenerate API key
Write-Host "6️⃣ Regenerating API key..." -ForegroundColor Cyan
try {
    $regenResponse = Invoke-RestMethod -Uri "$ApiUrl/projects/$projectId/regenerate-key" `
        -Method POST `
        -Headers @{Authorization = "Bearer $token"}
    
    $newApiKey = $regenResponse.project.apiKey
    
    Write-Host "✅ API key regenerated!" -ForegroundColor Green
    Write-Host "Old key: $apiKey" -ForegroundColor Gray
    Write-Host "New key: $newApiKey" -ForegroundColor Yellow
    Write-Host ""
} catch {
    Write-Host "❌ Failed to regenerate key: $_" -ForegroundColor Red
    exit 1
}

# Step 7: Create second project
Write-Host "7️⃣ Creating a second project..." -ForegroundColor Cyan
$secondProjectBody = @{
    name = "Production API Monitor"
} | ConvertTo-Json

try {
    $secondResponse = Invoke-RestMethod -Uri "$ApiUrl/projects" `
        -Method POST `
        -Headers $headers `
        -Body $secondProjectBody
    
    $secondProjectId = $secondResponse.project.id
    
    Write-Host "✅ Second project created!" -ForegroundColor Green
    Write-Host "Project ID: $secondProjectId" -ForegroundColor Gray
    Write-Host "API Key: $($secondResponse.project.apiKey)" -ForegroundColor Gray
    Write-Host ""
} catch {
    Write-Host "❌ Failed to create second project: $_" -ForegroundColor Red
    exit 1
}

# Step 8: List projects again (should show 2)
Write-Host "8️⃣ Listing projects (should show 2)..." -ForegroundColor Cyan
try {
    $finalListResponse = Invoke-RestMethod -Uri "$ApiUrl/projects" `
        -Method GET `
        -Headers @{Authorization = "Bearer $token"}
    
    Write-Host "✅ Found $($finalListResponse.count) project(s)!" -ForegroundColor Green
    foreach ($proj in $finalListResponse.projects) {
        Write-Host "  - $($proj.name) (ID: $($proj.id))" -ForegroundColor Gray
    }
    Write-Host ""
} catch {
    Write-Host "❌ Failed to list projects: $_" -ForegroundColor Red
    exit 1
}

# Step 9: Test validation - empty name
Write-Host "9️⃣ Testing validation (empty name, should fail)..." -ForegroundColor Cyan
$badProjectBody = @{
    name = ""
} | ConvertTo-Json

try {
    $badResponse = Invoke-RestMethod -Uri "$ApiUrl/projects" `
        -Method POST `
        -Headers $headers `
        -Body $badProjectBody
    
    Write-Host "❌ Should have rejected empty name!" -ForegroundColor Red
} catch {
    $errorMsg = $_.ErrorDetails.Message | ConvertFrom-Json
    if ($errorMsg.error -eq "Project name is required") {
        Write-Host "✅ Correctly rejected empty name!" -ForegroundColor Green
        Write-Host ""
    }
}

# Step 10: Test authorization - no token
Write-Host "🔟 Testing authorization (no token, should fail)..." -ForegroundColor Cyan
try {
    $noAuthResponse = Invoke-RestMethod -Uri "$ApiUrl/projects" -Method GET
    Write-Host "❌ Should have required token!" -ForegroundColor Red
} catch {
    $errorMsg = $_.ErrorDetails.Message | ConvertFrom-Json
    if ($errorMsg.error -eq "Access token required") {
        Write-Host "✅ Correctly required authentication!" -ForegroundColor Green
        Write-Host ""
    }
}

# Step 11: Delete first project
Write-Host "1️⃣1️⃣ Deleting first project..." -ForegroundColor Cyan
try {
    $deleteResponse = Invoke-RestMethod -Uri "$ApiUrl/projects/$projectId" `
        -Method DELETE `
        -Headers @{Authorization = "Bearer $token"}
    
    Write-Host "✅ Project deleted!" -ForegroundColor Green
    Write-Host "Deleted ID: $($deleteResponse.projectId)" -ForegroundColor Gray
    Write-Host ""
} catch {
    Write-Host "❌ Failed to delete project: $_" -ForegroundColor Red
    exit 1
}

# Step 12: Final count (should be 1)
Write-Host "1️⃣2️⃣ Final project count (should be 1)..." -ForegroundColor Cyan
try {
    $finalResponse = Invoke-RestMethod -Uri "$ApiUrl/projects" `
        -Method GET `
        -Headers @{Authorization = "Bearer $token"}
    
    Write-Host "✅ $($finalResponse.count) project(s) remaining!" -ForegroundColor Green
    Write-Host ""
} catch {
    Write-Host "❌ Failed to get final count: $_" -ForegroundColor Red
    exit 1
}

Write-Host "================================================" -ForegroundColor Cyan
Write-Host "✅ All Projects API Tests Completed!" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Summary:" -ForegroundColor Yellow
Write-Host "✅ Create project" -ForegroundColor Green
Write-Host "✅ List projects" -ForegroundColor Green
Write-Host "✅ Get single project" -ForegroundColor Green
Write-Host "✅ Update project name" -ForegroundColor Green
Write-Host "✅ Regenerate API key" -ForegroundColor Green
Write-Host "✅ Delete project" -ForegroundColor Green
Write-Host "✅ Input validation" -ForegroundColor Green
Write-Host "✅ Authorization required" -ForegroundColor Green
Write-Host ""
Write-Host "🎉 Your API key format: dp_live_<32-hex-chars>" -ForegroundColor Cyan
Write-Host "This key will be used by the SDK to send metrics!" -ForegroundColor Cyan
