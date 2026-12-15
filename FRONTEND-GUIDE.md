# DevPulse Frontend Guide

## ✅ What Was Built

A complete React + TypeScript + TailwindCSS dashboard with:

**Pages:**
- `/login` - User login
- `/register` - User registration  
- `/dashboard` - Projects management

**Features:**
- ✅ Authentication (JWT)
- ✅ Protected routes
- ✅ Create/list/delete projects
- ✅ API key management (copy, regenerate)
- ✅ Responsive design
- ✅ Error handling

## 🚀 Running the Frontend

### Terminal 1: Backend
```powershell
cd c:\Users\ashwi\workplace\kirocrew-workspace\dashboard_chat-4-1795356708\devpulse\backend
npm run dev
```

### Terminal 2: Frontend
```powershell
cd c:\Users\ashwi\workplace\kirocrew-workspace\dashboard_chat-4-1795356708\devpulse\frontend
npm run dev
```

**Frontend will start on:** `http://localhost:5173`

## 📂 Project Structure

```
frontend/
├── src/
│   ├── lib/
│   │   ├── api.ts         # Axios API client
│   │   └── auth.ts        # Auth helpers (localStorage)
│   ├── pages/
│   │   ├── Login.tsx      # Login page
│   │   ├── Register.tsx   # Registration page
│   │   └── Dashboard.tsx  # Main dashboard
│   ├── App.tsx            # Routes & protected route wrapper
│   ├── main.tsx           # Entry point
│   └── index.css          # Tailwind imports
├── .env                   # Environment variables
└── tailwind.config.js     # Tailwind configuration
```

## 🎨 Tech Stack

| Technology | Purpose |
|------------|---------|
| **React 18** | UI framework |
| **TypeScript** | Type safety |
| **Vite** | Build tool (fast HMR) |
| **React Router** | Client-side routing |
| **TailwindCSS** | Styling |
| **Axios** | HTTP requests |
| **LocalStorage** | JWT token persistence |

## 🔐 Authentication Flow

### 1. Register/Login
```
User enters credentials → API call → Receive JWT + user data → Save to localStorage → Redirect to dashboard
```

### 2. Protected Routes
```
User visits /dashboard → Check localStorage for token → If token exists: show page → If not: redirect to /login
```

### 3. API Requests
```
Every API request → Axios interceptor adds Authorization header → Backend verifies JWT
```

### 4. Logout
```
User clicks logout → Clear localStorage → Redirect to /login
```

## 🧪 Testing the Frontend

### Step 1: Start Backend
Backend must be running on `http://localhost:3000`

### Step 2: Start Frontend
```powershell
cd frontend
npm run dev
```

### Step 3: Open Browser
Navigate to `http://localhost:5173`

### Step 4: Create Account
1. Click "Sign up"
2. Enter email and password (min 8 chars)
3. You'll be redirected to dashboard

### Step 5: Create Project
1. Enter project name
2. Click "Create Project"
3. Your API key will be displayed

### Step 6: Test Features
- ✅ Copy API key to clipboard
- ✅ Regenerate API key
- ✅ Delete project
- ✅ Logout and login again

## 📋 Key Files Explained

### `src/lib/api.ts`
Axios client with:
- Base URL configuration
- Automatic Authorization header injection
- 401 error handling (auto-logout)

```typescript
// Interceptor adds token to every request
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});
```

### `src/lib/auth.ts`
Auth helpers:
- `setAuth(token, user)` - Save credentials
- `clearAuth()` - Logout
- `getToken()` - Get current token
- `isAuthenticated()` - Check if logged in

### `src/App.tsx`
Routes:
- Public: `/login`, `/register`
- Protected: `/dashboard`
- Redirect: `/` → `/dashboard`

### `src/pages/Dashboard.tsx`
Main features:
- Load projects on mount
- Create/delete/regenerate projects
- Copy API key to clipboard
- Logout

## 🎓 What You Learned

### 1. React with TypeScript
```typescript
interface Project {
  id: string;
  name: string;
  apiKey: string;
  createdAt: string;
}

const [projects, setProjects] = useState<Project[]>([]);
```

### 2. Protected Routes
```typescript
function ProtectedRoute({ children }: { children: React.ReactNode }) {
  return isAuthenticated() ? <>{children}</> : <Navigate to="/login" />;
}
```

### 3. API Integration
```typescript
const handleCreateProject = async (e: React.FormEvent) => {
  e.preventDefault();
  try {
    await createProject(newProjectName);
    await loadProjects();
  } catch (err) {
    setError('Failed to create project');
  }
};
```

### 4. TailwindCSS
```tsx
<button className="px-4 py-2 bg-indigo-600 text-white rounded-md hover:bg-indigo-700">
  Create Project
</button>
```

### 5. Local Storage for Persistence
```typescript
localStorage.setItem('token', token);
localStorage.getItem('token');
localStorage.removeItem('token');
```

## 📈 Interview Questions You Can Answer

**Q: How do you handle authentication in a React app?**
> I use JWT tokens stored in localStorage. After login, the token is saved and automatically added to every API request via an Axios interceptor. Protected routes check for the token before rendering.

**Q: How do you protect routes?**
> I created a `ProtectedRoute` component that checks if the user is authenticated. If not, it redirects to login using React Router's `Navigate` component.

**Q: Why use Axios over fetch?**
> Axios has interceptors for request/response transformation, automatic JSON parsing, better error handling, and simpler API. I use interceptors to automatically add the Authorization header.

**Q: How do you handle API errors?**
> I use try-catch blocks and display user-friendly error messages. The Axios response interceptor catches 401 errors globally and auto-redirects to login.

**Q: Why TailwindCSS?**
> Utility-first CSS lets me build quickly without writing custom CSS. It's production-optimized (purges unused styles) and consistent across the app.

## 🚧 What's Next

**Week 7-8 additions (not built yet):**
- Metrics visualization (line charts with Recharts)
- Real-time updates (WebSockets or polling)
- Endpoint list per project
- Alert configuration UI
- Incident history

**Current MVP covers:**
- ✅ User registration/login
- ✅ Project management
- ✅ API key generation
- ✅ Responsive design

## 🐛 Troubleshooting

**"Network Error" or CORS issues:**
- Check backend is running: `curl http://localhost:3000/health`
- Check CORS is enabled in `backend/src/index.ts`
- Verify `.env` has `FRONTEND_URL=http://localhost:5173`

**"401 Unauthorized" errors:**
- Token might be expired (7-day expiry)
- Clear localStorage and login again
- Check browser console for token

**TailwindCSS styles not working:**
- Verify `tailwind.config.js` has correct content paths
- Check `index.css` has `@tailwind` directives
- Restart dev server

**Can't create project:**
- Check backend logs for errors
- Verify database is running: `docker ps`
- Test API directly: `Invoke-RestMethod http://localhost:3000/projects`

## ✅ Completion Checklist

- ✅ Frontend scaffolded with Vite
- ✅ TailwindCSS configured
- ✅ Login/Register pages
- ✅ Dashboard with projects
- ✅ API integration
- ✅ Protected routes
- ✅ CORS enabled on backend
- ✅ Responsive design

---

**Week Progress:**
- ✅ Backend API (Auth + Projects)
- ✅ Frontend Dashboard
- ⏳ Metrics ingestion (Week 5-6)
- ⏳ Monitoring engine (Week 5-6)
- ⏳ Charts and visualization (Week 7-8)

**You now have a full-stack application!** 🎉
