-- ============================================================
-- MitraKarya Supabase Schema v2 (Updated)
-- Jalankan SQL ini di Supabase Dashboard > SQL Editor
-- ============================================================
-- LANGKAH 1: Jalankan schema ini untuk membuat/update tabel
-- LANGKAH 2: Jalankan supabase_seed.sql untuk mengisi data awal

-- Drop existing tables (reset) — HATI-HATI di production!
DROP TABLE IF EXISTS e_statements CASCADE;
DROP TABLE IF EXISTS portfolios CASCADE;
DROP TABLE IF EXISTS notifications CASCADE;
DROP TABLE IF EXISTS messages CASCADE;
DROP TABLE IF EXISTS chats CASCADE;
DROP TABLE IF EXISTS reviews CASCADE;
DROP TABLE IF EXISTS project_applications CASCADE;
DROP TABLE IF EXISTS milestones CASCADE;
DROP TABLE IF EXISTS projects CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- Drop existing policies & triggers
DROP FUNCTION IF EXISTS update_updated_at_column CASCADE;
DROP FUNCTION IF EXISTS update_user_rating CASCADE;
DROP FUNCTION IF EXISTS update_applicant_count CASCADE;

-- ==================== 1. USERS ====================
CREATE TABLE users (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  phone TEXT DEFAULT '',
  profile_image TEXT DEFAULT '',
  role TEXT NOT NULL CHECK (role IN ('umkm', 'mahasiswa', 'masyarakat')),
  rating DOUBLE PRECISION DEFAULT 0.0,
  total_reviews INTEGER DEFAULT 0,
  -- UMKM fields
  business_name TEXT DEFAULT '',
  description TEXT DEFAULT '',
  category TEXT DEFAULT '',
  address TEXT DEFAULT '',
  operating_hours TEXT DEFAULT '08:00 - 17:00',
  gallery TEXT[] DEFAULT '{}',
  latitude DOUBLE PRECISION DEFAULT -6.2088,
  longitude DOUBLE PRECISION DEFAULT 106.8456,
  total_projects INTEGER DEFAULT 0,
  -- Mahasiswa fields
  university TEXT DEFAULT '',
  major TEXT DEFAULT '',
  semester INTEGER DEFAULT 1,
  bio TEXT DEFAULT '',
  skills TEXT[] DEFAULT '{}',
  portfolio TEXT[] DEFAULT '{}',
  completed_projects INTEGER DEFAULT 0,
  total_earnings DOUBLE PRECISION DEFAULT 0.0,
  -- Masyarakat fields
  bookmarked_umkm TEXT[] DEFAULT '{}',
  -- Auth link (optional — links to Supabase Auth when user registers)
  auth_uid UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_auth ON users(auth_uid);

-- ==================== 2. PROJECTS ====================
CREATE TABLE projects (
  id TEXT PRIMARY KEY DEFAULT 'prj_' || substr(gen_random_uuid()::text, 1, 8),
  title TEXT NOT NULL,
  description TEXT DEFAULT '',
  category TEXT DEFAULT '',
  umkm_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  umkm_name TEXT DEFAULT '',
  umkm_image TEXT DEFAULT '',
  mahasiswa_id TEXT REFERENCES users(id) ON DELETE SET NULL,
  mahasiswa_name TEXT DEFAULT '',
  budget_min DOUBLE PRECISION DEFAULT 0,
  budget_max DOUBLE PRECISION DEFAULT 0,
  deadline TIMESTAMPTZ NOT NULL,
  required_skills TEXT[] DEFAULT '{}',
  status TEXT DEFAULT 'open' CHECK (status IN ('draft', 'open', 'in_progress', 'completed', 'cancelled')),
  location TEXT DEFAULT '',
  applicants INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_projects_umkm ON projects(umkm_id);
CREATE INDEX idx_projects_status ON projects(status);

-- ==================== 3. MILESTONES ====================
CREATE TABLE milestones (
  id TEXT PRIMARY KEY DEFAULT 'ms_' || substr(gen_random_uuid()::text, 1, 8),
  project_id TEXT NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT DEFAULT '',
  "order" INTEGER NOT NULL DEFAULT 1,
  is_completed BOOLEAN DEFAULT FALSE,
  completed_at TIMESTAMPTZ,
  deliverable_url TEXT DEFAULT '',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_milestones_project ON milestones(project_id);

-- ==================== 4. PROJECT APPLICATIONS ====================
CREATE TABLE project_applications (
  id TEXT PRIMARY KEY DEFAULT 'app_' || substr(gen_random_uuid()::text, 1, 8),
  project_id TEXT NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  mahasiswa_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  proposal TEXT DEFAULT '',
  budget_offer DOUBLE PRECISION DEFAULT 0,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'rejected')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(project_id, mahasiswa_id)
);

-- ==================== 5. REVIEWS ====================
CREATE TABLE reviews (
  id TEXT PRIMARY KEY DEFAULT 'rev_' || substr(gen_random_uuid()::text, 1, 8),
  reviewer_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  reviewer_name TEXT DEFAULT '',
  reviewer_image TEXT DEFAULT '',
  target_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  project_id TEXT REFERENCES projects(id) ON DELETE SET NULL,
  project_title TEXT DEFAULT '',
  rating DOUBLE PRECISION NOT NULL CHECK (rating >= 1 AND rating <= 5),
  comment TEXT DEFAULT '',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_reviews_target ON reviews(target_id);

-- ==================== 6. CHATS ====================
CREATE TABLE chats (
  id TEXT PRIMARY KEY DEFAULT 'chat_' || substr(gen_random_uuid()::text, 1, 8),
  participant_a TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  participant_b TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  last_message TEXT DEFAULT '',
  last_message_time TIMESTAMPTZ DEFAULT NOW(),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==================== 7. MESSAGES ====================
CREATE TABLE messages (
  id TEXT PRIMARY KEY DEFAULT 'msg_' || substr(gen_random_uuid()::text, 1, 8),
  chat_id TEXT NOT NULL REFERENCES chats(id) ON DELETE CASCADE,
  sender_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  type TEXT DEFAULT 'text' CHECK (type IN ('text', 'image', 'file')),
  is_read BOOLEAN DEFAULT FALSE,
  sent_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_messages_chat ON messages(chat_id);

-- ==================== 8. NOTIFICATIONS ====================
CREATE TABLE notifications (
  id TEXT PRIMARY KEY DEFAULT 'notif_' || substr(gen_random_uuid()::text, 1, 8),
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  body TEXT DEFAULT '',
  type TEXT DEFAULT 'system' CHECK (type IN ('project', 'chat', 'review', 'system')),
  target_id TEXT DEFAULT '',
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_notifications_user ON notifications(user_id);

-- ==================== 9. PORTFOLIOS ====================
CREATE TABLE portfolios (
  id TEXT PRIMARY KEY DEFAULT 'port_' || substr(gen_random_uuid()::text, 1, 8),
  mahasiswa_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT DEFAULT '',
  project_id TEXT REFERENCES projects(id) ON DELETE SET NULL,
  image_url TEXT DEFAULT '',
  category TEXT DEFAULT '',
  skills_used TEXT[] DEFAULT '{}',
  completed_at TIMESTAMPTZ DEFAULT NOW(),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==================== 10. E-STATEMENTS ====================
CREATE TABLE e_statements (
  id TEXT PRIMARY KEY DEFAULT 'es_' || substr(gen_random_uuid()::text, 1, 8),
  mahasiswa_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  mahasiswa_name TEXT DEFAULT '',
  period TEXT DEFAULT '',
  skills_gained TEXT[] DEFAULT '{}',
  total_earnings DOUBLE PRECISION DEFAULT 0.0,
  average_rating DOUBLE PRECISION DEFAULT 0.0,
  generated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- ROW LEVEL SECURITY — Open for development
-- (Izinkan semua operasi untuk anon key saat development)
-- ============================================================
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE milestones ENABLE ROW LEVEL SECURITY;
ALTER TABLE project_applications ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE chats ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE portfolios ENABLE ROW LEVEL SECURITY;
ALTER TABLE e_statements ENABLE ROW LEVEL SECURITY;

-- Open policies for development (anon can read/write all)
CREATE POLICY "Allow all for users" ON users FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for projects" ON projects FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for milestones" ON milestones FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for applications" ON project_applications FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for reviews" ON reviews FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for chats" ON chats FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for messages" ON messages FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for notifications" ON notifications FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for portfolios" ON portfolios FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for e_statements" ON e_statements FOR ALL USING (true) WITH CHECK (true);

-- ============================================================
-- TRIGGERS
-- ============================================================

-- Auto-update updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_projects_updated_at BEFORE UPDATE ON projects
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Auto-update user rating when review is added
CREATE OR REPLACE FUNCTION update_user_rating()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE users SET
    rating = (SELECT COALESCE(AVG(rating), 0) FROM reviews WHERE target_id = NEW.target_id),
    total_reviews = (SELECT COUNT(*) FROM reviews WHERE target_id = NEW.target_id)
  WHERE id = NEW.target_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_rating AFTER INSERT ON reviews
  FOR EACH ROW EXECUTE FUNCTION update_user_rating();

-- Auto-update applicant count
CREATE OR REPLACE FUNCTION update_applicant_count()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE projects SET applicants = (
    SELECT COUNT(*) FROM project_applications WHERE project_id = NEW.project_id
  ) WHERE id = NEW.project_id;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_applicants AFTER INSERT ON project_applications
  FOR EACH ROW EXECUTE FUNCTION update_applicant_count();
