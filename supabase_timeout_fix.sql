-- ============================================================================
-- QUIZ SMART — TỐI ƯU CHỐNG LỖI SUPABASE [57014] STATEMENT TIMEOUT
-- Bảng mục tiêu: public.student_attempts
-- Nguyên tắc an toàn dữ liệu:
--   - KHÔNG DROP / TRUNCATE / DELETE bất kỳ dữ liệu nào.
--   - KHÔNG tắt Row Level Security (RLS).
--   - KHÔNG tự ý tăng statement_timeout toàn cục.
--   - Mọi lệnh đều idempotent (chạy lại nhiều lần không lỗi).
-- Hướng dẫn: Mở Supabase Dashboard -> SQL Editor -> dán toàn bộ file này -> Run.
-- ============================================================================

-- 1. INDEX PHỨC HỢP PHỤC VỤ TRUY VẤN THỰC TẾ (LỌC + SẮP XẾP GIẢM DẦN THEO submitted_at)
CREATE INDEX IF NOT EXISTS idx_attempts_submitted_at
    ON public.student_attempts (submitted_at DESC);

CREATE INDEX IF NOT EXISTS idx_attempts_room_submitted
    ON public.student_attempts (room_id, submitted_at DESC);

CREATE INDEX IF NOT EXISTS idx_attempts_class_submitted
    ON public.student_attempts (class_name, submitted_at DESC);

CREATE INDEX IF NOT EXISTS idx_attempts_quiz_submitted
    ON public.student_attempts (quiz_id, submitted_at DESC);

-- 2. RPC THỐNG KÊ NHẸ CHO 1 PHÒNG THI CỤ THỂ (TÍNH TRONG POSTGRESQL, KHÔNG KÉO TOÀN BỘ DÒNG)
-- Dùng SECURITY INVOKER để giữ nguyên kiểm soát RLS hiện hành.
CREATE OR REPLACE FUNCTION public.get_room_attempt_stats(p_room_id TEXT)
RETURNS TABLE (
    attempt_count BIGINT,
    avg_score NUMERIC,
    max_score NUMERIC,
    min_score NUMERIC,
    passed_count BIGINT,
    failed_count BIGINT
)
LANGUAGE sql
STABLE
SECURITY INVOKER
AS $$
    SELECT
        COUNT(*)::BIGINT AS attempt_count,
        CASE WHEN COUNT(*) > 0 THEN ROUND(AVG(score)::NUMERIC, 2) ELSE NULL END AS avg_score,
        CASE WHEN COUNT(*) > 0 THEN ROUND(MAX(score)::NUMERIC, 2) ELSE NULL END AS max_score,
        CASE WHEN COUNT(*) > 0 THEN ROUND(MIN(score)::NUMERIC, 2) ELSE NULL END AS min_score,
        COUNT(*) FILTER (WHERE score >= 5)::BIGINT AS passed_count,
        COUNT(*) FILTER (WHERE score < 5)::BIGINT AS failed_count
    FROM public.student_attempts
    WHERE room_id = p_room_id;
$$;

-- 3. RPC THỐNG KÊ NHẸ CHO TẤT CẢ PHÒNG THI (CHỈ TRẢ VỀ 1 DÒNG / PHÒNG)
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
LANGUAGE sql
STABLE
SECURITY INVOKER
AS $$
    SELECT
        sa.room_id,
        COUNT(*)::BIGINT AS attempt_count,
        CASE WHEN COUNT(*) > 0 THEN ROUND(AVG(sa.score)::NUMERIC, 2) ELSE NULL END AS avg_score,
        CASE WHEN COUNT(*) > 0 THEN ROUND(MAX(sa.score)::NUMERIC, 2) ELSE NULL END AS max_score,
        CASE WHEN COUNT(*) > 0 THEN ROUND(MIN(sa.score)::NUMERIC, 2) ELSE NULL END AS min_score,
        COUNT(*) FILTER (WHERE sa.score >= 5)::BIGINT AS passed_count,
        COUNT(*) FILTER (WHERE sa.score < 5)::BIGINT AS failed_count
    FROM public.student_attempts sa
    WHERE sa.room_id IS NOT NULL AND sa.room_id <> ''
    GROUP BY sa.room_id;
