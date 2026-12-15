# Manual Start Guide - Agar Script Se Nahi Chala

## 🔴 Problem: Backend Nahi Chal Raha

Tumhe **manually 2 terminals** kholne padenge.

## ✅ Solution: Step by Step

### Terminal 1: Backend Start Karo

**PowerShell kholo aur type karo:**

```powershell
cd c:\Users\ashwi\workplace\kirocrew-workspace\dashboard_chat-4-1795356708\devpulse\backend
npm run dev
```

**Ye dikhna chahiye:**
```
[nodemon] starting `ts-node src/index.ts`
DevPulse API running on port 3000
Environment: development
```

**Leave this window open!** ❗ Ye band mat karo.

---

### Terminal 2: Frontend Start Karo

**Naya PowerShell kholo:**

```powershell
cd c:\Users\ashwi\workplace\kirocrew-workspace\dashboard_chat-4-1795356708\devpulse\frontend
npm run dev
```

**Ye dikhna chahiye:**
```
  VITE v5.x.x  ready in xxx ms

  ➜  Local:   http://localhost:5173/
```

**Leave this window open too!** ❗

---

### Browser Kholo

**Type karo:** `localhost:5173`

---

## 🐛 Agar Error Aaye

### Error: "Cannot find module"

**Backend mein:**
```powershell
cd backend
npm install
npm run dev
```

**Frontend mein:**
```powershell
cd frontend
npm install
npm run dev
```

---

### Error: "Port already in use"

**Port 3000 band karo:**
```powershell
Get-Process -Id (Get-NetTCPConnection -LocalPort 3000).OwningProcess | Stop-Process -Force
```

**Port 5173 band karo:**
```powershell
Get-Process -Id (Get-NetTCPConnection -LocalPort 5173).OwningProcess | Stop-Process -Force
```

---

### Error: "Database connection failed"

**Docker start karo:**
```powershell
cd c:\Users\ashwi\workplace\kirocrew-workspace\dashboard_chat-4-1795356708\devpulse
docker compose up -d postgres redis
```

**10 second ruko, phir backend restart karo.**

---

## ✅ Check Karo Sab Chal Raha Hai

**Backend test:**
```powershell
Invoke-RestMethod http://localhost:3000/health
```

**Output:**
```
status   : healthy
services : @{database=connected; redis=connected}
```

**Frontend test:**

Browser: `http://localhost:5173`

Login page dikhna chahiye.

---

## 📋 Quick Checklist

Backend terminal mein:
- [ ] `npm run dev` chala diya
- [ ] "DevPulse API running on port 3000" dikha
- [ ] Terminal window open hai

Frontend terminal mein:
- [ ] `npm run dev` chala diya
- [ ] "Local: http://localhost:5173/" dikha
- [ ] Terminal window open hai

Browser mein:
- [ ] `localhost:5173` khola
- [ ] Login page dikh raha hai

---

## 🎯 Ab Kya Kare?

1. **Sign up** click karo
2. Email aur password daalo
3. Dashboard khul jayega
4. Project banao
5. API key copy karo

Done! 🎉

---

## 🛑 Band Kaise Kare?

1. Backend terminal: `Ctrl + C` press karo ya window band karo
2. Frontend terminal: `Ctrl + C` press karo ya window band karo
3. Docker band karo:
   ```powershell
   cd c:\Users\ashwi\workplace\kirocrew-workspace\dashboard_chat-4-1795356708\devpulse
   docker compose down
   ```

---

## 💡 Pro Tip

**Dono terminals ko side-by-side rakho** to easily dekh sako ki koi error to nahi aa raha.

**Backend errors** backend terminal mein dikhenge.
**Frontend errors** frontend terminal ya browser console (F12) mein dikhenge.
