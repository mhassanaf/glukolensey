-- ============================================================
-- GlukoLens — Supabase Database Migration
-- ============================================================
-- Jalankan di: Supabase Dashboard → SQL Editor → New query
-- Paste seluruh isi file ini → klik "Run"
-- ============================================================


-- ──────────────────────────────────────────────────────────────
-- 1. TABEL: profiles
--    Menyimpan data profil medis pengguna (kuesioner diabetes)
-- ──────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS public.profiles (
  id             UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email          TEXT,
  name           TEXT DEFAULT 'Pengguna',
  profile_image_url TEXT,

  -- Diabetes Diagnosis (Kuesioner Q1)
  has_diagnosed_diabetes   BOOLEAN DEFAULT FALSE,
  diabetes_type            TEXT DEFAULT 'none',       -- none, type1, type2, gestational
  gdp_or_hba1c_value       TEXT,                      -- Gula Darah Puasa / HbA1c
  is_unknown_gdp           BOOLEAN DEFAULT FALSE,
  takes_insulin_or_medication BOOLEAN DEFAULT FALSE,

  -- FINDRISC Risk Screening Parameters
  age_years                INTEGER DEFAULT 30,
  height_cm                DOUBLE PRECISION DEFAULT 168.0,
  weight_kg                DOUBLE PRECISION DEFAULT 65.0,
  waist_cm                 DOUBLE PRECISION DEFAULT 80.0,
  is_male                  BOOLEAN DEFAULT TRUE,
  is_physically_active     BOOLEAN DEFAULT TRUE,
  has_hypertension_medication  BOOLEAN DEFAULT FALSE,
  has_high_blood_sugar_history BOOLEAN DEFAULT FALSE,
  family_diabetes_history  TEXT DEFAULT 'none',        -- none, secondary, primary

  -- Smoking Profile & Cessation Target
  smoking_status           TEXT DEFAULT 'nonSmoker',   -- active, occasional, nonSmoker
  daily_cigarettes_count   INTEGER DEFAULT 0,
  target_cigarettes_limit  INTEGER DEFAULT 0,

  -- Timestamps
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW()
);

COMMENT ON TABLE public.profiles IS 'Profil medis pengguna GlukoLens (diabetes, FINDRISC, merokok)';


-- ──────────────────────────────────────────────────────────────
-- 2. TABEL: meal_entries
--    Menyimpan riwayat analisis makanan via Gemini AI
-- ──────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS public.meal_entries (
  id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id              UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,

  food_name            TEXT NOT NULL DEFAULT 'Makanan',
  category             TEXT NOT NULL DEFAULT 'snacks',   -- breakfast, lunch, dinner, snacks
  sugar_grams          DOUBLE PRECISION DEFAULT 0.0,
  calories             DOUBLE PRECISION DEFAULT 0.0,
  carbs_grams          DOUBLE PRECISION DEFAULT 0.0,
  protein_grams        DOUBLE PRECISION DEFAULT 15.0,
  warning_level        TEXT DEFAULT 'safe',              -- safe, caution, danger
  mitigation_advice    TEXT DEFAULT '',
  image_url            TEXT,
  itemized_components  JSONB DEFAULT '[]'::JSONB,        -- Array of food item components

  created_at           TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_meal_entries_user_id ON public.meal_entries(user_id);
CREATE INDEX IF NOT EXISTS idx_meal_entries_created_at ON public.meal_entries(created_at DESC);

COMMENT ON TABLE public.meal_entries IS 'Riwayat analisis makanan & nutrisi via Gemini AI';


-- ──────────────────────────────────────────────────────────────
-- 3. ROW LEVEL SECURITY (RLS) — profiles
-- ──────────────────────────────────────────────────────────────

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read own profile"
  ON public.profiles FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
  ON public.profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can update own profile"
  ON public.profiles FOR UPDATE
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can delete own profile"
  ON public.profiles FOR DELETE
  USING (auth.uid() = id);


-- ──────────────────────────────────────────────────────────────
-- 4. ROW LEVEL SECURITY (RLS) — meal_entries
-- ──────────────────────────────────────────────────────────────

ALTER TABLE public.meal_entries ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read own meals"
  ON public.meal_entries FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own meals"
  ON public.meal_entries FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own meals"
  ON public.meal_entries FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own meals"
  ON public.meal_entries FOR DELETE
  USING (auth.uid() = user_id);


-- ──────────────────────────────────────────────────────────────
-- 5. STORAGE BUCKETS
-- ──────────────────────────────────────────────────────────────

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'profile_images',
  'profile_images',
  TRUE,
  5242880,                                  -- Max 5MB
  ARRAY['image/jpeg', 'image/png', 'image/webp']
)
ON CONFLICT (id) DO NOTHING;

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'food_images',
  'food_images',
  TRUE,
  10485760,                                 -- Max 10MB
  ARRAY['image/jpeg', 'image/png', 'image/webp']
)
ON CONFLICT (id) DO NOTHING;


-- ──────────────────────────────────────────────────────────────
-- 6. STORAGE POLICIES — profile_images
-- ──────────────────────────────────────────────────────────────

CREATE POLICY "Public read access for profile images"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'profile_images');

CREATE POLICY "Users can upload own profile image"
  ON storage.objects FOR INSERT
  WITH CHECK (
    bucket_id = 'profile_images'
    AND auth.role() = 'authenticated'
    AND (storage.foldername(name))[1] = auth.uid()::TEXT
  );

CREATE POLICY "Users can update own profile image"
  ON storage.objects FOR UPDATE
  USING (
    bucket_id = 'profile_images'
    AND auth.role() = 'authenticated'
    AND (storage.foldername(name))[1] = auth.uid()::TEXT
  );

CREATE POLICY "Users can delete own profile image"
  ON storage.objects FOR DELETE
  USING (
    bucket_id = 'profile_images'
    AND auth.role() = 'authenticated'
    AND (storage.foldername(name))[1] = auth.uid()::TEXT
  );


-- ──────────────────────────────────────────────────────────────
-- 7. STORAGE POLICIES — food_images
-- ──────────────────────────────────────────────────────────────

CREATE POLICY "Public read access for food images"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'food_images');

CREATE POLICY "Users can upload own food image"
  ON storage.objects FOR INSERT
  WITH CHECK (
    bucket_id = 'food_images'
    AND auth.role() = 'authenticated'
    AND (storage.foldername(name))[1] = auth.uid()::TEXT
  );

CREATE POLICY "Users can update own food image"
  ON storage.objects FOR UPDATE
  USING (
    bucket_id = 'food_images'
    AND auth.role() = 'authenticated'
    AND (storage.foldername(name))[1] = auth.uid()::TEXT
  );

CREATE POLICY "Users can delete own food image"
  ON storage.objects FOR DELETE
  USING (
    bucket_id = 'food_images'
    AND auth.role() = 'authenticated'
    AND (storage.foldername(name))[1] = auth.uid()::TEXT
  );


-- ============================================================
-- SELESAI! ✅
-- ============================================================
-- Tabel: profiles, meal_entries
-- Buckets: profile_images (5MB), food_images (10MB)
-- RLS aktif di semua tabel & storage
-- ============================================================
