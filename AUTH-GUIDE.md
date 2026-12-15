# Authentication System Guide

## ✅ What Was Built

Three files:

1. **`src/routes/auth.ts`** - Registration and login endpoints
2. **`src/middleware/auth.ts`** - JWT verification middleware
3. **`src/index.ts`** - Updated with auth routes and protected endpoint

## 🔐 How It Works

### Registration Flow

```
User → POST /auth/register → Validate → Hash password → Save to DB → Return JWT
```

**Password hashing:** bcrypt with 10 salt rounds (industry standard)

### Login Flow

```
User → POST /auth/login → Find user → Compare password hash → Return JWT
```

**Token expiry:** 7 days

### Protected Routes

```
Request → Extract Bearer token → Verify JWT → Attach userId → Continue
```

## 🧪 Testing

### Manual Testing (PowerShell)

**1. Register:**
```powershell
$body = @{
    email = "test@devpulse.dev"
    password = "password123"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:3000/auth/register" `
  -Method POST `
  -Body $body `
  -ContentType "application/json"
```

**2. Login:**
```powershell
$body = @{
    email = "test@devpulse.dev"
    password = "password123"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:3000/auth/login" `
  -Method POST `
  -Body $body `
  -ContentType "application/json"

$token = $response.token
Write-Host "Token: $token"
```

**3. Access Protected Route:**
```powershell
Invoke-RestMethod -Uri "http://localhost:3000/me" `
  -Headers @{Authorization="Bearer $token"}
```

### Using curl (if available)

**Register:**
```bash
curl -X POST http://localhost:3000/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@devpulse.dev","password":"password123"}'
```

**Login:**
```bash
curl -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@devpulse.dev","password":"password123"}'
```

**Get User:**
```bash
curl http://localhost:3000/me \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

## 📋 API Reference

### POST /auth/register

**Request:**
```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

**Success (201):**
```json
{
  "message": "User registered successfully",
  "user": {
    "id": "uuid",
    "email": "user@example.com",
    "createdAt": "2026-12-14T09:30:00.000Z"
  },
  "token": "eyJhbGc..."
}
```

**Errors:**
- 400: Missing email/password
- 400: Password too short (<8 chars)
- 400: Invalid email format
- 409: Email already registered

### POST /auth/login

**Request:**
```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

**Success (200):**
```json
{
  "message": "Login successful",
  "user": {
    "id": "uuid",
    "email": "user@example.com",
    "createdAt": "2026-12-14T09:30:00.000Z"
  },
  "token": "eyJhbGc..."
}
```

**Errors:**
- 400: Missing email/password
- 401: Invalid credentials

### GET /me (Protected)

**Headers:**
```
Authorization: Bearer <token>
```

**Success (200):**
```json
{
  "user": {
    "id": "uuid",
    "email": "user@example.com",
    "created_at": "2026-12-14T09:30:00.000Z"
  }
}
```

**Errors:**
- 401: Missing token
- 403: Invalid/expired token
- 404: User not found

## 🔒 Security Features

✅ **Password hashing:** bcrypt with salt rounds
✅ **JWT tokens:** 7-day expiry
✅ **Input validation:** Email format, password length
✅ **SQL injection prevention:** Parameterized queries
✅ **Error messages:** Generic "Invalid credentials" (no user enumeration)
✅ **Bearer token:** Industry-standard header format

## 🎓 What You Learned

1. **bcrypt:** Password hashing with salt
2. **JWT:** Token-based authentication
3. **Middleware:** Express middleware pattern
4. **TypeScript:** Extending Request interface
5. **Security:** 
   - Never store passwords in plain text
   - Use parameterized queries
   - Don't reveal if email exists on login failure
   - Set token expiry

## 📈 Interview Questions You Can Answer

1. **How do you store passwords securely?**
   - Use bcrypt with salt rounds (not MD5/SHA)
   - Salt prevents rainbow table attacks
   - bcrypt is slow by design (prevents brute force)

2. **JWT vs Sessions?**
   - JWT: Stateless, scales horizontally, mobile-friendly
   - Sessions: Easier to revoke, less data in token
   - DevPulse uses JWT for scalability

3. **How do you prevent SQL injection?**
   - Parameterized queries: `$1, $2` placeholders
   - Never concatenate user input into SQL

4. **What's in the JWT token?**
   - Header (algorithm)
   - Payload (userId, expiry)
   - Signature (prevents tampering)

5. **How do you verify a JWT?**
   - Check signature with secret key
   - Check expiry timestamp
   - Extract userId from payload

## 🚀 Next Steps

**Tomorrow:** Build the Projects API
- `POST /projects` - Create monitoring project
- `GET /projects` - List user's projects
- Generate API keys for each project
- Use `authenticateToken` middleware

---

**Week 3-4 Progress:** ✅ Authentication complete
**Next:** Projects and API keys
