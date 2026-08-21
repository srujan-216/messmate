# 📁 MessMate - Complete Files Guide

## 📚 Documentation Files (Read These)

### 🚀 Start With These:
| File | Purpose | Read Time |
|------|---------|-----------|
| **START_HERE.md** | Instructions to run the app on your machine | 5 min |
| **QUICKSTART.md** | Ultra-fast 2-minute setup | 2 min |
| **SETUP.md** | Detailed setup & troubleshooting | 10 min |

### 📖 Reference Guides:
| File | Purpose | When to Read |
|------|---------|------------|
| **README.md** | Full project overview & features | Once, for context |
| **PROJECT_STATUS.md** | Detailed status report | When you need details |
| **RUN_LOCALLY.md** | Local development guide | When developing |
| **FILES_GUIDE.md** | This file - all files explained | Now! |

---

## 🚀 Setup & Launch Files

### Scripts (Make Running Easier)
| File | Platform | How to Use |
|------|----------|-----------|
| **run-local.bat** | Windows | Double-click or `run-local.bat` |
| **run-local.sh** | Mac/Linux | `chmod +x run-local.sh && ./run-local.sh` |
| **pubspec.yaml** | All | Dependencies config (auto-used by `flutter pub get`) |

### Configuration Files
| File | Purpose |
|------|---------|
| **.env.development** | Local backend config (if running backend locally) |
| **.env.production** | Production backend config (auto-used) |
| **.gitignore** | What git ignores |

---

## 💻 Source Code (Dart/Flutter)

### 📱 UI Screens (`lib/screens/`)

#### Student Screens
| File | Purpose | Features |
|------|---------|----------|
| **login_screen.dart** | Login page | User authentication |
| **student_dashboard.dart** | Home page | Wallet display, quick actions |
| **book_meals_screen.dart** | Meal booking | Book breakfast/lunch/snacks/dinner |
| **my_tokens_screen.dart** | Token history | View usage by date range |
| **redeem_meal_screen.dart** | Redemption | Select meal to scan QR |
| **qr_scanner_screen.dart** | QR scanner | Scan meal QR codes |
| **student_menu_screen.dart** | Menu view | See daily meals |
| **meal_history_screen.dart** | History | Past redemptions |
| **student_profile_screen.dart** | Profile | User info |

#### Admin Screens
| File | Purpose | Features |
|------|---------|----------|
| **admin_dashboard.dart** | Admin home | Stats, quick actions |
| **create_student_screen.dart** | Add students | Create new accounts |
| **view_students_screen.dart** | Manage students | Edit/delete accounts |
| **manage_menu_screen.dart** | Menu management | Publish daily menus |
| **generate_meal_qr_screen.dart** | QR generation | Start meal sessions |
| **daily_bookings_screen.dart** | Bookings view | Today's meal counts |
| **admin_tokens_screen.dart** | Token operations | Allocate, approve, return tokens |
| **reports_screen.dart** | Reports | Analytics & Excel export |

#### Other Screens
| File | Purpose |
|------|---------|
| **change_password_screen.dart** | Change user password |
| **change_admin_password_screen.dart** | Admin password change |

### 🔧 Services (`lib/services/`)

#### Core Services
| File | Lines | Purpose |
|------|-------|---------|
| **api_service.dart** | 700+ | REST API client, all 25+ endpoints |
| **socket_service.dart** | 400+ | Real-time Socket.IO updates |
| **auth_service.dart** | 300+ | JWT authentication, token storage |
| **error_handler.dart** | 200+ | User-friendly error messages |
| **offline_queue.dart** | 250+ | Queue actions when offline |
| **pwa_service.dart** | 350+ | PWA (offline, install) features |

#### Old/Legacy Services (Still Used)
| File | Purpose |
|------|---------|
| **api_service.dart** | Legacy API client |
| **api_client.dart** | HTTP client setup |
| **booking_service.dart** | Meal booking operations |
| **token_service.dart** | Token operations |
| **wallet_service.dart** | Wallet operations |
| **meal_service.dart** | Meal operations |
| **admin_token_service.dart** | Admin token operations |

### 🏗️ State Management (`lib/providers/`)

| File | Purpose |
|------|---------|
| **app_provider.dart** | Central state management |
| **auth_provider.dart** | Authentication state (legacy) |

### 🎨 UI Components (`lib/widgets/`)

| File | Purpose | Components |
|------|---------|-----------|
| **branding.dart** | App branding | Header, footer, credits |
| **meal_wallet_card.dart** | Wallet display | Token card widget |
| **pwa_widgets.dart** | PWA components | Offline indicator, install button, etc. |

### 📦 Models (`lib/models/`)

Data structures for type safety.

### 🎨 Theme (`lib/theme.dart`)

Color palette, typography, design tokens.

### 🚀 Entry Point

| File | Purpose |
|------|---------|
| **main.dart** | App startup, Provider setup |

---

## 🔙 Backend Code (`backend/`)

### Server Files
| File | Purpose |
|------|---------|
| **server.js** | Express.js API setup |
| **Dockerfile** | Container setup |
| **.dockerignore** | What to exclude from Docker |

### Controllers & Routes
| File | Purpose |
|------|---------|
| **auth-controller.js** | Login/logout APIs |
| **meal-controller.js** | Meal operations |
| **booking-controller.js** | Booking operations |
| **token-controller.js** | Token operations |
| **wallet-controller.js** | Wallet operations |
| **admin-controller.js** | Admin operations |
| **report-controller.js** | Reports & export |

