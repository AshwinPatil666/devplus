# DevPulse - Quick Start Guide

## 🚀 Run Everything in 5 Minutes

### Step 1: Start Docker Services (10 seconds)

```powershell
cd c:\Users\ashwi\workplace\kirocrew-workspace\dashboard_chat-4-1795356708\devpulse
docker compose up -d postgres redis
```

**Wait 10 seconds** for database initialization.

---

### Step 2: Start Backend API (new terminal)

```powershell
cd c:\Users\ashwi\workplace\kirocrew-workspace\dashboard_chat-4-1795356708\devpulse\backend
npm run dev
```

**Expected output:**
```
DevPulse API running on port 3000
Environment: development
```

**Leave this running.**

---

### Step 3: Start Frontend (new terminal)

```powershell
cd c:\Users\ashwi\workplace\kirocrew-workspace\dashboard_chat-4-1795356708\devpulse\frontend
npm run dev
```

**Expected output:**
```
  VITE v5.x.x  ready in xxx ms

  ➜  Local:   http://localhost:5173/
```

**Leave this running.**

---

### Step 4: Open in Browser

Go to: **http://localhost:5173**

---

## 🎯 First Time Setup

### 1. Create Account
- Click "Sign up"
- Email: `yourname@example.com`
- Password: `password123` (min 8 chars)
- Click "Sign up"

You'll be automatically logged in and redirected to the dashboard.

### 2. Create Your First Project
- Project name: `My API Monitoring`
- Click "Create Project"

You'll see your API key: `dp_live_xxxxx...`

### 3. Copy API Key
Click "Copy" button next to the API key.

---

## ✅ You Now Have:

**Running Services:**
- ✅ PostgreSQL + TimescaleDB (port 5432)
- ✅ Redis (port 6379)
- ✅ Backend API (port 3000)
- ✅ Frontend Dashboard (port 5173)

**Features Working:**
- ✅ User registration/login
- ✅ JWT authentication
- ✅ Create/list/delete projects
- ✅ API key generation
- ✅ API key regeneration

---

## 🧪 Quick Test

### Test Backend API:
```powershell
Invoke-RestMethod -Uri "http://localhost:3000/health"
```

**Should return:**
```json
{
  "status": "healthy",
  "services": {
    "database": "connected",
    "redis": "connected"
  }
}
```

### Test Frontend:
Open `http://localhost:5173` - you should see the login page.

---

## 📂 What You Built

```
Backend (TypeScript + Node.js):
✅ Authentication (bcrypt + JWT)
✅ Projects API (CRUD)
✅ API key generation (crypto.randomBytes)
✅ PostgreSQL + TimescaleDB
✅ Redis integration
✅ CORS enabled

Frontend (React + TypeScript):
✅ Login/Register pages
✅ Protected routes
✅ Dashboard with projects
✅ TailwindCSS styling
✅ Axios API client
✅ Responsive design
```

---

## 🎓 System Architecture

```
Browser (localhost:5173)
    ↓ HTTP + JWT
Backend API (localhost:3000)
    ↓
PostgreSQL (localhost:5432) + Redis (localhost:6379)
```

**Authentication Flow:**
1. User registers → Password hashed (bcrypt)
2. User logs in → JWT token generated (7-day expiry)
3. Frontend saves token (localStorage)
4. Every API request includes token (Authorization header)
5. Backend verifies token → Returns data

**Project Flow:**
1. User creates project → API key generated (`dp_live_<32-hex>`)
2. API key stored in database
3. SDK will use this key to send metrics (Week 5-6)

---

## 🐛 Troubleshooting

### Backend won't start
**Error:** `ECONNREFUSED` or database connection failed

**Solution:**
```powershell
# Check Docker containers
docker ps

# Should show postgres and redis running
# If not, start them:
docker compose up -d postgres redis
```

---

### Frontend shows "Network Error"
**Problem:** Backend isn't running or CORS issue

**Solution:**
```powershell
# Terminal 1: Check backend is running
curl http://localhost:3000/health

# If not running, start it:
cd backend
npm run dev
```

---

### Port already in use
**Error:** `EADDRINUSE: address already in use`

**Solution:**
```powershell
# Find process using the port
Get-NetTCPConnection -LocalPort 3000  # or 5173

# Kill the process or use different port in .env
```

---

### Can't login after registration
**Problem:** Database issue or token not saved

**Solution:**
1. Check browser console (F12) for errors
2. Clear localStorage: `localStorage.clear()` in console
3. Try registering with new email

---

## 📈 What's Next

**Week 5-6: Metrics Ingestion**
- Build SDK to send metrics
- Ingestion API (`POST /metrics/ingest`)
- Background workers (Celery)
- Store in TimescaleDB

**Week 7-8: Dashboard Visualization**
- Line charts (latency, error rate)
- Real-time updates
- Endpoint list
- Status indicators (UP/DOWN)

**Week 9-10: Alerting**
- Email/Slack notifications
- Threshold-based alerts
- Alert history

**Week 11: Anomaly Detection**
- ML-based anomaly detection
- Unusual latency/error patterns

**Week 12: Production Deployment**
- Deploy to AWS
- SSL certificate
- Production monitoring

---

## 🎉 Congratulations!

You've built a **full-stack production-ready authentication system** with:
- Secure password hashing
- JWT token authentication
- Database with time-series optimization
- RESTful API
- Modern React frontend
- Responsive UI

**This demonstrates:**
- Backend architecture
- Database design
- API design
- Authentication security
- Frontend development
- Full-stack integration

---

## 📚 Documentation

- **README.md** - Project overview
- **AUTH-GUIDE.md** - Authentication system
- **PROJECTS-API.md** - Projects API reference
- **FRONTEND-GUIDE.md** - Frontend architecture
- **SETUP.md** - Detailed setup instructions
- **TEST-INSTRUCTIONS.md** - Testing guide

---

## 💡 Tips

**Development workflow:**
1. Keep 3 terminals open (Docker logs, backend, frontend)
2. Backend auto-reloads on file changes (nodemon)
3. Frontend auto-reloads on file changes (Vite HMR)
4. Check browser console (F12) for errors

**Git workflow:**
```powershell
git add .
git commit -m "Add authentication and projects API"
git push
```

**Stop everything:**
```powershell
# Terminal 1 & 2: Ctrl+C to stop backend/frontend
# Stop Docker:
docker compose down
```

---

**Current Progress: Week 1-4 Complete** ✅

You're ahead of schedule! 🚀
