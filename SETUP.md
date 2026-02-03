# Contest App Setup Guide

## 🚀 Quick Start

### Step 1: Install Flutter Dependencies
```bash
flutter pub get
```

### Step 2: Set Up Supabase

1. **Create a Supabase Project:**
   - Go to [https://supabase.com](https://supabase.com)
   - Click "New Project"
   - Fill in project details
   - Wait for project creation (2-3 minutes)

2. **Get API Credentials:**
   - Go to Settings → API
   - Copy:
     - Project URL
     - `anon` `public` key

3. **Update Config:**
   - Open `lib/core/config/supabase_config.dart`
   - Replace:
     ```dart
     static const String supabaseUrl = 'YOUR_SUPABASE_URL';
     static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
     ```

### Step 3: Create Database Tables

Go to Supabase Dashboard → SQL Editor and run:

```sql
-- 1. Profiles table
CREATE TABLE public.profiles (
  id UUID REFERENCES auth.users PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  username TEXT UNIQUE,
  full_name TEXT,
  avatar_url TEXT,
  role TEXT DEFAULT 'user' CHECK (role IN ('user', 'admin')),
  bio TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Contests table
CREATE TABLE public.contests (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  contest_type TEXT NOT NULL CHECK (contest_type IN ('photo', 'video')),
  status TEXT DEFAULT 'draft' CHECK (status IN ('draft', 'active', 'ended', 'cancelled')),
  start_date TIMESTAMPTZ NOT NULL,
  end_date TIMESTAMPTZ NOT NULL,
  max_submissions INTEGER DEFAULT 1,
  created_by UUID REFERENCES public.profiles(id),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Submissions table
CREATE TABLE public.submissions (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  contest_id UUID REFERENCES public.contests(id) ON DELETE CASCADE,
  user_id UUID REFERENCES public.profiles(id),
  media_url TEXT NOT NULL,
  media_type TEXT NOT NULL,
  caption TEXT,
  status TEXT DEFAULT 'approved' CHECK (status IN ('pending', 'approved', 'rejected')),
  likes_count INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. Votes table
CREATE TABLE public.votes (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  submission_id UUID REFERENCES public.submissions(id) ON DELETE CASCADE,
  user_id UUID REFERENCES public.profiles(id),
  contest_id UUID REFERENCES public.contests(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(submission_id, user_id)
);

-- 5. User contest votes tracking
CREATE TABLE public.user_contest_votes (
  user_id UUID REFERENCES public.profiles(id),
  contest_id UUID REFERENCES public.contests(id) ON DELETE CASCADE,
  votes_used INTEGER DEFAULT 0,
  PRIMARY KEY(user_id, contest_id)
);
```

### Step 4: Enable Row Level Security (RLS)

```sql
-- Enable RLS
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.contests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.votes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_contest_votes ENABLE ROW LEVEL SECURITY;

-- Profiles policies
CREATE POLICY "Public profiles viewable by everyone" 
  ON public.profiles FOR SELECT USING (true);

CREATE POLICY "Users can update own profile" 
  ON public.profiles FOR UPDATE USING (auth.uid() = id);

-- Contests policies
CREATE POLICY "Contests viewable by everyone" 
  ON public.contests FOR SELECT USING (true);

CREATE POLICY "Admins can create contests" 
  ON public.contests FOR INSERT 
  WITH CHECK (EXISTS (
    SELECT 1 FROM public.profiles 
    WHERE id = auth.uid() AND role = 'admin'
  ));

CREATE POLICY "Admins can update own contests" 
  ON public.contests FOR UPDATE 
  USING (created_by = auth.uid());

-- Submissions policies
CREATE POLICY "Submissions viewable by everyone" 
  ON public.submissions FOR SELECT USING (true);

CREATE POLICY "Users can create submissions" 
  ON public.submissions FOR INSERT 
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own submissions" 
  ON public.submissions FOR UPDATE 
  USING (auth.uid() = user_id);

-- Votes policies
CREATE POLICY "Votes viewable by everyone" 
  ON public.votes FOR SELECT USING (true);

CREATE POLICY "Users can create votes" 
  ON public.votes FOR INSERT 
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own votes" 
  ON public.votes FOR DELETE 
  USING (auth.uid() = user_id);

-- User contest votes policies
CREATE POLICY "User contest votes viewable by owner" 
  ON public.user_contest_votes FOR SELECT 
  USING (auth.uid() = user_id);

CREATE POLICY "Users can manage own vote counts" 
  ON public.user_contest_votes FOR ALL 
  USING (auth.uid() = user_id);
```

### Step 5: Create Storage Buckets

1. Go to Storage in Supabase Dashboard
2. Click "New bucket"
3. Create two buckets:
   - **Name:** `contest-media`
     - Public: Yes
   - **Name:** `profile-images`
     - Public: Yes

### Step 6: Create Database Functions

```sql
-- Function to increment likes
CREATE OR REPLACE FUNCTION increment_likes(submission_id UUID)
RETURNS void AS $$
BEGIN
  UPDATE public.submissions 
  SET likes_count = likes_count + 1 
  WHERE id = submission_id;
END;
$$ LANGUAGE plpgsql;

-- Function to decrement likes
CREATE OR REPLACE FUNCTION decrement_likes(submission_id UUID)
RETURNS void AS $$
BEGIN
  UPDATE public.submissions 
  SET likes_count = GREATEST(likes_count - 1, 0)
  WHERE id = submission_id;
END;
$$ LANGUAGE plpgsql;

-- Function to increment user votes
CREATE OR REPLACE FUNCTION increment_user_votes(p_user_id UUID, p_contest_id UUID)
RETURNS void AS $$
BEGIN
  INSERT INTO public.user_contest_votes (user_id, contest_id, votes_used)
  VALUES (p_user_id, p_contest_id, 1)
  ON CONFLICT (user_id, contest_id) 
  DO UPDATE SET votes_used = user_contest_votes.votes_used + 1;
END;
$$ LANGUAGE plpgsql;

-- Function to decrement user votes
CREATE OR REPLACE FUNCTION decrement_user_votes(p_user_id UUID, p_contest_id UUID)
RETURNS void AS $$
BEGIN
  UPDATE public.user_contest_votes 
  SET votes_used = GREATEST(votes_used - 1, 0)
  WHERE user_id = p_user_id AND contest_id = p_contest_id;
END;
$$ LANGUAGE plpgsql;
```

### Step 7: Run the App

```bash
# For Web
flutter run -d chrome

# For Android (with device/emulator connected)
flutter run -d android

# For iOS (macOS only, with device/simulator)
flutter run -d ios
```

## 📱 Testing the App

### Create Admin User

1. Sign up normally in the app
2. Go to Supabase SQL Editor
3. Run:
```sql
UPDATE public.profiles 
SET role = 'admin' 
WHERE email = 'your-email@example.com';
```
4. Sign out and sign in again

### Test Flow

1. **As Admin:**
   - Create a new contest
   - Set title, description, type (photo/video)
   - Set start and end dates

2. **As User:**
   - Browse active contests
   - Submit an entry (photo or video)
   - Vote for other entries (max 5 votes per contest)
   - View leaderboard

## 🔧 Troubleshooting

### Issue: "Failed to load contests"
- Check Supabase URL and anon key in config
- Verify RLS policies are created
- Check browser console for errors

### Issue: "File upload failed"
- Verify storage buckets are public
- Check file size (max 50MB)
- Ensure bucket names match config

### Issue: "Cannot vote"
- Check if user has votes remaining (5 max)
- Verify vote policies in database
- Ensure user is authenticated

### Issue: "Hot reload not working"
- Run `flutter clean`
- Run `flutter pub get`
- Restart app

## 📊 Database Schema

```
profiles
├── id (UUID, PK)
├── email (TEXT)
├── username (TEXT)
├── full_name (TEXT)
├── role (TEXT: 'user' | 'admin')
└── created_at (TIMESTAMP)

contests
├── id (UUID, PK)
├── title (TEXT)
├── description (TEXT)
├── contest_type (TEXT: 'photo' | 'video')
├── status (TEXT: 'draft' | 'active' | 'ended')
├── start_date (TIMESTAMP)
├── end_date (TIMESTAMP)
└── created_by (UUID, FK → profiles)

submissions
├── id (UUID, PK)
├── contest_id (UUID, FK → contests)
├── user_id (UUID, FK → profiles)
├── media_url (TEXT)
├── caption (TEXT)
├── likes_count (INTEGER)
└── created_at (TIMESTAMP)

votes
├── id (UUID, PK)
├── submission_id (UUID, FK → submissions)
├── user_id (UUID, FK → profiles)
└── contest_id (UUID, FK → contests)
```

## 🎨 Customization

### Change Theme Colors
Edit `lib/core/theme/app_theme.dart`:
```dart
static const Color primaryColor = Color(0xFF6C63FF);  // Your color
static const Color secondaryColor = Color(0xFFFF6584); // Your color
```

### Change Vote Limit
Edit `lib/core/constants/app_constants.dart`:
```dart
static const int maxLikesPerContest = 5; // Your limit
```

### Change File Size Limit
Edit `lib/core/constants/app_constants.dart`:
```dart
static const int maxFileSize = 50 * 1024 * 1024; // 50MB (in bytes)
```

## 🚢 Deployment

### Web
```bash
flutter build web --release
# Deploy 'build/web' folder to:
# - Firebase Hosting
# - Netlify
# - Vercel
```

### Android
```bash
flutter build apk --release  # For APK
flutter build appbundle --release  # For Play Store
```

### iOS
```bash
flutter build ios --release
# Open Xcode and archive for App Store
```

## 📈 Next Steps

- [ ] Add email verification
- [ ] Add forgot password
- [ ] Add profile editing
- [ ] Add contest search/filter
- [ ] Add push notifications
- [ ] Add winner badges
- [ ] Add social sharing
- [ ] Add analytics

## 💰 Estimated Costs (Supabase)

- **Free tier:** Good for development and first 1,000 users
- **Pro ($25/month):** 5K-50K users
- Scale as needed

## 📚 Learn More

- [Flutter Documentation](https://flutter.dev/docs)
- [Supabase Documentation](https://supabase.com/docs)
- [Provider State Management](https://pub.dev/packages/provider)

---
Need help? Check the README.md or create an issue!
