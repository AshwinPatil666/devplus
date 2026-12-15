# DevPulse Setup Guide

## ✅ Completed Steps

1. **Project structure created:**
   - `devpulse/backend/` - Node.js + TypeScript backend
   - `devpulse/frontend/` - Future React app
   - `devpulse/docs/` - Documentation

2. **Backend initialized:**
   - Node.js dependencies installed
   - TypeScript configured
   - Express server created (`src/index.ts`)

3. **Database schema created:**
   - SQL migration file: `backend/migrations/001_init.sql`
   - 6 tables: users, projects, api_endpoints, metrics, alert_rules, incidents
   - TimescaleDB hypertable for time-series data

4. **Docker configuration:**
   - `docker-compose.yml` created
   - PostgreSQL with TimescaleDB
   - Redis for cache/queue
   - Backend service

5. **Environment configuration:**
   - `.env` file with database and Redis URLs
   - `.gitignore` to exclude secrets

## 🚀 Next Steps

### 1. Start Docker Desktop

**You need to start Docker Desktop manually:**

- Press Windows key
- Search for "Docker Desktop"
- Click to open
- Wait 30-60 seconds for it to start (whale icon in taskbar will stop animating)

### 2. Start the Services

Once Docker Desktop is running, open a terminal in the `devpulse` folder:

```bash
cd c:\Users\ashwi\workplace\kirocrew-workspace\dashboard_chat-4-1795356708\devpulse
docker compose up -d postgres redis
```

**Expected output:**
```
[+] Running 2/2
 ✔ Container devpulse-postgres-1  Started
 ✔ Container devpulse-redis-1     Started
```

### 3. Wait for Database to Initialize

Wait 10-20 seconds for PostgreSQL to:
- Start up
- Run the migration script
- Create all tables

### 4. Verify Database

```bash
docker compose exec postgres psql -U devpulse -d devpulse -c "\dt"
```

**Expected output:**
```
              List of relations
 Schema |     Name      | Type  |  Owner   
--------+---------------+-------+----------
 public | alert_rules   | table | devpulse
 public | api_endpoints | table | devpulse
 public | incidents     | table | devpulse
 public | metrics       | table | devpulse
 public | projects      | table | devpulse
 public | users         | table | devpulse
```

### 5. Start Backend API

```bash
cd backend
npm run dev
```

**Expected output:**
```
[nodemon] starting `ts-node src/index.ts`
DevPulse API running on port 3000
```

### 6. Test Health Endpoint

Open a new terminal:

```bash
curl http://localhost:3000/health
```

**Expected response:**
```json
{
  "status": "healthy",
  "timestamp": "2026-12-14T09:30:00.000Z",
  "services": {
    "database": "connected",
    "redis": "connected"
  }
}
```

## ✅ Week 1-2 Completion Checklist

- ✅ Project structure created
- ✅ Dependencies installed
- ✅ Database schema designed
- ✅ Docker Compose configured
- ⏳ Docker Desktop started (manual step)
- ⏳ PostgreSQL running with TimescaleDB
- ⏳ Redis running
- ⏳ Backend API responding to `/health`

## 🎓 What You've Learned So Far

1. **Project Structure:**
   - Monorepo organization
   - Separation of concerns (backend/frontend/docs)

2. **TypeScript Setup:**
   - `tsconfig.json` configuration
   - Type-safe Node.js development

3. **Database Design:**
   - Relational schema with foreign keys
   - Time-series optimization with TimescaleDB hypertables
   - Proper indexing strategy

4. **Docker:**
   - Multi-container orchestration
   - Service dependencies
   - Volume management for data persistence

5. **Backend Basics:**
   - Express server setup
   - Database connection pooling
   - Redis integration
   - Graceful shutdown handling

## 🐛 Troubleshooting

**Docker Desktop won't start:**
- Restart Windows
- Check if WSL 2 is installed: `wsl --status`
- Update Docker Desktop to latest version

**Port 5432 already in use:**
- Another PostgreSQL instance is running
- Check: `netstat -ano | findstr :5432`
- Stop the conflicting service or change port in docker-compose.yml

**npm install fails:**
- Clear cache: `npm cache clean --force`
- Delete `node_modules` and `package-lock.json`
- Run `npm install` again

## 📚 Learning Resources for Today

**TimescaleDB:**
- Read: https://docs.timescale.com/getting-started/latest/
- Understand: What is a hypertable? Why is it faster for time-series data?

**Docker Compose:**
- Read: https://docs.docker.com/compose/gettingstarted/
- Understand: How do services communicate? What are volumes?

**PostgreSQL:**
- Read: https://www.postgresqltutorial.com/postgresql-tutorial/postgresql-foreign-key/
- Understand: Foreign keys, CASCADE deletes, indexes

## 🎯 Tomorrow's Goal

Build the **authentication system:**
- `POST /auth/register` - Create user account
- `POST /auth/login` - Get JWT token
- Password hashing with bcrypt
- JWT middleware for protected routes

---

**You've completed the foundation! 🎉**

The hardest part is done: project structure, database schema, and Docker configuration are all in place. Everything from here builds on this foundation.
