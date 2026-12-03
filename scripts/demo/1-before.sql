-- Dữ liệu DEMO cho production (xóa bằng scripts/demo/remove.sql).
-- Thứ tự chạy (mỗi file một lần, chạy lại an toàn):
--   scripts/demo/1-before.sql
--   backend/src/main/resources/db/seed/V20__seed_sample_events.sql
--   backend/dev-seed/dashboard-sample-data.sql
--   scripts/demo/2-after.sql
-- Dấu hiệu nhận biết để xóa: email @demo.invalid, sự kiện e0000000-…, id cố định d1..dc000000-….

-- 50 thành viên giả. Email @demo.invalid không phải tài khoản Google nào nên không ai đăng nhập được bằng chúng.
-- 6 người đầu là trưởng ban của 6 ban; 3 người bị khóa (i chia hết cho 13).
WITH sample_members AS (
  SELECT
    i,
    (ARRAY[
      'Nguyễn Minh Anh', 'Trần Hải Đăng', 'Lê Thu Hà', 'Phạm Đức Huy',
      'Hoàng Khánh Linh', 'Vũ Quang Minh', 'Đỗ Ngọc Anh', 'Bùi Gia Bảo',
      'Đặng Phương Chi', 'Ngô Thành Công', 'Dương Mai Hương', 'Lý Tuấn Kiệt',
      'Trịnh Hoàng Long', 'Mai Nhật Nam', 'Tạ Bảo Ngọc', 'Cao Minh Phúc',
      'Phan Thảo Quỳnh', 'Hồ Đức Thành', 'Chu Anh Thư', 'Lương Hải Yến'
    ])[((i - 1) % 20) + 1] AS full_name
  FROM generate_series(1, 50) AS i
)
INSERT INTO users (email, full_name, role, department, phone, student_id, is_active)
SELECT
  'demo.tv' || lpad(i::text, 2, '0') || '@demo.invalid',
  full_name,
  CASE WHEN i <= 6 THEN 'truong_ban'::role_enum ELSE 'member'::role_enum END,
  (ARRAY[
    'truyen_thong'::department_enum, 'doi_ngoai'::department_enum, 'noi_dung'::department_enum,
    'su_kien'::department_enum, 'ky_thuat'::department_enum, 'nhan_su'::department_enum
  ])[((i - 1) % 6) + 1],
  '09' || lpad((10000000 + i)::text, 8, '0'),
  'DEMO' || lpad(i::text, 4, '0'),
  i % 13 <> 0
FROM sample_members
ON CONFLICT (email) DO NOTHING;

-- 2 sự kiện tháng 10/2026 (dashboard-sample-data.sql gắn task/thu chi vào đây) + 1 sự kiện sắp tới có người đăng ký.
-- Workshop có dự toán thấp để hiện cảnh báo chi ≥ 80%.
INSERT INTO events (id, title, description, location, event_date, status, budget, resource_urls, created_by)
SELECT v.id::uuid, v.title, v.description, v.location, v.event_date::timestamptz, v.status::event_status_enum,
       v.budget, '[]'::jsonb,
       (SELECT id FROM users WHERE role = 'bcn' AND is_active AND email <> 'system@ndc.neu.edu.vn' ORDER BY email LIMIT 1)
FROM (VALUES
  ('e0000000-0000-0000-0000-000000000011', 'NEU Debate 2026', 'Giải tranh biện nội bộ mùa thu 2026 theo thể thức BP.',
   'Hội trường A2 - ĐH Kinh tế Quốc dân', '2026-10-18 08:00+07', 'finished', 25000000),
  ('e0000000-0000-0000-0000-000000000012', 'Workshop tháng 10: Phản biện trong 7 phút', 'Workshop kỹ năng phản biện cho thành viên mới.',
   'Phòng B102 - Tòa A2', '2026-10-23 18:30+07', 'finished', 2000000),
  ('e0000000-0000-0000-0000-000000000013', 'NEU Debate Open 2026 - Vòng loại', 'Vòng loại giải mở rộng, mở đăng ký cho sinh viên các trường.',
   'Hội trường A2 - ĐH Kinh tế Quốc dân', '2026-12-20 08:00+07', 'upcoming', 40000000)
) AS v(id, title, description, location, event_date, status, budget)
ON CONFLICT (id) DO NOTHING;
