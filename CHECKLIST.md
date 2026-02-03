# 🎯 Contest App - Complete Setup Checklist

Use this checklist to set up your contest app step by step.

---

## ✅ PRE-SETUP CHECKLIST

- [x] Flutter installed and working (`flutter doctor`)
- [x] Code editor ready (VS Code recommended)
- [x] Git installed (optional but recommended)
- [x] Chrome browser (for web testing)
- [ ] Supabase account created
- [ ] Project folder opened in editor

---

## 📋 SETUP CHECKLIST (Follow in Order)

### Phase 1: Supabase Setup (~10 minutes)

#### Step 1.1: Create Supabase Project
- [ ] Go to [https://supabase.com](https://supabase.com)
- [ ] Click "New Project"
- [ ] Enter project name: `contest-app`
- [ ] Create strong database password (save it!)
- [ ] Select region (closest to you)
- [ ] Click "Create new project"
- [ ] Wait for project to finish setting up (~2 minutes)

#### Step 1.2: Get API Credentials
- [ ] Go to Settings → API in Supabase dashboard
- [ ] Copy "Project URL" (looks like: `https://xxxxx.supabase.co`)
- [ ] Copy "anon public" key (long string)
- [ ] Keep these safe!

#### Step 1.3: Update Flutter Config
- [ ] Open file: `lib/core/config/supabase_config.dart`
- [ ] Replace `'YOUR_SUPABASE_URL'` with your Project URL
- [ ] Replace `'YOUR_SUPABASE_ANON_KEY'` with your anon key
- [ ] Save file

---

### Phase 2: Database Setup (~5 minutes)

#### Step 2.1: Create Tables
- [ ] Go to SQL Editor in Supabase dashboard
- [ ] Click "New query"
- [ ] Copy SQL from `SETUP.md` section "Create Database Tables"
- [ ] Paste into SQL editor
- [ ] Click "Run" or press Ctrl+Enter
- [ ] Verify: Should see "Success. No rows returned"

#### Step 2.2: Enable Row Level Security
- [ ] Copy RLS SQL from `SETUP.md` section "Enable Row Level Security"
- [ ] Paste into new SQL query
- [ ] Run the query
- [ ] Verify: Tables now have security enabled

#### Step 2.3: Create Database Functions
- [ ] Copy functions SQL from `SETUP.md` section "Create Database Functions"
- [ ] Paste into new SQL query
- [ ] Run the query
- [ ] Verify: Functions created successfully

#### Step 2.4: Verify Tables
- [ ] Go to Table Editor in Supabase
- [ ] Check these tables exist:
  - [ ] profiles
  - [ ] contests
  - [ ] submissions
  - [ ] votes
  - [ ] user_contest_votes

---

### Phase 3: Storage Setup (~2 minutes)

#### Step 3.1: Create Buckets
- [ ] Go to Storage in Supabase dashboard
- [ ] Click "New bucket"
- [ ] Create bucket 1:
  - Name: `contest-media`
  - Public: Yes (toggle on)
  - Click "Create bucket"
- [ ] Create bucket 2:
  - Name: `profile-images`
  - Public: Yes (toggle on)
  - Click "Create bucket"

#### Step 3.2: Verify Storage
- [ ] Both buckets appear in storage list
- [ ] Both show as "Public" ✅

---

### Phase 4: Run the App (~2 minutes)

#### Step 4.1: Install Dependencies
- [ ] Open terminal in project folder
- [ ] Run: `flutter pub get`
- [ ] Wait for completion
- [ ] Verify: "Got dependencies!" message

#### Step 4.2: First Run (Web)
- [ ] Run: `flutter run -d chrome`
- [ ] Wait for app to compile (~1-2 minutes first time)
- [ ] Browser should open automatically
- [ ] Verify: Splash screen appears

#### Step 4.3: Test Basic Flow
- [ ] Splash screen → Login screen (should redirect)
- [ ] Click "Sign Up"
- [ ] Fill registration form
- [ ] Click "Sign Up"
- [ ] Verify: Redirects to contest list

---

## 🧪 TESTING CHECKLIST

### Authentication Tests
- [ ] Sign up with new account
- [ ] Sign out
- [ ] Sign in with created account
- [ ] Account appears in Supabase Auth users

### User Flow Tests
- [ ] Browse contests (should be empty initially)
- [ ] View profile
- [ ] Profile shows correct info

### Admin Setup
- [ ] Go to Supabase SQL Editor
- [ ] Run:
  ```sql
  UPDATE public.profiles 
  SET role = 'admin' 
  WHERE email = 'your-email@example.com';
  ```
  (Replace with your email)
- [ ] Sign out from app
- [ ] Sign in again
- [ ] Verify: Redirects to Admin Dashboard ✅

### Admin Flow Tests
- [ ] Create a test contest
  - Title: "Best Sunset Photo"
  - Description: "Submit your best sunset photo"
  - Type: Photo
  - Start: Today
  - End: 7 days from now
- [ ] Click "Create Contest"
- [ ] Verify: Contest appears in dashboard

### User Contest Tests
- [ ] Sign out (or open incognito)
- [ ] Sign up as new user (not admin)
- [ ] Browse contests
- [ ] Verify: See the contest you created
- [ ] Click on contest
- [ ] Click "Submit Entry"
- [ ] Upload a test photo
- [ ] Add caption (optional)
- [ ] Click "Submit Entry"
- [ ] Verify: Entry appears in contest

### Voting Tests
- [ ] Sign in as different user
- [ ] View contest
- [ ] Click like on a submission
- [ ] Verify: Like count increases
- [ ] Verify: Vote count shows (1/5)
- [ ] Try voting 5 times
- [ ] Verify: Cannot vote more than 5 times

---

## 🔍 VERIFICATION CHECKLIST

### Backend (Supabase)
- [ ] Project created
- [ ] All 5 tables exist
- [ ] RLS enabled on all tables
- [ ] Storage buckets created (2)
- [ ] Functions created (4)

### Frontend (Flutter)
- [ ] Dependencies installed
- [ ] Config updated with Supabase credentials
- [ ] App runs without errors
- [ ] No console errors

### Features Working
- [ ] Sign up works
- [ ] Sign in works
- [ ] Contest browsing works
- [ ] Contest creation works (admin)
- [ ] Submission upload works
- [ ] Voting works
- [ ] Profile displays
- [ ] Sign out works

---

## 🚀 DEPLOYMENT CHECKLIST (Optional)

### Web Deployment
- [ ] Run: `flutter build web --release`
- [ ] Deploy `build/web` folder to:
  - [ ] Netlify, or
  - [ ] Vercel, or
  - [ ] Firebase Hosting

### Android Deployment
- [ ] Update `android/app/build.gradle` with your info
- [ ] Run: `flutter build apk --release`
- [ ] Test APK on device
- [ ] Upload to Google Play Store (if publishing)

### iOS Deployment (macOS only)
- [ ] Update Xcode project settings
- [ ] Run: `flutter build ios --release`
- [ ] Open in Xcode
- [ ] Archive and upload to App Store (if publishing)

---

## 📊 PERFORMANCE CHECKLIST

- [ ] Images load quickly
- [ ] Voting is responsive
- [ ] No lag when scrolling
- [ ] File uploads complete successfully
- [ ] App doesn't crash

---

## 🔐 SECURITY CHECKLIST

- [ ] Supabase keys not committed to Git
- [ ] RLS policies active
- [ ] Storage buckets have correct permissions
- [ ] Users can only edit their own content
- [ ] Admins can only create contests
- [ ] Vote limits enforced

---

## 📱 PLATFORM-SPECIFIC CHECKLIST

### Web
- [ ] Runs in Chrome
- [ ] Runs in Firefox
- [ ] Runs in Safari
- [ ] Runs in Edge
- [ ] Responsive on mobile browsers
- [ ] Image upload works
- [ ] Video upload works

### Android
- [ ] Runs on emulator
- [ ] Runs on physical device
- [ ] Permissions requested correctly
- [ ] File picker works
- [ ] Camera works (if using)

### iOS
- [ ] Runs on simulator
- [ ] Runs on physical device
- [ ] Permissions requested correctly
- [ ] File picker works
- [ ] Camera works (if using)

---

## 🎨 CUSTOMIZATION CHECKLIST (Optional)

- [ ] Changed app colors
- [ ] Updated app name
- [ ] Added custom logo
- [ ] Modified vote limits
- [ ] Adjusted file size limits
- [ ] Customized theme

---

## 📚 DOCUMENTATION CHECKLIST

- [ ] Read README.md
- [ ] Followed SETUP.md
- [ ] Reviewed ARCHITECTURE.md
- [ ] Understand database schema
- [ ] Know how to add features

---

## 🎯 FINAL CHECKLIST

Before considering setup complete:

- [ ] All tables created
- [ ] All RLS policies active
- [ ] Storage configured
- [ ] App runs without errors
- [ ] Can sign up/in
- [ ] Can create contests (admin)
- [ ] Can submit entries (user)
- [ ] Can vote (user)
- [ ] Vote limits enforced
- [ ] Profile works
- [ ] Sign out works

---

## 🎉 COMPLETION

If all items are checked:

✅ **Your contest app is fully set up and ready to use!**

---

## 📞 TROUBLESHOOTING

If something doesn't work:

1. Check `SETUP.md` for detailed instructions
2. Verify Supabase credentials in config
3. Check browser console for errors
4. Verify database tables exist
5. Ensure storage buckets are public
6. Try `flutter clean` and `flutter pub get`

---

## 🚀 NEXT STEPS

After setup:

1. Create your first contest
2. Invite beta testers
3. Gather feedback
4. Iterate and improve
5. Launch publicly!

---

**Time to Complete Setup:** ~20 minutes
**Skill Level Required:** Beginner-friendly

Good luck! 🎊
