# How to Test the Authentication System

## 🚀 Quick Start (3 Steps)

### Step 1: Start Docker Services

Open PowerShell in the `devpulse` folder:

```powershell
cd c:\Users\ashwi\workplace\kirocrew-workspace\dashboard_chat-4-1795356708\devpulse
docker compose up -d postgres redis
```

**Wait 10 seconds** for PostgreSQL to initialize.

### Step 2: Start Backend Server

Open a **NEW** PowerShell window:

```powershell
cd c:\Users\ashwi\workplace\kirocrew-workspace\dashboard_chat-4-1795356708\devpulse\backend
npm run dev
```

**Expected output:**
```
[nodemon] starting `ts-node src/index.ts`
DevPulse API running on port 3000
Environment: development
```

**Leave this window open** - the server must stay running.

### Step 3: Run Tests

Open a **THIRD** PowerShell window:

```powershell
cd c:\Users\ashwi\workplace\kirocrew-workspace\dashboard_chat-4-1795356708\devpulse\backend
.\test-auth.ps1
```

## 📋 Expected Test Output

You should see:

```
🧪 Testing DevPulse Authentication System
==========================================

✅ Server is running!
Database: connected
Redis: connected

1️⃣ Testing Registration...
✅ Registration successful!
User ID: <uuid>
Email: test@devpulse.dev
Token: eyJhbGciOiJIUzI1NiIsI...

2️⃣ Testing Login...
✅ Login successful!
User ID: <uuid>
Email: test@devpulse.dev
Token: eyJhbGciOiJIUzI1NiIsI...

3️⃣ Testing Protected Route (/me)...
✅ Protected route accessible!
User ID: <uuid>
Email: test@devpulse.dev

4️⃣ Testing Duplicate Email (should fail)...
✅ Correctly rejected duplicate email!

5️⃣ Testing Wrong Password (should fail)...
✅ Correctly rejected wrong password!

6️⃣ Testing Missing Token (should fail)...
✅ Correctly rejected missing token!

7️⃣ Testing Short Password (should fail)...
✅ Correctly rejected short password!

================================================
✅ All Authentication Tests Completed!
================================================

Summary:
✅ Registration works
✅ Login works
✅ Protected routes work
✅ JWT authentication works
✅ Input validation works
✅ Error handling works
```

## 🐛 Troubleshooting

### "Server is not running"

Make sure Step 2 is running in a separate window.

Check the server:
```powershell
Invoke-RestMethod -Uri "http://localhost:3000/health"
```

### "Database connection failed"

Docker services aren't running. Start them:
```powershell
docker compose up -d postgres redis
docker compose ps
```

### "Port 3000 already in use"

Another process is using port 3000. Find and stop it:
```powershell
Get-NetTCPConnection -LocalPort 3000
# Or change PORT in .env file
```

### Tests pass but want to verify manually

**Register a user:**
```powershell
$body = @{email="manual@test.com"; password="testpass123"} | ConvertTo-Json
Invoke-RestMethod -Uri "http://localhost:3000/auth/register" -Method POST -Body $body -ContentType "application/json"
```

**Login:**
```powershell
$body = @{email="manual@test.com"; password="testpass123"} | ConvertTo-Json
$response = Invoke-RestMethod -Uri "http://localhost:3000/auth/login" -Method POST -Body $body -ContentType "application/json"
$token = $response.token
Write-Host "Your token: $token"
```

**Access protected route:**
```powershell
Invoke-RestMethod -Uri "http://localhost:3000/me" -Headers @{Authorization="Bearer $token"}
```

## 📊 What Each Test Proves

| Test | What It Validates |
|------|-------------------|
| 1. Registration | bcrypt hashing, database insert, JWT generation |
| 2. Login | Password verification, JWT generation |
| 3. Protected Route | JWT middleware, token verification |
| 4. Duplicate Email | Unique constraint, proper error handling |
| 5. Wrong Password | bcrypt.compare, secure error messages |
| 6. Missing Token | Authorization header required |
| 7. Short Password | Input validation works |

## 🎓 What You've Proven

After running these tests successfully, you can tell an interviewer:

**"I built a production-ready authentication system with:"**
- Password hashing using bcrypt
- JWT token-based authentication
- SQL injection prevention (parameterized queries)
- Input validation
- Proper HTTP status codes
- Error handling that doesn't leak user information
- Protected route middleware

**"I tested it with 7 test cases covering:"**
- Happy path (registration, login, protected access)
- Error cases (duplicate email, wrong password, missing token, validation)
- Security (password hashing, token verification)

## ✅ Next Steps After Tests Pass

1. **Commit your work:**
   ```powershell
   git add .
   git commit -m "Add authentication system with JWT and bcrypt"
   ```

2. **Move to next feature:** Build the Projects API
   - `POST /projects` - Create monitoring project
   - `GET /projects` - List user's projects
   - Generate API keys for SDK integration

---

**Current Progress: Week 3-4 (50% complete)**
- ✅ Authentication system
- ⏳ Projects API (next)
- ⏳ Metrics ingestion (after projects)
