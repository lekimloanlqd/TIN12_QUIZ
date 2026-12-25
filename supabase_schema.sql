-- ========================================================
-- QUIZ SMART – 12: SUPABASE POSTGRESQL DATABASE SCHEMA (V2)
-- HỌC VUI – LUYỆN TẬP THÔNG MINH – CHINH PHỤC TRI THỨC
-- ========================================================
-- Chạy toàn bộ mã script này trong mục SQL Editor của Supabase.
-- Script hoàn toàn idempotent (an toàn khi chạy nhiều lần, không xóa dữ liệu cũ).

-- 1. BẢNG 4 PHÂN HỆ ÔN TẬP (STUDY CATEGORIES / MODULES)
CREATE TABLE IF NOT EXISTS public.study_categories (
    id TEXT PRIMARY KEY,
    code TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    description TEXT,
    icon TEXT DEFAULT 'fa-book',
    sort_order INTEGER DEFAULT 1,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

INSERT INTO public.study_categories (id, code, name, description, icon, sort_order)
VALUES
  ('cat-lesson', 'LESSON', 'Ôn tập theo từng bài học', 'Ôn tập kiến thức và câu hỏi bám sát từng bài trong chương trình Tin học 12.', 'fa-book-open', 1),
  ('cat-periodic', 'PERIODIC', 'Ôn tập kiểm tra định kỳ', 'Tổng hợp kiến thức ôn tập Giữa HKI, Cuối HKI, Giữa HKII và Cuối HKII.', 'fa-clipboard-check', 2),
  ('cat-topic', 'TOPIC', 'Ôn tập theo chủ đề thi tốt nghiệp', 'Luyện sâu theo từng chủ đề trọng tâm A, B, C, D phục vụ kỳ thi tốt nghiệp THPT.', 'fa-layer-group', 3),
  ('cat-graduation', 'GRADUATION', 'Luyện đề thi tốt nghiệp THPT', 'Thi thử mô phỏng đề tốt nghiệp THPT có đồng hồ đếm ngược và chấm điểm chuẩn 2025.', 'fa-graduation-cap', 4)
ON CONFLICT (id) DO NOTHING;

-- 2. BẢNG CHỦ ĐỀ ÔN TẬP / THI TỐT NGHIỆP (STUDY TOPICS)
CREATE TABLE IF NOT EXISTS public.study_topics (
    id TEXT PRIMARY KEY,
    category_code TEXT NOT NULL DEFAULT 'TOPIC',
    name TEXT NOT NULL,
    description TEXT,
    sort_order INTEGER DEFAULT 1,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

INSERT INTO public.study_topics (id, category_code, name, description, sort_order)
VALUES
  ('topic-a', 'TOPIC', 'Chủ đề A: Máy tính và xã hội tri thức', 'Trí tuệ nhân tạo (AI), đạo đức và ứng dụng thực tiễn.', 1),
  ('topic-b', 'TOPIC', 'Chủ đề B: Mạng máy tính và Internet', 'Giao thức TCP/IP, thiết bị mạng, chia sẻ tài nguyên.', 2),
  ('topic-d', 'TOPIC', 'Chủ đề D: Đạo đức, pháp luật và văn hóa số', 'Giao tiếp an toàn, bản quyền số, phòng chống lừa đảo.', 3),
  ('topic-f', 'TOPIC', 'Chủ đề F: Tạo trang web (HTML & CSS)', 'Cấu trúc HTML, định dạng văn bản, siêu liên kết, bảng và biểu mẫu.', 4)
ON CONFLICT (id) DO NOTHING;

-- 3. BẢNG BÀI HỌC (LESSONS)
CREATE TABLE IF NOT EXISTS public.lessons (
    id TEXT PRIMARY KEY,
    topic_id TEXT,
    title TEXT NOT NULL,
    grade TEXT DEFAULT 'Khối 12',
    description TEXT,
    sort_order INTEGER DEFAULT 1,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

INSERT INTO public.lessons (id, topic_id, title, description, sort_order)
VALUES
  ('bai-7-html', 'topic-f', 'Bài 7: HTML và Cấu Trúc Trang Web', 'Cấu trúc tệp HTML, các thẻ tiêu đề, đoạn văn, thẻ head/body.', 7),
  ('bai-8-dinh-dang', 'topic-f', 'Bài 8: Định Dạng Văn Bản & Siêu Liên Kết', 'Thẻ định dạng văn bản, danh sách, siêu liên kết <a>.', 8)
ON CONFLICT (id) DO NOTHING;

-- 4. BẢNG BỘ ĐỀ / BÀI KIỂM TRA (QUIZZES) & THƯ MỤC ĐỀ THI (QUIZ FOLDERS)
CREATE TABLE IF NOT EXISTS public.quiz_folders (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    module_type TEXT DEFAULT 'LESSON',
    description TEXT,
    sort_order INTEGER DEFAULT 1,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.quizzes (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    subject TEXT DEFAULT 'Tin học 12',
    module_type TEXT DEFAULT 'LESSON',
    folder_id TEXT,
    lesson_id TEXT,
    topic_id TEXT,
    description TEXT,
    pin_code TEXT,
    duration_minutes INTEGER DEFAULT 20,
    max_score NUMERIC(6, 2) DEFAULT 6.50,
    total_points INTEGER DEFAULT 26,
    is_published BOOLEAN DEFAULT TRUE,
    shuffle_questions BOOLEAN DEFAULT FALSE,
    shuffle_options BOOLEAN DEFAULT FALSE,
    question_ids JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Migration an toàn cho bảng quizzes đã tồn tại từ bản cũ
ALTER TABLE public.quizzes ADD COLUMN IF NOT EXISTS subject TEXT DEFAULT 'Tin học 12';
ALTER TABLE public.quizzes ADD COLUMN IF NOT EXISTS module_type TEXT DEFAULT 'LESSON';
ALTER TABLE public.quizzes ADD COLUMN IF NOT EXISTS folder_id TEXT;
ALTER TABLE public.quizzes ADD COLUMN IF NOT EXISTS lesson_id TEXT;
ALTER TABLE public.quizzes ADD COLUMN IF NOT EXISTS topic_id TEXT;
ALTER TABLE public.quizzes ADD COLUMN IF NOT EXISTS description TEXT;
ALTER TABLE public.quizzes ADD COLUMN IF NOT EXISTS pin_code TEXT;
ALTER TABLE public.quizzes ADD COLUMN IF NOT EXISTS duration_minutes INTEGER DEFAULT 20;
ALTER TABLE public.quizzes ADD COLUMN IF NOT EXISTS is_published BOOLEAN DEFAULT TRUE;
ALTER TABLE public.quizzes ADD COLUMN IF NOT EXISTS question_ids JSONB DEFAULT '[]'::jsonb;
ALTER TABLE public.quizzes ADD COLUMN IF NOT EXISTS created_at TIMESTAMPTZ DEFAULT NOW();
ALTER TABLE public.quizzes ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();
CREATE INDEX IF NOT EXISTS idx_quiz_folders_module ON public.quiz_folders (module_type);
CREATE INDEX IF NOT EXISTS idx_quizzes_folder_id ON public.quizzes (folder_id);

-- 5. BẢNG LƯU TRỮ KẾT QUẢ LÀM BÀI CỦA HỌC SINH (STUDENT ATTEMPTS)
CREATE TABLE IF NOT EXISTS public.student_attempts (
    id TEXT PRIMARY KEY,
    student_name TEXT NOT NULL,
    class_name TEXT NOT NULL,
    room_id TEXT,
    room_code TEXT,
    quiz_id TEXT,
    module_type TEXT DEFAULT 'LESSON',
    participation_type TEXT DEFAULT 'GUEST',
    score NUMERIC(6, 2) NOT NULL,
    max_score NUMERIC(6, 2),
    normalized_score NUMERIC(4, 2),
    correct_count INTEGER NOT NULL,
    incorrect_count INTEGER,
    total_points INTEGER NOT NULL,
    accuracy_rate NUMERIC(5, 2) NOT NULL,
    duration_seconds INTEGER NOT NULL,
    completion_status TEXT DEFAULT 'COMPLETED',
    started_at BIGINT,
    submitted_at BIGINT NOT NULL,
    practice_mode TEXT DEFAULT 'INSTANT',
    session_data JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Migration an toàn cho bảng student_attempts đã tồn tại từ bản cũ
ALTER TABLE public.student_attempts ADD COLUMN IF NOT EXISTS room_id TEXT;
ALTER TABLE public.student_attempts ADD COLUMN IF NOT EXISTS room_code TEXT;
ALTER TABLE public.student_attempts ADD COLUMN IF NOT EXISTS quiz_id TEXT;
ALTER TABLE public.student_attempts ADD COLUMN IF NOT EXISTS module_type TEXT DEFAULT 'LESSON';
ALTER TABLE public.student_attempts ADD COLUMN IF NOT EXISTS max_score NUMERIC(6, 2);
ALTER TABLE public.student_attempts ADD COLUMN IF NOT EXISTS normalized_score NUMERIC(4, 2);
ALTER TABLE public.student_attempts ADD COLUMN IF NOT EXISTS incorrect_count INTEGER;
ALTER TABLE public.student_attempts ADD COLUMN IF NOT EXISTS completion_status TEXT DEFAULT 'COMPLETED';
ALTER TABLE public.student_attempts ADD COLUMN IF NOT EXISTS started_at BIGINT;

CREATE INDEX IF NOT EXISTS idx_attempts_submitted_at ON public.student_attempts (submitted_at DESC);
CREATE INDEX IF NOT EXISTS idx_attempts_class_name ON public.student_attempts (class_name);
CREATE INDEX IF NOT EXISTS idx_attempts_student_name ON public.student_attempts (student_name);
CREATE INDEX IF NOT EXISTS idx_attempts_room_code ON public.student_attempts (room_code);
CREATE INDEX IF NOT EXISTS idx_attempts_room_id ON public.student_attempts (room_id);
CREATE INDEX IF NOT EXISTS idx_attempts_module_type ON public.student_attempts (module_type);
-- Index phức hợp tối ưu chống timeout [57014] khi lọc theo phòng/lớp/đề và phân trang mới nhất
CREATE INDEX IF NOT EXISTS idx_attempts_room_submitted ON public.student_attempts (room_id, submitted_at DESC);
CREATE INDEX IF NOT EXISTS idx_attempts_class_submitted ON public.student_attempts (class_name, submitted_at DESC);
CREATE INDEX IF NOT EXISTS idx_attempts_quiz_submitted ON public.student_attempts (quiz_id, submitted_at DESC);

-- RPC thống kê nhẹ trong PostgreSQL (SECURITY INVOKER, giữ nguyên RLS, không kéo session_data JSONB)
CREATE OR REPLACE FUNCTION public.get_room_attempt_stats(p_room_id TEXT)
RETURNS TABLE (
    attempt_count BIGINT,
    avg_score NUMERIC,
    max_score NUMERIC,
    min_score NUMERIC,
    passed_count BIGINT,
    failed_count BIGINT
)
LANGUAGE sql STABLE SECURITY INVOKER AS $$
    SELECT
        COUNT(*)::BIGINT,
        CASE WHEN COUNT(*) > 0 THEN ROUND(AVG(score)::NUMERIC, 2) ELSE NULL END,
        CASE WHEN COUNT(*) > 0 THEN ROUND(MAX(score)::NUMERIC, 2) ELSE NULL END,
        CASE WHEN COUNT(*) > 0 THEN ROUND(MIN(score)::NUMERIC, 2) ELSE NULL END,
        COUNT(*) FILTER (WHERE score >= 5)::BIGINT,
        COUNT(*) FILTER (WHERE score < 5)::BIGINT
    FROM public.student_attempts
    WHERE room_id = p_room_id;
$$;

CREATE OR REPLACE FUNCTION public.get_rooms_attempt_stats()
RETURNS TABLE (
    room_id TEXT,
    attempt_count BIGINT,
    avg_score NUMERIC,
    max_score NUMERIC,
    min_score NUMERIC,
    passed_count BIGINT,
    failed_count BIGINT
)
LANGUAGE sql STABLE SECURITY INVOKER AS $$
    SELECT
        sa.room_id,
        COUNT(*)::BIGINT,
        CASE WHEN COUNT(*) > 0 THEN ROUND(AVG(sa.score)::NUMERIC, 2) ELSE NULL END,
        CASE WHEN COUNT(*) > 0 THEN ROUND(MAX(sa.score)::NUMERIC, 2) ELSE NULL END,
        CASE WHEN COUNT(*) > 0 THEN ROUND(MIN(sa.score)::NUMERIC, 2) ELSE NULL END,
        COUNT(*) FILTER (WHERE sa.score >= 5)::BIGINT,
        COUNT(*) FILTER (WHERE sa.score < 5)::BIGINT
    FROM public.student_attempts sa
    WHERE sa.room_id IS NOT NULL AND sa.room_id <> ''
    GROUP BY sa.room_id;
$$;

CREATE OR REPLACE FUNCTION public.get_attempts_overview_stats()
RETURNS TABLE (
    total_count BIGINT,
    avg_score NUMERIC,
    max_score NUMERIC,
    min_score NUMERIC,
    gioi_count BIGINT,
    kha_count BIGINT,
    tb_count BIGINT,
    chua_dat_count BIGINT,
    unlinked_count BIGINT
)
LANGUAGE sql STABLE SECURITY INVOKER AS $$
    SELECT
        COUNT(*)::BIGINT,
        CASE WHEN COUNT(*) > 0 THEN ROUND(AVG(score)::NUMERIC, 2) ELSE 0 END,
        CASE WHEN COUNT(*) > 0 THEN ROUND(MAX(score)::NUMERIC, 2) ELSE NULL END,
        CASE WHEN COUNT(*) > 0 THEN ROUND(MIN(score)::NUMERIC, 2) ELSE NULL END,
        COUNT(*) FILTER (WHERE score >= 8)::BIGINT,
        COUNT(*) FILTER (WHERE score >= 6.5 AND score < 8)::BIGINT,
        COUNT(*) FILTER (WHERE score >= 5 AND score < 6.5)::BIGINT,
        COUNT(*) FILTER (WHERE score < 5)::BIGINT,
        COUNT(*) FILTER (WHERE (room_id IS NULL OR room_id = '') AND (room_code IS NULL OR room_code = ''))::BIGINT
    FROM public.student_attempts;
$$;

GRANT EXECUTE ON FUNCTION public.get_room_attempt_stats(TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_rooms_attempt_stats() TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_attempts_overview_stats() TO anon, authenticated;

-- 6. BẢNG QUẢN LÝ PHÒNG HỌC & BÁO CÁO THEO LỚP (QUIZ ROOMS)
CREATE TABLE IF NOT EXISTS public.quiz_rooms (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    class_name TEXT NOT NULL,
    quiz_id TEXT NOT NULL,
    quiz_title TEXT NOT NULL,
    module_type TEXT DEFAULT 'LESSON',
    room_code TEXT NOT NULL UNIQUE,
    duration_minutes INTEGER DEFAULT 20,
    practice_mode TEXT DEFAULT 'INSTANT',
    max_attempts INTEGER DEFAULT 0,
    start_time TIMESTAMPTZ,
    end_time TIMESTAMPTZ,
    status TEXT DEFAULT 'OPEN',
    allow_edit_class BOOLEAN DEFAULT TRUE,
    notes TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Migration an toàn cho bảng quiz_rooms đã tồn tại từ bản cũ
ALTER TABLE public.quiz_rooms ADD COLUMN IF NOT EXISTS module_type TEXT DEFAULT 'LESSON';
ALTER TABLE public.quiz_rooms ADD COLUMN IF NOT EXISTS practice_mode TEXT DEFAULT 'INSTANT';
ALTER TABLE public.quiz_rooms ADD COLUMN IF NOT EXISTS max_attempts INTEGER DEFAULT 0;
ALTER TABLE public.quiz_rooms ADD COLUMN IF NOT EXISTS start_time TIMESTAMPTZ;
ALTER TABLE public.quiz_rooms ADD COLUMN IF NOT EXISTS end_time TIMESTAMPTZ;
ALTER TABLE public.quiz_rooms ADD COLUMN IF NOT EXISTS status TEXT DEFAULT 'OPEN';
ALTER TABLE public.quiz_rooms ADD COLUMN IF NOT EXISTS allow_edit_class BOOLEAN DEFAULT TRUE;

CREATE INDEX IF NOT EXISTS idx_rooms_class_name ON public.quiz_rooms (class_name);
CREATE INDEX IF NOT EXISTS idx_rooms_code ON public.quiz_rooms (room_code);

-- 7. BẢNG LƯU TRỮ NGÂN HÀNG CÂU HỎI TẬP TRUNG (QUIZ QUESTIONS)
CREATE TABLE IF NOT EXISTS public.quiz_questions (
    id BIGINT PRIMARY KEY,
    part INTEGER DEFAULT 1,
    type TEXT DEFAULT 'MCQ',
    level TEXT,
    module_type TEXT DEFAULT 'LESSON',
    topic_id TEXT,
    lesson_id TEXT DEFAULT 'bai-7-html',
    quiz_ids JSONB DEFAULT '[]'::jsonb,
    image_url TEXT,
    images JSONB DEFAULT '[]'::jsonb,
    source TEXT,
    prompt TEXT NOT NULL,
    options JSONB,
    correct_index INTEGER,
    explanation TEXT,
    statements JSONB,
    context_title TEXT,
    context_desc TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Migration an toàn cho bảng quiz_questions đã tồn tại từ bản cũ
ALTER TABLE public.quiz_questions ADD COLUMN IF NOT EXISTS module_type TEXT DEFAULT 'LESSON';
ALTER TABLE public.quiz_questions ADD COLUMN IF NOT EXISTS topic_id TEXT;
ALTER TABLE public.quiz_questions ADD COLUMN IF NOT EXISTS lesson_id TEXT DEFAULT 'bai-7-html';
ALTER TABLE public.quiz_questions ADD COLUMN IF NOT EXISTS quiz_ids JSONB DEFAULT '[]'::jsonb;
ALTER TABLE public.quiz_questions ADD COLUMN IF NOT EXISTS image_url TEXT;
ALTER TABLE public.quiz_questions ADD COLUMN IF NOT EXISTS images JSONB DEFAULT '[]'::jsonb;
ALTER TABLE public.quiz_questions ADD COLUMN IF NOT EXISTS source TEXT;

-- 7B. BẢNG LƯU METADATA HÌNH ẢNH ĐỀ THI (LIÊN KẾT SUPABASE STORAGE exam-images)
-- Khóa ngoại liên kết trực tiếp với bảng public.quiz_questions(id) hiện có (không tạo bảng questions trùng lặp).
-- Không lưu dữ liệu Base64 trong PostgreSQL — chỉ lưu storage_path và metadata.
CREATE TABLE IF NOT EXISTS public.question_images (
    image_id TEXT PRIMARY KEY,
    exam_id TEXT DEFAULT 'bank',
    question_id BIGINT,
    storage_path TEXT,
    image_url TEXT NOT NULL,
    file_name TEXT,
    file_type TEXT,
    file_size BIGINT DEFAULT 0,
    width INTEGER,
    height INTEGER,
    position TEXT DEFAULT 'after_question',
    alt TEXT,
    alt_text TEXT,
    caption TEXT,
    align TEXT DEFAULT 'center',
    width_pct INTEGER DEFAULT 100,
    order_index INTEGER DEFAULT 0,
    uploaded_at TIMESTAMPTZ DEFAULT NOW()
);

-- Migration an toàn cho bảng question_images đã tồn tại
ALTER TABLE public.question_images ADD COLUMN IF NOT EXISTS file_size BIGINT DEFAULT 0;
ALTER TABLE public.question_images ADD COLUMN IF NOT EXISTS alt_text TEXT;
ALTER TABLE public.question_images ADD COLUMN IF NOT EXISTS order_index INTEGER DEFAULT 0;
ALTER TABLE public.question_images ADD COLUMN IF NOT EXISTS storage_path TEXT;

-- Khóa ngoại an toàn tới public.quiz_questions(id) (chỉ thêm nếu chưa có và dữ liệu cũ hợp lệ)
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'fk_question_images_question_id'
    ) THEN
        ALTER TABLE public.question_images
            ADD CONSTRAINT fk_question_images_question_id
            FOREIGN KEY (question_id) REFERENCES public.quiz_questions(id)
            ON DELETE CASCADE;
    END IF;
EXCEPTION WHEN OTHERS THEN
    NULL;
END $$;

CREATE INDEX IF NOT EXISTS idx_question_images_qid ON public.question_images (question_id);
CREATE INDEX IF NOT EXISTS idx_question_images_exam ON public.question_images (exam_id);
CREATE INDEX IF NOT EXISTS idx_question_images_storage_path ON public.question_images (storage_path);

-- 8. BẢNG LOG CHI TIẾT CÂU TRẢ LỜI (PHỤC VỤ PHÂN TÍCH TỶ LỆ SAI TỪNG CÂU)
CREATE TABLE IF NOT EXISTS public.student_answers (
    id TEXT PRIMARY KEY,
    attempt_id TEXT NOT NULL,
    question_id BIGINT NOT NULL,
    question_type TEXT NOT NULL,
    answer_data JSONB,
    score_earned NUMERIC(4, 2) DEFAULT 0,
    max_score NUMERIC(4, 2) DEFAULT 0,
    is_correct BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_student_answers_attempt ON public.student_answers (attempt_id);
CREATE INDEX IF NOT EXISTS idx_student_answers_question ON public.student_answers (question_id);

-- 9. BẢNG CÀI ĐẶT BÀI TẬP VÀ MÃ PIN (QUIZ SETTINGS)
CREATE TABLE IF NOT EXISTS public.quiz_settings (
    id TEXT PRIMARY KEY,
    title TEXT NOT NULL,
    subject TEXT NOT NULL,
    pin_code TEXT NOT NULL,
    duration_minutes INTEGER DEFAULT 20,
    total_points INTEGER DEFAULT 26,
    is_redo_allowed BOOLEAN DEFAULT TRUE,
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

INSERT INTO public.quiz_settings (id, title, subject, pin_code, duration_minutes, total_points, is_redo_allowed)
VALUES ('bai-7-html', 'Bài 7: HTML và Cấu Trúc Trang Web', 'Tin học 12', '789123', 20, 26, true)
ON CONFLICT (id) DO NOTHING;

-- Phòng mẫu mặc định cho các lớp
INSERT INTO public.quiz_rooms (id, name, class_name, quiz_id, quiz_title, module_type, room_code, duration_minutes, notes)
VALUES
  ('room-12a1', 'Phòng Ôn Tập Bài 7 HTML - Lớp 12A1', '12A1', 'bai-7-html', 'Bài 7: HTML và Cấu Trúc Trang Web', 'LESSON', '121001', 20, 'Ôn tập trắc nghiệm Bài 7 có chấm điểm hệ số 1. Nộp bài trước 21h00.'),
  ('room-12-1b', 'Phòng Kiểm Tra 15 Phút - Lớp 12/1B', '12/1B', 'bai-7-html', 'Bài 7: HTML và Cấu Trúc Trang Web', 'PERIODIC', '121002', 20, 'Lớp 12/1B vào làm bài nghiêm túc, điểm lưu trên Supabase Cloud.'),
  ('room-12a2', 'Phòng Luyện Thi Trắc Nghiệm - Lớp 12A2', '12A2', 'bai-7-html', 'Bài 7: HTML và Cấu Trúc Trang Web', 'GRADUATION', '121003', 20, 'Luyện tập kỹ năng đọc và nhận biết thẻ HTML cấu trúc trang web.')
ON CONFLICT (id) DO NOTHING;

-- 10. CẤP QUYỀN TRUY CẬP CHO VAI TRÒ ANON VÀ AUTHENTICATED
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON TABLE public.study_categories TO anon, authenticated;
GRANT ALL ON TABLE public.study_topics TO anon, authenticated;
GRANT ALL ON TABLE public.lessons TO anon, authenticated;
GRANT ALL ON TABLE public.quiz_folders TO anon, authenticated;
GRANT ALL ON TABLE public.quizzes TO anon, authenticated;
GRANT ALL ON TABLE public.student_attempts TO anon, authenticated;
GRANT ALL ON TABLE public.student_answers TO anon, authenticated;
GRANT ALL ON TABLE public.quiz_rooms TO anon, authenticated;
GRANT ALL ON TABLE public.quiz_questions TO anon, authenticated;
GRANT ALL ON TABLE public.question_images TO anon, authenticated;
GRANT ALL ON TABLE public.quiz_settings TO anon, authenticated;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;

-- 11. KÍCH HOẠT ROW LEVEL SECURITY (RLS)
ALTER TABLE public.study_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.study_topics ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_folders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quizzes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.student_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.student_answers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.question_images ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_settings ENABLE ROW LEVEL SECURITY;

-- 12. CHÍNH SÁCH BẢO MẬT (RLS POLICIES)
-- Lưu ý bảo mật: Để hỗ trợ chế độ Khách (Guest) không đăng nhập trên web hiện tại,
-- các policy bên dưới cho phép anon đọc/ghi các bảng học tập.
-- Khi triển khai production có Supabase Auth cho giáo viên, nên giới hạn
-- UPDATE/DELETE trên quiz_rooms, quiz_questions, quizzes, student_attempts theo auth.uid().

DROP POLICY IF EXISTS "Cho phep doc danh muc" ON public.study_categories;
CREATE POLICY "Cho phep doc danh muc" ON public.study_categories FOR SELECT USING (true);

DROP POLICY IF EXISTS "Cho phep doc chu de" ON public.study_topics;
CREATE POLICY "Cho phep doc chu de" ON public.study_topics FOR SELECT USING (true);
DROP POLICY IF EXISTS "Cho phep quan ly chu de" ON public.study_topics;
CREATE POLICY "Cho phep quan ly chu de" ON public.study_topics FOR ALL USING (true);

DROP POLICY IF EXISTS "Cho phep doc bai hoc" ON public.lessons;
CREATE POLICY "Cho phep doc bai hoc" ON public.lessons FOR SELECT USING (true);
DROP POLICY IF EXISTS "Cho phep quan ly bai hoc" ON public.lessons;
CREATE POLICY "Cho phep quan ly bai hoc" ON public.lessons FOR ALL USING (true);

DROP POLICY IF EXISTS "Cho phep doc thu muc de" ON public.quiz_folders;
CREATE POLICY "Cho phep doc thu muc de" ON public.quiz_folders FOR SELECT USING (true);
DROP POLICY IF EXISTS "Cho phep quan ly thu muc de" ON public.quiz_folders;
CREATE POLICY "Cho phep quan ly thu muc de" ON public.quiz_folders FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Cho phep doc bo de" ON public.quizzes;
CREATE POLICY "Cho phep doc bo de" ON public.quizzes FOR SELECT USING (true);
DROP POLICY IF EXISTS "Cho phep quan ly bo de" ON public.quizzes;
CREATE POLICY "Cho phep quan ly bo de" ON public.quizzes FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Cho phep doc ket qua lam bai" ON public.student_attempts;
CREATE POLICY "Cho phep doc ket qua lam bai" ON public.student_attempts FOR SELECT USING (true);
DROP POLICY IF EXISTS "Cho phep them ket qua lam bai" ON public.student_attempts;
CREATE POLICY "Cho phep them ket qua lam bai" ON public.student_attempts FOR INSERT WITH CHECK (true);
DROP POLICY IF EXISTS "Cho phep sua ket qua" ON public.student_attempts;
CREATE POLICY "Cho phep sua ket qua" ON public.student_attempts FOR UPDATE USING (true) WITH CHECK (true);
DROP POLICY IF EXISTS "Cho phep quan ly xoa ket qua" ON public.student_attempts;
CREATE POLICY "Cho phep quan ly xoa ket qua" ON public.student_attempts FOR DELETE USING (true);

DROP POLICY IF EXISTS "Cho phep doc chi tiet cau tra loi" ON public.student_answers;
CREATE POLICY "Cho phep doc chi tiet cau tra loi" ON public.student_answers FOR SELECT USING (true);
DROP POLICY IF EXISTS "Cho phep them chi tiet cau tra loi" ON public.student_answers;
CREATE POLICY "Cho phep them chi tiet cau tra loi" ON public.student_answers FOR INSERT WITH CHECK (true);
DROP POLICY IF EXISTS "Cho phep cap nhat chi tiet cau tra loi" ON public.student_answers;
CREATE POLICY "Cho phep cap nhat chi tiet cau tra loi" ON public.student_answers FOR UPDATE USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Cho phep doc danh sach phong" ON public.quiz_rooms;
CREATE POLICY "Cho phep doc danh sach phong" ON public.quiz_rooms FOR SELECT USING (true);
DROP POLICY IF EXISTS "Cho phep them phong" ON public.quiz_rooms;
CREATE POLICY "Cho phep them phong" ON public.quiz_rooms FOR INSERT WITH CHECK (true);
DROP POLICY IF EXISTS "Cho phep cap nhat phong" ON public.quiz_rooms;
CREATE POLICY "Cho phep cap nhat phong" ON public.quiz_rooms FOR ALL USING (true);
DROP POLICY IF EXISTS "Cho phep xoa phong" ON public.quiz_rooms;
CREATE POLICY "Cho phep xoa phong" ON public.quiz_rooms FOR DELETE USING (true);

DROP POLICY IF EXISTS "Cho phep doc ngan hang cau hoi" ON public.quiz_questions;
CREATE POLICY "Cho phep doc ngan hang cau hoi" ON public.quiz_questions FOR SELECT USING (true);
DROP POLICY IF EXISTS "Cho phep quan ly cau hoi" ON public.quiz_questions;
CREATE POLICY "Cho phep quan ly cau hoi" ON public.quiz_questions FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Cho phep doc anh cau hoi" ON public.question_images;
CREATE POLICY "Cho phep doc anh cau hoi" ON public.question_images FOR SELECT USING (true);
DROP POLICY IF EXISTS "Cho phep quan ly anh cau hoi" ON public.question_images;
CREATE POLICY "Cho phep quan ly anh cau hoi" ON public.question_images FOR ALL USING (true) WITH CHECK (true);

-- 12B. SUPABASE STORAGE BUCKET CHO HÌNH ẢNH ĐỀ THI (exam-images)
-- Mặc định giữ public = true để tương thích chế độ Khách (Guest) không đăng nhập hiện tại của web.
-- Khi triển khai production có Supabase Auth cho giáo viên, có thể bật private bucket + Signed URL theo mẫu bên dưới.
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'exam-images',
    'exam-images',
    true,
    10485760,
    ARRAY['image/png', 'image/jpeg', 'image/webp', 'image/gif']
)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "Cho phep xem anh de thi" ON storage.objects;
CREATE POLICY "Cho phep xem anh de thi" ON storage.objects FOR SELECT USING (bucket_id = 'exam-images');
DROP POLICY IF EXISTS "Cho phep tai anh de thi" ON storage.objects;
CREATE POLICY "Cho phep tai anh de thi" ON storage.objects FOR INSERT WITH CHECK (bucket_id = 'exam-images');
DROP POLICY IF EXISTS "Cho phep cap nhat anh de thi" ON storage.objects;
CREATE POLICY "Cho phep cap nhat anh de thi" ON storage.objects FOR UPDATE USING (bucket_id = 'exam-images') WITH CHECK (bucket_id = 'exam-images');
DROP POLICY IF EXISTS "Cho phep xoa anh de thi" ON storage.objects;
CREATE POLICY "Cho phep xoa anh de thi" ON storage.objects FOR DELETE USING (bucket_id = 'exam-images');

-- MẪU SIẾT CHẶT BẢO MẬT KHI BẬT SUPABASE AUTH (chạy sau khi tích hợp đăng nhập Supabase Auth cho giáo viên):
-- UPDATE storage.buckets SET public = false WHERE id = 'exam-images';
-- DROP POLICY IF EXISTS "Cho phep tai anh de thi" ON storage.objects;
-- CREATE POLICY "Giao vien tai anh de thi" ON storage.objects FOR INSERT TO authenticated WITH CHECK (bucket_id = 'exam-images' AND (auth.jwt() -> 'app_metadata' ->> 'role') = 'teacher');
-- DROP POLICY IF EXISTS "Cho phep xoa anh de thi" ON storage.objects;
-- CREATE POLICY "Giao vien xoa anh de thi" ON storage.objects FOR DELETE TO authenticated USING (bucket_id = 'exam-images' AND (auth.jwt() -> 'app_metadata' ->> 'role') = 'teacher');
-- DROP POLICY IF EXISTS "Cho phep quan ly anh cau hoi" ON public.question_images;
-- CREATE POLICY "Giao vien quan ly anh cau hoi" ON public.question_images FOR ALL TO authenticated USING ((auth.jwt() -> 'app_metadata' ->> 'role') = 'teacher') WITH CHECK ((auth.jwt() -> 'app_metadata' ->> 'role') = 'teacher');

DROP POLICY IF EXISTS "Cho phep doc cai dat" ON public.quiz_settings;
CREATE POLICY "Cho phep doc cai dat" ON public.quiz_settings FOR SELECT USING (true);
DROP POLICY IF EXISTS "Cho phep cap nhat cai dat" ON public.quiz_settings;
CREATE POLICY "Cho phep cap nhat cai dat" ON public.quiz_settings FOR ALL USING (true);

-- 13. BẬT TÍNH NĂNG REALTIME (NHẬN ĐIỂM HỌC SINH TỨC THÌ QUA WEBSOCKET)
DO $$
BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.student_attempts;
EXCEPTION WHEN OTHERS THEN
    NULL;
END $$;

DO $$
BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.quiz_rooms;
EXCEPTION WHEN OTHERS THEN
    NULL;
END $$;

DO $$
BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.quizzes;
EXCEPTION WHEN OTHERS THEN
    NULL;
END $$;

DO $$
BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.quiz_folders;
EXCEPTION WHEN OTHERS THEN
    NULL;
END $$;

-- Làm mới schema cache của PostgREST để API nhận ngay các cột mới
NOTIFY pgrst, 'reload schema';