$$;

-- 4. RPC THỐNG KÊ TỔNG QUAN CHO MÀN HÌNH GIÁO VIÊN (1 DÒNG DUY NHẤT)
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
LANGUAGE sql
STABLE
SECURITY INVOKER
AS $$
    SELECT
        COUNT(*)::BIGINT AS total_count,
        CASE WHEN COUNT(*) > 0 THEN ROUND(AVG(score)::NUMERIC, 2) ELSE 0 END AS avg_score,
        CASE WHEN COUNT(*) > 0 THEN ROUND(MAX(score)::NUMERIC, 2) ELSE NULL END AS max_score,
        CASE WHEN COUNT(*) > 0 THEN ROUND(MIN(score)::NUMERIC, 2) ELSE NULL END AS min_score,
        COUNT(*) FILTER (WHERE score >= 8)::BIGINT AS gioi_count,
        COUNT(*) FILTER (WHERE score >= 6.5 AND score < 8)::BIGINT AS kha_count,
        COUNT(*) FILTER (WHERE score >= 5 AND score < 6.5)::BIGINT AS tb_count,
        COUNT(*) FILTER (WHERE score < 5)::BIGINT AS chua_dat_count,
        COUNT(*) FILTER (
            WHERE (room_id IS NULL OR room_id = '')
              AND (room_code IS NULL OR room_code = '')
        )::BIGINT AS unlinked_count
    FROM public.student_attempts;
$$;

-- 5. CẤP QUYỀN GỌI RPC CHO ANON & AUTHENTICATED (KHÔNG CẤP THÊM QUYỀN XÓA/SỬA)
GRANT EXECUTE ON FUNCTION public.get_room_attempt_stats(TEXT) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_rooms_attempt_stats() TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_attempts_overview_stats() TO anon, authenticated;

-- 6. CẬP NHẬT THỐNG KÊ PLANNER & RELOAD SCHEMA CACHE POSTGREST
ANALYZE public.student_attempts;
NOTIFY pgrst, 'reload schema';

-- ============================================================================
-- 7. TRUY VẤN KIỂM TRA HIỆU NĂNG THỰC TẾ (BỎ COMMENT ĐỂ CHẠY THỬ TRONG SQL EDITOR)
-- ============================================================================
-- Kiểm tra dung lượng bảng và TOAST (xem session_data cũ có đang phình lớn không):
-- SELECT
--     relname,
--     pg_size_pretty(pg_relation_size(oid)) AS table_size,
--     pg_size_pretty(pg_total_relation_size(oid) - pg_relation_size(oid) - pg_indexes_size(oid)) AS toast_size,
--     pg_size_pretty(pg_indexes_size(oid)) AS index_size,
--     pg_size_pretty(pg_total_relation_size(oid)) AS total_size
-- FROM pg_class
-- WHERE relname = 'student_attempts';
--
-- Kiểm tra kích thước trung bình & lớn nhất của cột session_data (bytes):
-- SELECT
--     COUNT(*) AS row_count,
--     ROUND(AVG(pg_column_size(session_data))) AS avg_session_bytes,
--     MAX(pg_column_size(session_data)) AS max_session_bytes
-- FROM public.student_attempts;
--
-- Kiểm tra execution plan sau khi tạo index phức hợp:
-- EXPLAIN (ANALYZE, BUFFERS)
-- SELECT id, student_name, class_name, room_id, room_code, quiz_id, score, submitted_at
-- FROM public.student_attempts
-- WHERE room_id = 'room-12a1'
-- ORDER BY submitted_at DESC
-- LIMIT 30 OFFSET 0;
--
-- Kiểm tra thống kê RPC:
-- SELECT * FROM public.get_rooms_attempt_stats();
-- SELECT * FROM public.get_attempts_overview_stats();
