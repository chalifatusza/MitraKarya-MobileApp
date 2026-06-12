-- ============================================================
-- MitraKarya Seed Data
-- Jalankan di Supabase Dashboard > SQL Editor SETELAH schema
-- ============================================================

-- Delete existing seed data (if re-seeding)
DELETE FROM reviews;
DELETE FROM milestones;
DELETE FROM projects;
DELETE FROM notifications;
DELETE FROM users WHERE id LIKE 'umkm_%' OR id LIKE 'mhs_%' OR id LIKE 'masyarakat_%';

-- ==================== UMKM USERS ====================
INSERT INTO users (id, name, email, phone, role, rating, total_reviews, business_name, description, category, address, operating_hours, total_projects) VALUES
('umkm_1', 'Ahmad Rizky', 'ahmad@warungsehat.com', '081234567890', 'umkm', 4.8, 127, 'Warung Sehat Nusantara', 'Menyediakan makanan sehat tradisional dengan cita rasa modern. Semua bahan organik dan tanpa pengawet.', 'Makanan dan Minuman', 'Jl. Sudirman No. 45, Jakarta Selatan', '08:00 - 21:00', 5),
('umkm_2', 'Siti Aisyah', 'siti@batikmodern.id', '081298765432', 'umkm', 4.6, 89, 'Batik Modern Cirebon', 'Batik kontemporer yang memadukan motif tradisional dengan desain modern untuk generasi muda.', 'Fashion dan Pakaian', 'Jl. Pemuda No. 12, Cirebon', '09:00 - 18:00', 3),
('umkm_3', 'Budi Santoso', 'budi@techsolusi.com', '081345678901', 'umkm', 4.9, 56, 'TechSolusi Digital', 'Jasa konsultasi teknologi dan digitalisasi bisnis untuk UMKM Indonesia.', 'Teknologi', 'Jl. Gatot Subroto No. 78, Bandung', '09:00 - 17:00', 8),
('umkm_4', 'Dewi Lestari', 'dewi@kecantikanalam.com', '081456789012', 'umkm', 4.7, 203, 'Cantik Alami Herbal', 'Produk kecantikan herbal alami dari rempah-rempah pilihan Nusantara.', 'Kesehatan dan Kecantikan', 'Jl. Diponegoro No. 33, Yogyakarta', '08:00 - 20:00', 4),
('umkm_5', 'Rendra Wijaya', 'rendra@kerajinanjepara.com', '081567890123', 'umkm', 4.5, 74, 'Kerajinan Kayu Jepara', 'Kerajinan kayu berkualitas tinggi dari Jepara, dari furniture hingga dekorasi.', 'Kerajinan Tangan', 'Jl. Kartini No. 56, Jepara', '07:00 - 16:00', 2);

-- ==================== MAHASISWA USERS ====================
INSERT INTO users (id, name, email, phone, role, rating, total_reviews, university, major, semester, bio, skills, completed_projects, total_earnings) VALUES
('mhs_1', 'Fajar Nugroho', 'fajar@mail.ugm.ac.id', '082123456789', 'mahasiswa', 4.9, 23, 'Universitas Gadjah Mada', 'Teknik Informatika', 6, 'Full-stack developer passionate tentang UI/UX dan mobile development.', '{"Web Development","Mobile Development","UI/UX Design"}', 12, 15000000),
('mhs_2', 'Anisa Rahma', 'anisa@mail.its.ac.id', '082234567890', 'mahasiswa', 4.8, 31, 'Institut Teknologi Sepuluh Nopember', 'Desain Komunikasi Visual', 5, 'Creative designer specializing in branding and social media content.', '{"Graphic Design","Branding","Social Media Management","Illustration"}', 18, 22000000),
('mhs_3', 'Dimas Prasetyo', 'dimas@mail.ui.ac.id', '082345678901', 'mahasiswa', 4.7, 19, 'Universitas Indonesia', 'Manajemen Bisnis', 7, 'Digital marketing enthusiast with experience in SEO and content marketing.', '{"Digital Marketing","SEO Optimization","Copywriting","Content Creation"}', 9, 12000000),
('mhs_4', 'Putri Handayani', 'putri@mail.itb.ac.id', '082456789012', 'mahasiswa', 4.6, 8, 'Institut Teknologi Bandung', 'Teknik Informatika', 4, 'Aspiring data scientist and web development. Love building elegant solutions.', '{"Data Analysis","Web Development","Photography"}', 5, 7500000),
('mhs_5', 'Rio Saputra', 'rio@mail.unpad.ac.id', '082567890123', 'mahasiswa', 4.8, 27, 'Universitas Padjadjaran', 'Ilmu Komunikasi', 6, 'Videographer and content creator. Creating visual stories that inspire.', '{"Videography","Video Editing","Photography","Content Creation"}', 15, 18000000);