### Database & Services
| File | Purpose |
|------|---------|
| **meal-service.js** | Meal business logic |
| **booking-service.js** | Booking business logic |
| **token-service.js** | Token business logic |
| **wallet-service.js** | Wallet business logic |
| **models/** | Mongoose schemas |

### Utilities
| File | Purpose |
|------|---------|
| **error-handler.js** | Error handling |
| **validator.js** | Input validation |
| **transaction-support.js** | MongoDB transactions |
| **middleware.js** | Express middleware |

---

## 🌐 Web & PWA Files (`web/`)

| File | Purpose |
|------|---------|
| **index.html** | Web entry point, PWA setup |
| **manifest.json** | PWA app manifest |
| **flutter_service_worker.js** | Offline caching, 3 strategies |
| **icons/** | App icons (all sizes) |

---

## ⚙️ CI/CD & Deployment (`.github/workflows/`)

| File | Purpose | Runs When |
|------|---------|-----------|
| **deploy-backend.yml** | Backend deployment to Render | Push to main |
| **deploy-frontend.yml** | Frontend deployment to Vercel | Push to main |

---

## 📋 Configuration Files

| File | Purpose |
|------|---------|
| **pubspec.yaml** | Flutter dependencies |
| **pubspec.lock** | Locked dependency versions |
| **.gitignore** | Git ignore rules |
| **.env.development** | Local development config |
| **.env.production** | Production config |
| **docker-compose.yml** | Local Docker setup |
| **analysis_options.yaml** | Linter config |

---

## 📊 Size & Complexity

| Category | Count | Files |
|----------|-------|-------|
| Screens | 20+ | In `lib/screens/` |
| Services | 6+ | In `lib/services/` |
| API Endpoints | 25+ | In `backend/controllers/` |
| Widgets | 50+ | Reusable components |
| Models | 15+ | Data structures |

---

## 🧹 Cleanup Summary

### Removed (21 files deleted today)
- PWA_BUILD_GUIDE.md
- PWA_SUMMARY.md
- INTEGRATION_STEP_BY_STEP.md
- INTEGRATION_SNIPPETS.md
- And 17 more temporary guides...

### Kept (Essential only)
- README.md - Main docs
- SETUP.md - Setup guide
- START_HERE.md - Quick start
- PROJECT_STATUS.md - Status
- QUICKSTART.md - Fast setup
- RUN_LOCALLY.md - Dev guide
- FILES_GUIDE.md - This file

---

## 🎯 Which Files Do What

### To Run the App
1. Use: `run-local.bat` or `run-local.sh`
2. Or manually: `flutter pub get` then `flutter run -d chrome`
3. Read: `START_HERE.md` for detailed instructions

### To Understand the Project
1. Start: `README.md`
2. Then: `PROJECT_STATUS.md`
3. Reference: This file (`FILES_GUIDE.md`)

### To Modify Features
1. Edit: `lib/screens/*.dart` (UI)
2. Edit: `backend/controllers/*.js` (API)
3. Edit: `lib/services/*.dart` (Logic)

### To Deploy
1. Read: `.github/workflows/*.yml` (CI/CD)
2. Just: `git push origin main`
3. Everything auto-deploys!

---

## 📂 Directory Structure

```
MessMate/
├── lib/                          # Flutter app source
│   ├── main.dart                # Entry point
│   ├── theme.dart               # Design system
│   ├── screens/                 # 20+ UI screens
│   ├── services/                # 6+ services
│   ├── providers/               # State management
│   ├── widgets/                 # UI components
│   ├── models/                  # Data structures
│   └── utils/                   # Utilities
├── backend/                     # Node.js backend
│   ├── server.js                # Express app
│   ├── controllers/             # API handlers
│   ├── services/                # Business logic
│   ├── models/                  # Database schemas
│   ├── Dockerfile               # Containerization
│   └── package.json             # Dependencies
├── web/                         # PWA files
│   ├── index.html               # Entry point
│   ├── manifest.json            # App manifest
│   ├── flutter_service_worker.js # Offline
│   └── icons/                   # App icons
├── .github/
│   └── workflows/               # CI/CD
│       ├── deploy-backend.yml   # Backend deploy
│       └── deploy-frontend.yml  # Frontend deploy
├── README.md                    # Main documentation
├── QUICKSTART.md               # 2-minute setup
├── SETUP.md                    # Detailed setup
├── START_HERE.md               # Run instructions
├── RUN_LOCALLY.md              # Dev guide
├── PROJECT_STATUS.md           # Status report
├── FILES_GUIDE.md              # This file
├── run-local.bat               # Windows launcher
├── run-local.sh                # Mac/Linux launcher
├── pubspec.yaml                # Flutter deps
├── docker-compose.yml          # Local Docker
└── .gitignore                  # Git config
```

---

## ✅ Quick Navigation

| Goal | File to Read | File to Edit |
|------|-------------|-------------|
| Get started | START_HERE.md | - |
| Understand project | README.md | - |
| Check status | PROJECT_STATUS.md | - |
| View all files | This file (FILES_GUIDE.md) | - |
| Change UI | - | lib/screens/*.dart |
| Change API | - | backend/controllers/*.js |
| Add feature | - | Multiple files |
| Run locally | RUN_LOCALLY.md | - |
| Deploy | - | Just git push! |

---

**Last Updated:** 2026-08-21  
**Total Files:** 100+  
**Lines of Code:** 15,000+  
**Status:** ✅ Production Ready

---

## 📞 Need Help?

1. **To run:** Read `START_HERE.md`
2. **To understand:** Read `README.md`
3. **To develop:** Read `RUN_LOCALLY.md`
4. **To deploy:** Just `git push origin main`
5. **For details:** Read `PROJECT_STATUS.md`

🎉 **Everything is ready to go!**
