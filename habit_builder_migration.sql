-- ============================================================
-- GlukoLens — Habit Builder Migration
-- ============================================================
-- Jalankan di: Supabase Dashboard → SQL Editor → New query
-- Paste seluruh isi file ini → klik "Run"
-- ============================================================


-- ──────────────────────────────────────────────────────────────
-- 1. TABEL: habits
--    Daftar kebiasaan sehat per pengguna
-- ──────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS public.habits (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id    UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  name       TEXT NOT NULL DEFAULT 'Kebiasaan Baru',
  icon       TEXT NOT NULL DEFAULT '✅',
  is_active  BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_habits_user_id ON public.habits(user_id);

COMMENT ON TABLE public.habits IS 'Daftar kebiasaan sehat per pengguna GlukoLens';


-- ──────────────────────────────────────────────────────────────
-- 2. TABEL: habit_checkins
--    Log check-in harian per kebiasaan (1x per hari per habit)
-- ──────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS public.habit_checkins (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  habit_id        UUID NOT NULL REFERENCES public.habits(id) ON DELETE CASCADE,
  user_id         UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  completed_date  DATE NOT NULL DEFAULT CURRENT_DATE,

  -- Prevent duplicate check-in for the same habit on the same day
  UNIQUE (habit_id, completed_date)
);

CREATE INDEX IF NOT EXISTS idx_habit_checkins_habit_id ON public.habit_checkins(habit_id);
CREATE INDEX IF NOT EXISTS idx_habit_checkins_user_id ON public.habit_checkins(user_id);
CREATE INDEX IF NOT EXISTS idx_habit_checkins_date ON public.habit_checkins(completed_date DESC);

COMMENT ON TABLE public.habit_checkins IS 'Log check-in harian kebiasaan sehat';


-- ──────────────────────────────────────────────────────────────
-- 3. ROW LEVEL SECURITY (RLS) — habits
-- ──────────────────────────────────────────────────────────────

ALTER TABLE public.habits ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read own habits"
  ON public.habits FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own habits"
  ON public.habits FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own habits"
  ON public.habits FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own habits"
  ON public.habits FOR DELETE
  USING (auth.uid() = user_id);


-- ──────────────────────────────────────────────────────────────
-- 4. ROW LEVEL SECURITY (RLS) — habit_checkins
-- ──────────────────────────────────────────────────────────────

ALTER TABLE public.habit_checkins ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read own checkins"
  ON public.habit_checkins FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own checkins"
  ON public.habit_checkins FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own checkins"
  ON public.habit_checkins FOR DELETE
  USING (auth.uid() = user_id);


-- ============================================================
-- SELESAI! ✅
-- ============================================================
-- Tabel baru: habits (dengan is_active), habit_checkins
-- RLS aktif di kedua tabel
-- UNIQUE constraint mencegah duplikat check-in per hari
-- ============================================================