-- ==================== MASYARAKAT USER ====================
INSERT INTO users (id, name, email, phone, role, address) VALUES
('masyarakat_1', 'Rina Susanti', 'rina@gmail.com', '081611111111', 'masyarakat', 'Jakarta Pusat'),
('masyarakat_2', 'Andi Pratama', 'andi@gmail.com', '081622222222', 'masyarakat', 'Bandung');

-- ==================== PROJECTS ====================
INSERT INTO projects (id, title, description, category, umkm_id, umkm_name, budget_min, budget_max, deadline, required_skills, status, location, applicants, created_at) VALUES
('prj_1', 'Desain Logo dan Brand Identity', 'Membutuhkan desainer untuk membuat logo baru dan brand identity lengkap, termasuk kartu nama, kop surat, dan brand guideline.', 'Desain Grafis', 'umkm_1', 'Warung Sehat Nusantara', 500000, 1500000, NOW() + INTERVAL '14 days', '{"Graphic Design","Branding","Illustration"}', 'open', 'Jakarta Selatan', 5, NOW() - INTERVAL '2 days'),
('prj_2', 'Pembuatan Website E-Commerce', 'Butuh web developer untuk membuat website toko online responsif dengan fitur keranjang belanja, checkout, dan integrasi pembayaran.', 'Pembuatan Website', 'umkm_2', 'Batik Modern Cirebon', 2000000, 5000000, NOW() + INTERVAL '30 days', '{"Web Development","UI/UX Design"}', 'open', 'Cirebon', 8, NOW() - INTERVAL '5 days'),
('prj_3', 'Social Media Management 1 Bulan', 'Kelola akun Instagram dan TikTok selama 1 bulan. Konten wajib 3x/minggu dengan foto produk dan caption menarik.', 'Pengelolaan Media Sosial', 'umkm_4', 'Cantik Alami Herbal', 1000000, 2000000, NOW() + INTERVAL '30 days', '{"Social Media Management","Content Creation","Photography"}', 'in_progress', 'Yogyakarta', 12, NOW() - INTERVAL '10 days'),
('prj_4', 'Video Profil Perusahaan', 'Pembuatan video profil perusahaan durasi 2-3 menit untuk company profile dan media promosi.', 'Fotografi dan Videografi', 'umkm_5', 'Kerajinan Kayu Jepara', 1500000, 3000000, NOW() + INTERVAL '21 days', '{"Videography","Video Editing"}', 'open', 'Jepara', 3, NOW() - INTERVAL '1 day'),
('prj_5', 'Kampanye Digital Marketing', 'Strategi dan eksekusi kampanye digital marketing selama 2 minggu di Instagram, Facebook, dan Google Ads.', 'Digital Marketing', 'umkm_3', 'TechSolusi Digital', 3000000, 5000000, NOW() + INTERVAL '14 days', '{"Digital Marketing","SEO Optimization","Content Creation"}', 'completed', 'Bandung', 7, NOW() - INTERVAL '30 days'),
('prj_6', 'Redesain Kemasan Produk', 'Redesain kemasan untuk 5 varian produk herbal termasuk label, box packaging, dan mockup presentasi.', 'Desain Grafis', 'umkm_4', 'Cantik Alami Herbal', 800000, 2000000, NOW() + INTERVAL '10 days', '{"Graphic Design","Illustration","Branding"}', 'open', 'Yogyakarta', 6, NOW() - INTERVAL '12 hours');

-- Update assigned mahasiswa for in_progress and completed projects
UPDATE projects SET mahasiswa_id = 'mhs_2', mahasiswa_name = 'Anisa Rahma' WHERE id = 'prj_3';
UPDATE projects SET mahasiswa_id = 'mhs_3', mahasiswa_name = 'Dimas Prasetyo' WHERE id = 'prj_5';

-- ==================== MILESTONES ====================
INSERT INTO milestones (id, project_id, title, "order", is_completed, completed_at) VALUES
-- prj_2 milestones
('m2_1', 'prj_2', 'Wireframe & Design', 1, false, null),
('m2_2', 'prj_2', 'Frontend Development', 2, false, null),
('m2_3', 'prj_2', 'Backend & Database', 3, false, null),
('m2_4', 'prj_2', 'Testing & Deploy', 4, false, null),
-- prj_3 milestones (in progress)
('m3_1', 'prj_3', 'Content Calendar', 1, true, NOW() - INTERVAL '3 days'),
('m3_2', 'prj_3', 'Minggu 1 Content', 2, true, NOW() - INTERVAL '1 day'),
('m3_3', 'prj_3', 'Minggu 2 Content', 3, false, null),
('m3_4', 'prj_3', 'Laporan Akhir', 4, false, null),
-- prj_5 milestones (completed)
('m5_1', 'prj_5', 'Riset & Strategi', 1, true, NOW() - INTERVAL '25 days'),
('m5_2', 'prj_5', 'Setup Campaign', 2, true, NOW() - INTERVAL '20 days'),
('m5_3', 'prj_5', 'Eksekusi & Monitor', 3, true, NOW() - INTERVAL '10 days'),
('m5_4', 'prj_5', 'Report & Analisis', 4, true, NOW() - INTERVAL '5 days');

