# Simple Start - Nodemon Crash Fix

## 🔧 Problem: Nodemon Crash Ho Gaya

**Solution: Bina nodemon ke chalaao!**

---

## ✅ Backend Start Karo (Simple Way)

**Terminal 1 kholo:**

```powershell
cd c:\Users\ashwi\workplace\kirocrew-workspace\dashboard_chat-4-1795356708\devpulse\backend
node start-simple.js
```

**Ye dikhega:**
```
DevPulse API running on port 3000
```

**Is window ko khula rakho!**

---

## ✅ Frontend Start Karo

**Terminal 2 kholo:**

```powershell
cd c:\Users\ashwi\workplace\kirocrew-workspace\dashboard_chat-4-1795356708\devpulse\frontend
npm run dev
```

**Ye dikhega:**
```
Local: http://localhost:5173/
```

**Is window ko bhi khula rakho!**

---

## 🌐 Browser Kholo

Type karo: **localhost:5173**

---

## ✅ Check Karo

**Backend test:**
```powershell
Invoke-RestMethod http://localhost:3000/health
```

**Output:**
```
status   : healthy
services : @{database=connected; redis=connected}
```

---

## 🎯 Ab Kya Kare?

1. Browser: `localhost:5173`
2. Sign up karo
3. Project banao
4. Done! 🎉

---

## 🔄 Agar File Edit Karni Hai

**Backend ko restart karna padega:**
1. Backend terminal: `Ctrl + C`
2. Phir se: `node start-simple.js`

Frontend automatically reload hota hai.

---

## 💡 Why This Works?

Nodemon auto-reload ke liye hai. Crash hone par hum **seedha Node.js** use karte hain.

Simple aur crash-proof! ✅
