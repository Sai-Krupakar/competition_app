# Contest App - Flutter + Supabase

A cross-platform contest application where admins can host creative contests and users compete by submitting entries and voting.

## Features

### User Features
- 🔐 Authentication (Sign up, Sign in, Password reset)
- 🎨 Browse active contests
- 📸 Submit photos/videos for contests
- 👍 Vote for favorite entries (5 likes per contest)
- 🏆 View contest winners and leaderboards
- 👤 User profile management

### Admin Features
- ➕ Create and manage contests
- 🎯 Set contest rules and deadlines
- 🎬 Choose contest type (photo/video)
- 📊 Monitor submissions and votes
- 🏅 Announce top 3 winners

## Tech Stack

- **Frontend**: Flutter (Android, iOS, Web)
- **Backend**: Supabase (PostgreSQL + Auth + Storage)
- **State Management**: Provider
- **UI**: Material 3 with Google Fonts

## Setup Instructions

### Prerequisites
- Flutter SDK (3.0+)
- Dart SDK
- Android Studio / Xcode (for mobile)
- A Supabase account

### 1. Install Flutter
```bash
# Check Flutter installation
flutter doctor
```

### 2. Clone and Install Dependencies
```bash
cd Idea2
flutter pub get
```

### 3. Supabase Setup

#### Create Supabase Project
1. Go to [https://supabase.com](https://supabase.com)
2. Create a new project
3. Copy your project URL and anon key

Project Name: Idea2
Password: Competition@2026Idea2
Project URL: https://irttksdffrjahvzcxixy.supabase.co
Publishable API Key: sb_publishable_PDQPzh_GjqmsksFWNtQ0Zw_nDN7F4-C
AnonKey: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImlydHRrc2RmZnJqYWh2emN4aXh5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njk4NzE4ODYsImV4cCI6MjA4NTQ0Nzg4Nn0.Y2uaJ9dXjBwysCk1vSw8hcM2yIvgBdVjbsm1BSi56dA

#### Configure App
Update `lib/core/config/supabase_config.dart`:
```dart
static const String supabaseUrl = 'https://your-project.supabase.co';
static const String supabaseAnonKey = 'your-anon-key';
```

#### Create Database Tables
Run these SQL commands in Supabase SQL Editor:

```sql
-- Users table (extends Supabase auth.users)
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

-- Contests table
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

-- Submissions table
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

-- Votes table
CREATE TABLE public.votes (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  submission_id UUID REFERENCES public.submissions(id) ON DELETE CASCADE,
  user_id UUID REFERENCES public.profiles(id),
  contest_id UUID REFERENCES public.contests(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(submission_id, user_id)
);

-- User votes count per contest
CREATE TABLE public.user_contest_votes (
  user_id UUID REFERENCES public.profiles(id),
  contest_id UUID REFERENCES public.contests(id) ON DELETE CASCADE,
  votes_used INTEGER DEFAULT 0,
  PRIMARY KEY(user_id, contest_id)
);

-- Enable Row Level Security
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.contests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.votes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_contest_votes ENABLE ROW LEVEL SECURITY;

-- Profiles policies
CREATE POLICY "Public profiles are viewable by everyone" 
  ON public.profiles FOR SELECT USING (true);

CREATE POLICY "Users can update own profile" 
  ON public.profiles FOR UPDATE USING (auth.uid() = id);

-- Contests policies
CREATE POLICY "Contests are viewable by everyone" 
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
CREATE POLICY "Submissions are viewable by everyone" 
  ON public.submissions FOR SELECT USING (true);

CREATE POLICY "Users can create submissions" 
  ON public.submissions FOR INSERT 
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own submissions" 
  ON public.submissions FOR UPDATE 
  USING (auth.uid() = user_id);

-- Votes policies
CREATE POLICY "Votes are viewable by everyone" 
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

#### Create Storage Buckets
1. Go to Storage in Supabase Dashboard
2. Create two buckets:
   - `contest-media` (public)
   - `profile-images` (public)

### 4. Run the App

```bash
# Web
flutter run -d chrome

# Android
flutter run -d android

# iOS
flutter run -d ios
```

## Project Structure

```
lib/
├── core/
│   ├── config/          # Supabase configuration
│   ├── constants/       # App constants
│   ├── providers/       # State management
│   ├── services/        # API services
│   ├── theme/          # App theme
│   └── utils/          # Helper functions
├── features/
│   ├── auth/           # Authentication screens
│   ├── contests/       # Contest screens
│   ├── admin/          # Admin panel
│   └── profile/        # User profile
└── shared/
    └── widgets/        # Reusable components
```

## Default Admin Setup

To create an admin user:
1. Sign up normally in the app
2. Run this SQL in Supabase:
```sql
UPDATE public.profiles 
SET role = 'admin' 
WHERE email = 'your-email@example.com';
```

## Development

```bash
# Format code
flutter format .

# Analyze code
flutter analyze

# Run tests
flutter test
```

## Build for Production

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release

# Web
flutter build web --release
```

## Environment Variables

For production, consider using environment variables:
- Create `.env` file
- Use `flutter_dotenv` package
- Store sensitive keys securely

## Contributing

1. Fork the repository
2. Create feature branch
3. Commit changes
4. Push to branch
5. Create Pull Request

## License

MIT License - feel free to use for your projects!

## Support

For issues and questions, create an issue in the repository.

---
Built with ❤️ using Flutter & Supabase
