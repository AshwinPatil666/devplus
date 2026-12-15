# Projects API Documentation

## 🎯 Overview

The Projects API lets authenticated users create monitoring projects. Each project gets a unique API key that the DevPulse SDK uses to send metrics.

## 🔑 API Key Format

```
dp_live_<32-character-hex-string>
```

Example: `dp_live_a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6`

Generated using Node.js `crypto.randomBytes(16).toString('hex')`

## 📋 Endpoints

All endpoints require JWT authentication (Bearer token).

### POST /projects

Create a new project.

**Headers:**
```
Authorization: Bearer <jwt-token>
Content-Type: application/json
```

**Request:**
```json
{
  "name": "My API Monitoring Project"
}
```

**Success (201):**
```json
{
  "message": "Project created successfully",
  "project": {
    "id": "uuid",
    "name": "My API Monitoring Project",
    "apiKey": "dp_live_a1b2c3d4...",
    "createdAt": "2026-12-14T10:00:00.000Z"
  }
}
```

**Errors:**
- 400: Name missing or empty
- 400: Name too long (>100 chars)
- 401: Missing token
- 403: Invalid token

---

### GET /projects

List all user's projects.

**Headers:**
```
Authorization: Bearer <jwt-token>
```

**Success (200):**
```json
{
  "projects": [
    {
      "id": "uuid",
      "name": "My API Monitoring Project",
      "apiKey": "dp_live_a1b2c3d4...",
      "createdAt": "2026-12-14T10:00:00.000Z"
    }
  ],
  "count": 1
}
```

---

### GET /projects/:id

Get a single project by ID.

**Headers:**
```
Authorization: Bearer <jwt-token>
```

**Success (200):**
```json
{
  "project": {
    "id": "uuid",
    "name": "My API Monitoring Project",
    "apiKey": "dp_live_a1b2c3d4...",
    "createdAt": "2026-12-14T10:00:00.000Z"
  }
}
```

**Errors:**
- 404: Project not found (or doesn't belong to user)

---

### PUT /projects/:id

Update project name.

**Headers:**
```
Authorization: Bearer <jwt-token>
Content-Type: application/json
```

**Request:**
```json
{
  "name": "Updated Project Name"
}
```

**Success (200):**
```json
{
  "message": "Project updated successfully",
  "project": {
    "id": "uuid",
    "name": "Updated Project Name",
    "apiKey": "dp_live_a1b2c3d4...",
    "createdAt": "2026-12-14T10:00:00.000Z"
  }
}
```

---

### DELETE /projects/:id

Delete a project.

⚠️ **Warning:** This cascades to delete all endpoints and metrics for this project (due to `ON DELETE CASCADE` in schema).

**Headers:**
```
Authorization: Bearer <jwt-token>
```

**Success (200):**
```json
{
  "message": "Project deleted successfully",
  "projectId": "uuid"
}
```

---

### POST /projects/:id/regenerate-key

Regenerate the API key (useful if key is leaked).

**Headers:**
```
Authorization: Bearer <jwt-token>
```

**Success (200):**
```json
{
  "message": "API key regenerated successfully",
  "project": {
    "id": "uuid",
    "name": "My Project",
    "apiKey": "dp_live_new1234...",
    "createdAt": "2026-12-14T10:00:00.000Z"
  }
}
```

---

## 🧪 Testing

**Run the test script:**
```powershell
cd c:\Users\ashwi\workplace\kirocrew-workspace\dashboard_chat-4-1795356708\devpulse\backend
.\test-projects.ps1
```

**Prerequisites:**
1. Backend server running (`npm run dev`)
2. User account exists (run `test-auth.ps1` first)

**What it tests:**
1. Create project
2. List projects
3. Get single project
4. Update project name
5. Regenerate API key
6. Create second project
7. List projects (should show 2)
8. Validation (empty name)
9. Authorization (no token)
10. Delete project
11. Final count (should be 1)

---

## 🔒 Security Features

✅ **User isolation:** Users can only access their own projects
✅ **Secure key generation:** `crypto.randomBytes(16)` = 128 bits of entropy
✅ **SQL injection prevention:** Parameterized queries
✅ **Authorization:** All routes protected with JWT middleware
✅ **Cascade delete:** Related data cleaned up automatically

---

## 🎓 What You Learned

### 1. API Key Generation
```typescript
import { randomBytes } from 'crypto';

const generateApiKey = (): string => {
  const randomHex = randomBytes(16).toString('hex');
  return `dp_live_${randomHex}`;
};
```

**Why this approach?**
- `randomBytes(16)` = 128 bits of randomness
- Cryptographically secure (not `Math.random()`)
- Hex encoding = URL-safe
- Prefix `dp_live_` = identifies DevPulse keys, easier to scan for in code

### 2. User Isolation
```sql
WHERE user_id = $1
```

Every query filters by `user_id` from JWT token. Users can't access other users' projects.

### 3. Cascade Delete
Database schema has:
```sql
FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
```

When a project is deleted, all related endpoints and metrics are automatically deleted.

---

## 📈 Interview Questions You Can Answer

**Q: How do you generate secure API keys?**
> Use `crypto.randomBytes()` for cryptographically secure randomness. I generate 16 bytes (128 bits of entropy) and encode as hex. Never use `Math.random()` or timestamps for security-sensitive keys.

**Q: How do you prevent users from accessing other users' data?**
> Every query includes `WHERE user_id = $1` using the userId from the verified JWT token. The database enforces foreign key constraints, so users can only see their own projects.

**Q: What happens when a project is deleted?**
> The database schema uses `ON DELETE CASCADE` for related data (api_endpoints, metrics). This ensures all related data is automatically cleaned up, preventing orphaned records.

**Q: How would you handle API key rotation?**
> I implemented a `/regenerate-key` endpoint. When called, it generates a new key and updates the database. The old key becomes invalid immediately. In production, you'd add a grace period where both keys work temporarily.

**Q: Why prefix API keys with `dp_live_`?**
> Key prefixes (like GitHub's `ghp_`, Stripe's `sk_`) make it easy to identify keys in logs, code, and security scans. The `live` indicates production vs `dp_test_` for testing.

---

## 🚀 Next Steps

**Tomorrow: Build the Metrics Ingestion API**

This is the core feature that makes DevPulse work:
- `POST /metrics/ingest` - Receive metrics from SDK
- Authenticate using project API key (not JWT)
- Write to TimescaleDB
- Push to Redis queue for background processing

The API key you generated here will be used to authenticate SDK requests!

---

**Week 3-4 Progress:**
- ✅ Authentication (JWT)
- ✅ Projects API (API key generation)
- ⏳ Metrics ingestion (next)
