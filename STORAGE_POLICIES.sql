-- Storage Bucket Policies for Contest App
-- Run this in Supabase SQL Editor after creating the storage buckets

-- ============================================
-- IMPORTANT: CORS CONFIGURATION
-- ============================================
-- To fix CORS errors on web, you need to:
-- 1. Go to Supabase Dashboard → Storage → Settings
-- 2. Add your domains to allowed origins (e.g., http://localhost:52903, https://yourdomain.com)
-- OR run this SQL to configure CORS for all buckets:
--
-- UPDATE storage.buckets 
-- SET public = true, 
--     allowed_mime_types = ARRAY['image/jpeg', 'image/png', 'image/gif', 'image/webp', 'video/mp4', 'video/quicktime'],
--     file_size_limit = 52428800
-- WHERE name IN ('contest-media', 'profile-images');

-- ============================================
-- CONTEST-MEDIA BUCKET POLICIES
-- ============================================

-- Allow anyone to view/download contest media (public bucket)
CREATE POLICY "Public Access to contest-media"
ON storage.objects FOR SELECT
USING (bucket_id = 'contest-media');

-- Allow authenticated users to upload to contest-media
CREATE POLICY "Authenticated users can upload contest media"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'contest-media' 
  AND auth.role() = 'authenticated'
);

-- Allow users to update their own uploads
CREATE POLICY "Users can update own contest media"
ON storage.objects FOR UPDATE
USING (
  bucket_id = 'contest-media' 
  AND auth.uid()::text = (storage.foldername(name))[1]
)
WITH CHECK (
  bucket_id = 'contest-media' 
  AND auth.uid()::text = (storage.foldername(name))[1]
);

-- Allow users to delete their own uploads
CREATE POLICY "Users can delete own contest media"
ON storage.objects FOR DELETE
USING (
  bucket_id = 'contest-media' 
  AND auth.uid()::text = (storage.foldername(name))[1]
);

-- ============================================
-- PROFILE-IMAGES BUCKET POLICIES
-- ============================================

-- Allow anyone to view/download profile images (public bucket)
CREATE POLICY "Public Access to profile-images"
ON storage.objects FOR SELECT
USING (bucket_id = 'profile-images');

-- Allow authenticated users to upload profile images
CREATE POLICY "Authenticated users can upload profile images"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'profile-images' 
  AND auth.role() = 'authenticated'
);

-- Allow users to update their own profile images
CREATE POLICY "Users can update own profile images"
ON storage.objects FOR UPDATE
USING (
  bucket_id = 'profile-images' 
  AND auth.uid()::text = (storage.foldername(name))[1]
)
WITH CHECK (
  bucket_id = 'profile-images' 
  AND auth.uid()::text = (storage.foldername(name))[1]
);

-- Allow users to delete their own profile images
CREATE POLICY "Users can delete own profile images"
ON storage.objects FOR DELETE
USING (
  bucket_id = 'profile-images' 
  AND auth.uid()::text = (storage.foldername(name))[1]
);
