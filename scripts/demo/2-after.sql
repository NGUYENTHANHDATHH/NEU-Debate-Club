-- Dữ liệu DEMO bổ sung, chạy SAU dashboard-sample-data.sql (xem thứ tự ở 1-before.sql).

-- Người đăng ký sự kiện: giải tháng 10 (20 người, đa số đã check-in/out) và vòng loại sắp tới (12 người, chưa check-in).
INSERT INTO event_attendees (id, event_id, full_name, email, phone, student_id, organization,
                             checked_in_at, checked_out_at, checked_in_by, registered_at, created_at, updated_at)
SELECT ('db000000-0000-4000-8000-' || lpad(g.n::text, 12, '0'))::uuid,
       g.event_id::uuid,
       (ARRAY['Nguyễn Hoài Nam', 'Trần Bảo Châu', 'Lê Minh Khôi', 'Phạm Thu Trang', 'Hoàng Gia Huy', 'Vũ Ngọc Diệp',
              'Đinh Quốc Bảo', 'Bùi Khánh Vy', 'Đặng Tuấn Anh', 'Ngô Hà My'])[((g.n - 1) % 10) + 1],
       'demo.khach' || g.n || '@demo.invalid',
       '098' || lpad(g.n::text, 7, '0'),
       'DEMO' || lpad((1000 + g.n)::text, 4, '0'),
       (ARRAY['ĐH Kinh tế Quốc dân', 'ĐH Ngoại thương', 'Học viện Ngoại giao', 'ĐH Quốc gia Hà Nội'])[((g.n - 1) % 4) + 1],
       CASE WHEN g.finished AND g.n % 5 <> 0 THEN '2026-10-18 07:45+07'::timestamptz + (g.n || ' minutes')::interval END,
       CASE WHEN g.finished AND g.n % 5 <> 0 AND g.n % 3 <> 0 THEN '2026-10-18 17:30+07'::timestamptz END,
       CASE WHEN g.finished AND g.n % 5 <> 0 THEN
         (SELECT id FROM users WHERE role = 'bcn' AND is_active AND email <> 'system@ndc.neu.edu.vn' ORDER BY email LIMIT 1) END,
       g.reg_at, g.reg_at, g.reg_at
FROM (
  SELECT n, 'e0000000-0000-0000-0000-000000000011' AS event_id, true AS finished,
         '2026-10-05 10:00+07'::timestamptz + (n || ' hours')::interval AS reg_at
  FROM generate_series(1, 20) n
  UNION ALL
  SELECT n, 'e0000000-0000-0000-0000-000000000013', false,
         '2026-11-20 10:00+07'::timestamptz + (n || ' hours')::interval
  FROM generate_series(21, 32) n
) g
ON CONFLICT DO NOTHING;

-- Thu chi theo thành viên: phí kỳ II (10 người chưa đóng, 6 người đã đóng), 1 khoản chưa đóng của BCN
-- để thử "Thu chi của tôi" + QR PayOS, và 2 khoản hoàn ứng.
WITH m AS (
  SELECT id, row_number() OVER (ORDER BY email) AS n
  FROM users WHERE email LIKE '%@demo.invalid' AND is_active AND role = 'member'
), b AS (
  SELECT id FROM users WHERE role = 'bcn' AND is_active AND email <> 'system@ndc.neu.edu.vn' ORDER BY email LIMIT 1
)
INSERT INTO transactions (id, type, amount, description, category, transaction_date, created_by, member_id, paid, created_at, updated_at)
SELECT v.id::uuid, v.type::transaction_type_enum, v.amount, v.description, v.category, v.tx_date::date,
       b.id, v.member_id, v.paid, (v.tx_date || ' 20:00+07')::timestamptz, (v.tx_date || ' 20:00+07')::timestamptz
FROM b, (
  SELECT 'dc000000-0000-4000-8000-' || lpad(m.n::text, 12, '0') AS id, 'income' AS type, 200000::numeric AS amount,
         'Phí thành viên kỳ II năm học 2026–2027' AS description, 'Phí thành viên' AS category,
         '2026-11-25' AS tx_date, m.id AS member_id, m.n > 10 AS paid
  FROM m WHERE m.n <= 16
  UNION ALL
  SELECT 'dc000000-0000-4000-8000-000000000100', 'income', 200000, 'Phí thành viên kỳ II năm học 2026–2027', 'Phí thành viên',
         '2026-11-25', (SELECT id FROM b), false
  UNION ALL
  SELECT 'dc000000-0000-4000-8000-0000000002' || lpad(m.n::text, 2, '0'), 'expense', 150000 * m.n,
         'Hoàn ứng tiền in ấn tài liệu workshop', 'Hoàn ứng', '2026-11-28', m.id, true
  FROM m WHERE m.n <= 2
) v
ON CONFLICT (id) DO NOTHING;