-- ==================== REVIEWS ====================
INSERT INTO reviews (id, reviewer_id, reviewer_name, target_id, project_title, rating, comment, created_at) VALUES
('rev_1', 'umkm_1', 'Warung Sehat Nusantara', 'mhs_1', 'Pembuatan Website Company Profile', 5.0, 'Hasil kerja sangat memuaskan! Website yang dibuat sangat profesional dan sesuai kebutuhan kami.', NOW() - INTERVAL '15 days'),
('rev_2', 'umkm_3', 'TechSolusi Digital', 'mhs_3', 'Kampanye Digital Marketing', 4.5, 'Dimas sangat proaktif dan kreatif. Kampanye berjalan lancar dengan hasil yang baik.', NOW() - INTERVAL '5 days'),
('rev_3', 'masyarakat_1', 'Rina Susanti', 'umkm_1', 'Pelayanan UMKM', 5.0, 'Makanannya enak dan sehat! Pelayanan juga ramah. Sangat recommended!', NOW() - INTERVAL '3 days'),
('rev_4', 'masyarakat_2', 'Andi Pratama', 'umkm_2', 'Produk Batik', 4.0, 'Batiknya bagus-bagus dan berkualitas. Pengiriman agak lama tapi worth it.', NOW() - INTERVAL '7 days');

-- ==================== NOTIFICATIONS ====================
INSERT INTO notifications (id, user_id, title, body, type, target_id, is_read, created_at) VALUES
('notif_1', 'mhs_1', 'Proyek Baru Tersedia', 'Cantik Alami Herbal memposting proyek "Redesain Kemasan Produk"', 'project', 'prj_6', false, NOW() - INTERVAL '1 hour'),
('notif_2', 'mhs_1', 'Pesan Baru', 'Anda mendapat pesan dari Cantik Alami Herbal', 'chat', 'chat_1', false, NOW() - INTERVAL '2 hours'),
('notif_3', 'mhs_1', 'Review Diterima', 'TechSolusi Digital memberikan rating 4.5 untuk proyek Anda', 'review', 'rev_2', true, NOW() - INTERVAL '1 day'),
('notif_4', 'mhs_1', 'E-Statement Tersedia', 'Laporan portfolio bulan Maret 2026 telah terkirim ke email Anda', 'system', '', true, NOW() - INTERVAL '2 days'),
('notif_5', 'mhs_2', 'Lamaran Diterima', 'Selamat! Lamaran Anda untuk proyek "Social Media Management" diterima', 'project', 'prj_3', true, NOW() - INTERVAL '5 days');

-- ==================== CHATS ====================
INSERT INTO chats (id, participant_a, participant_b, last_message, last_message_time) VALUES
('chat_1', 'mhs_2', 'umkm_4', 'Baik, saya akan kirim update progress minggu ini', NOW() - INTERVAL '30 minutes'),
('chat_2', 'mhs_1', 'umkm_1', 'Terima kasih sudah menyelesaikan proyeknya!', NOW() - INTERVAL '2 hours'),
('chat_3', 'umkm_3', 'mhs_2', 'Saya sudah upload revisi desain terbaru', NOW() - INTERVAL '5 hours');

-- ==================== MESSAGES (sample) ====================
INSERT INTO messages (id, chat_id, sender_id, content, is_read, sent_at) VALUES
('msg_1', 'chat_1', 'umkm_4', 'Halo, bagaimana progress konten minggu ini?', true, NOW() - INTERVAL '1 hour'),
('msg_2', 'chat_1', 'mhs_2', 'Baik, saya akan kirim update progress minggu ini', false, NOW() - INTERVAL '30 minutes'),
('msg_3', 'chat_2', 'mhs_1', 'Website sudah selesai, silakan dicek ya', true, NOW() - INTERVAL '3 hours'),
('msg_4', 'chat_2', 'umkm_1', 'Terima kasih sudah menyelesaikan proyeknya!', true, NOW() - INTERVAL '2 hours');

-- ============================================================
-- DONE! Data seed berhasil ✅
-- Total: 12 users, 6 projects, 12 milestones, 4 reviews,
--        5 notifications, 3 chats, 4 messages
-- ============================================================
