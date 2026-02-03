# Contest App - System Flow Diagram

## 📱 Application Flow

```
┌─────────────────────────────────────────────────────────────┐
│                        SPLASH SCREEN                         │
│                   (Checking auth status)                     │
└──────────────┬──────────────────────────────┬───────────────┘
               │                               │
         Not Logged In                    Logged In
               │                               │
               ▼                               ▼
    ┌──────────────────┐            ┌──────────────────┐
    │  LOGIN SCREEN    │            │   Check Role     │
    │  - Sign In       │            └────┬────────┬────┘
    │  - Sign Up Link  │                 │        │
    └──────────┬───────┘          User   │        │  Admin
               │                          │        │
               ▼                          ▼        ▼
    ┌──────────────────┐       ┌──────────────┐  ┌──────────────┐
    │ REGISTER SCREEN  │       │ CONTEST LIST │  │ADMIN DASHBOARD│
    │  - Full Name     │       │   SCREEN     │  │   SCREEN      │
    │  - Username      │       └──────┬───────┘  └──────┬────────┘
    │  - Email         │              │                  │
    │  - Password      │              │                  │
    └──────────┬───────┘              │                  │
               │                      │                  │
               └──────────────────────┘                  │
                         │                               │
                         ▼                               ▼
```

## 🎯 User Journey

### 1. Authentication Flow
```
Sign Up → Email → Username → Password → Create Profile → Contest List
                                                        ↓
Sign In → Email → Password ──────────────────────────→ Contest List
```

### 2. Contest Participation Flow
```
Browse Contests → Select Contest → View Details
                                      ↓
                        ┌─────────────┴─────────────┐
                        ▼                           ▼
                Submit Entry              Vote for Entries
                     ↓                           ↓
            Upload Photo/Video         Click Like (Max 5)
                     ↓                           ↓
              Add Caption                 See Vote Count
                     ↓                           ↓
                  Submit ─────────────────→ Entry Added
```

### 3. Admin Flow
```
Admin Dashboard → Create Contest
                       ↓
              Set Contest Details
              ┌─────────┴─────────┐
              ▼                   ▼
           Title              Contest Type
              ↓                   ↓
         Description         Photo/Video
              ↓                   ↓
           Dates            Start/End
              ↓                   ↓
              └─────────┬─────────┘
                        ▼
                  Create Contest
                        ↓
                  View Dashboard
```

## 🗄️ Database Structure

```
┌──────────────────────────────────────────────────────────────┐
│                        SUPABASE                               │
├──────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌─────────────┐      ┌──────────────┐     ┌──────────────┐ │
│  │  PROFILES   │      │   CONTESTS   │     │ SUBMISSIONS  │ │
│  ├─────────────┤      ├──────────────┤     ├──────────────┤ │
│  │ id          │◄─┐   │ id           │◄─┐  │ id           │ │
│  │ email       │  │   │ title        │  │  │ contest_id   │─┤
│  │ username    │  │   │ description  │  │  │ user_id      │─┤
│  │ full_name   │  │   │ contest_type │  │  │ media_url    │ │
│  │ role        │  │   │ status       │  │  │ caption      │ │
│  │ avatar_url  │  │   │ start_date   │  │  │ likes_count  │ │
│  │ bio         │  │   │ end_date     │  │  │ status       │ │
│  └─────────────┘  │   │ created_by   │──┘  └──────────────┘ │
│                   │   └──────────────┘           │           │
│                   │                               │           │
│                   │   ┌──────────────┐           │           │
│                   │   │    VOTES     │           │           │
│                   │   ├──────────────┤           │           │
│                   │   │ id           │           │           │
│                   │   │ submission_id│───────────┘           │
│                   └───│ user_id      │                       │
│                       │ contest_id   │                       │
│                       └──────────────┘                       │
│                                                               │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │                    STORAGE BUCKETS                       │ │
│  ├─────────────────────────────────────────────────────────┤ │
│  │  contest-media/    - User submissions (photos/videos)   │ │
│  │  profile-images/   - User avatars                       │ │
│  └─────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────┘
```

## 🔐 Security Model

```
ROW LEVEL SECURITY (RLS)
├── Profiles
│   ├── SELECT: Everyone can view
│   └── UPDATE: Users can update own profile
│
├── Contests
│   ├── SELECT: Everyone can view
│   ├── INSERT: Admins only
│   └── UPDATE: Creator only
│
├── Submissions
│   ├── SELECT: Everyone can view
│   ├── INSERT: Authenticated users
│   └── UPDATE: Submission owner only
│
└── Votes
    ├── SELECT: Everyone can view
    ├── INSERT: Authenticated users
    └── DELETE: Vote owner only
```

## 📊 State Management

```
┌────────────────────────────────────────────────────────┐
│                    PROVIDER PATTERN                     │
├────────────────────────────────────────────────────────┤
│                                                         │
│  ┌─────────────────┐        ┌────────────────────┐    │
│  │  AuthProvider   │        │  ContestProvider   │    │
│  ├─────────────────┤        ├────────────────────┤    │
│  │ currentUser     │        │ contests           │    │
│  │ isAuthenticated │        │ submissions        │    │
│  │ isLoading       │        │ userVotesUsed      │    │
│  │                 │        │                    │    │
│  │ signIn()        │        │ loadContests()     │    │
│  │ signUp()        │        │ submitEntry()      │    │
│  │ signOut()       │        │ toggleVote()       │    │
│  │ updateProfile() │        │ createContest()    │    │
│  └─────────────────┘        └────────────────────┘    │
│         │                            │                 │
│         └────────────┬───────────────┘                 │
│                      ▼                                 │
│           ┌──────────────────────┐                     │
│           │    UI WIDGETS        │                     │
│           │   (Auto-rebuild)     │                     │
│           └──────────────────────┘                     │
└────────────────────────────────────────────────────────┘
```

## 🎨 Screen Hierarchy

```
main.dart (MaterialApp)
│
├── SplashScreen (Initial)
│   └── Checks authentication
│       ├── Not logged in → LoginScreen
│       └── Logged in
│           ├── User → ContestListScreen
│           └── Admin → AdminDashboardScreen
│
├── Authentication Screens
│   ├── LoginScreen
│   │   └── Link to RegisterScreen
│   └── RegisterScreen
│       └── Back to LoginScreen
│
├── User Screens
│   ├── ContestListScreen (Tabs: Active, Upcoming, Ended)
│   │   ├── Toolbar: Profile Icon
│   │   └── Contest Cards (Click to open)
│   │       └── ContestDetailScreen
│   │           ├── Contest Info
│   │           ├── Submission Grid
│   │           │   └── SubmissionCard (with vote button)
│   │           └── FAB: Submit Entry
│   │               └── SubmissionUploadScreen
│   │                   ├── Pick Media
│   │                   ├── Add Caption
│   │                   └── Submit Button
│   │
│   └── ProfileScreen
│       ├── User Info
│       └── Sign Out Button
│
└── Admin Screens
    ├── AdminDashboardScreen
    │   ├── Stats Cards
    │   ├── Contest List
    │   └── FAB: Create Contest
    │       └── CreateContestScreen
    │           ├── Title Input
    │           ├── Description Input
    │           ├── Type Selection (Photo/Video)
    │           ├── Date Pickers
    │           └── Create Button
    │
    └── Profile Screen (Same as user)
```

## 🔄 Data Flow

```
USER ACTION → PROVIDER METHOD → SERVICE CALL → SUPABASE
                    ↓
                notifyListeners()
                    ↓
             UI AUTO-UPDATES
```

Example: Submitting an Entry
```
1. User clicks "Submit Entry"
2. User picks photo/video
3. User adds caption
4. User clicks "Submit"
5. ContestProvider.submitEntry() called
6. ContestService uploads file to Storage
7. ContestService creates submission record
8. Provider notifies listeners
9. UI updates with new submission
```

Example: Voting
```
1. User clicks like button
2. ContestProvider.toggleVote() called
3. ContestService adds/removes vote
4. Database triggers update like count
5. Provider refreshes submissions
6. UI shows updated vote count
```

## 📱 Widget Tree

```
MaterialApp
└── MultiProvider
    ├── AuthProvider
    └── ContestProvider
        └── MaterialApp
            └── SplashScreen / LoginScreen / MainScreen
                └── Scaffold
                    ├── AppBar
                    ├── Body (Content)
                    └── FloatingActionButton (optional)
```

## 🌐 Platform Support

```
┌──────────────────────────────────────────────────┐
│              SINGLE FLUTTER CODEBASE             │
├──────────────────────────────────────────────────┤
│                                                   │
│  ┌─────────┐  ┌──────────┐  ┌─────────────────┐ │
│  │   WEB   │  │ ANDROID  │  │      iOS        │ │
│  ├─────────┤  ├──────────┤  ├─────────────────┤ │
│  │ Chrome  │  │ Phone    │  │   iPhone        │ │
│  │ Firefox │  │ Tablet   │  │   iPad          │ │
│  │ Safari  │  │          │  │                 │ │
│  │ Edge    │  │          │  │                 │ │
│  └─────────┘  └──────────┘  └─────────────────┘ │
│       │             │                │           │
│       └─────────────┴────────────────┘           │
│                     │                            │
│              ┌──────▼──────┐                     │
│              │   FLUTTER   │                     │
│              │   ENGINE    │                     │
│              └─────────────┘                     │
└──────────────────────────────────────────────────┘
```

## 🔧 Tech Stack Visualization

```
┌──────────────────────────────────────────────────────┐
│                   PRESENTATION                        │
│  ┌────────────────────────────────────────────────┐  │
│  │ Flutter Widgets (Material 3)                   │  │
│  │ - Screens, Cards, Buttons, Forms               │  │
│  └────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────┘
                          │
┌──────────────────────────────────────────────────────┐
│                  STATE MANAGEMENT                     │
│  ┌────────────────────────────────────────────────┐  │
│  │ Provider                                       │  │
│  │ - AuthProvider, ContestProvider                │  │
│  └────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────┘
                          │
┌──────────────────────────────────────────────────────┐
│                   BUSINESS LOGIC                      │
│  ┌────────────────────────────────────────────────┐  │
│  │ Services                                       │  │
│  │ - AuthService, ContestService                  │  │
│  └────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────┘
                          │
┌──────────────────────────────────────────────────────┐
│                       DATA                            │
│  ┌────────────────────────────────────────────────┐  │
│  │ Models                                         │  │
│  │ - User, Contest, Submission                    │  │
│  └────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────┘
                          │
┌──────────────────────────────────────────────────────┐
│                      BACKEND                          │
│  ┌────────────────────────────────────────────────┐  │
│  │ Supabase                                       │  │
│  │ - PostgreSQL Database                          │  │
│  │ - Authentication                               │  │
│  │ - Storage                                      │  │
│  │ - Row Level Security                           │  │
│  └────────────────────────────────────────────────┘  │
└──────────────────────────────────────────────────────┘
```

---

This diagram shows how all components work together in your contest app!
