-- Xóa toàn bộ dữ liệu DEMO (scripts/demo/1-before.sql, 2-after.sql, V20 seed, dashboard-sample-data.sql),
-- kể cả những gì tạo thêm trong lúc demo cho/bởi tài khoản @demo.invalid. Dữ liệu thật không bị đụng.
BEGIN;

CREATE TEMP TABLE demo_users ON COMMIT DROP AS SELECT id FROM users WHERE email LIKE '%@demo.invalid';
CREATE TEMP TABLE demo_events ON COMMIT DROP AS
  SELECT id FROM events WHERE id::text LIKE 'e0000000-0000-0000-0000-0000000000%';
CREATE TEMP TABLE demo_partners ON COMMIT DROP AS
  SELECT id FROM partners WHERE id::text LIKE 'd7000000-%' OR created_by IN (SELECT id FROM demo_users);

DELETE FROM notifications
 WHERE id::text LIKE 'd6000000-%'
    OR id IN (SELECT md5('ndc-seed-n' || k || ':' || u.id::text)::uuid FROM generate_series(1, 6) k, users u)
    OR user_id IN (SELECT id FROM demo_users) OR created_by IN (SELECT id FROM demo_users);
DELETE FROM activity_logs WHERE id::text LIKE 'd5000000-%' OR user_id IN (SELECT id FROM demo_users);
DELETE FROM task_comments WHERE user_id IN (SELECT id FROM demo_users);
DELETE FROM tasks WHERE id::text LIKE 'd1000000-%'
    OR assigned_to IN (SELECT id FROM demo_users) OR assigned_by IN (SELECT id FROM demo_users);
DELETE FROM transactions WHERE id::text LIKE 'd2000000-%' OR id::text LIKE 'dc000000-%'
    OR created_by IN (SELECT id FROM demo_users);
DELETE FROM media_links WHERE id::text LIKE 'd3000000-%' OR created_by IN (SELECT id FROM demo_users);
DELETE FROM outreach_logs WHERE partner_id IN (SELECT id FROM demo_partners) OR created_by IN (SELECT id FROM demo_users);
DELETE FROM collaborations WHERE partner_id IN (SELECT id FROM demo_partners) OR created_by IN (SELECT id FROM demo_users);
DELETE FROM partners WHERE id IN (SELECT id FROM demo_partners);
DELETE FROM seasons WHERE id::text LIKE 'd4000000-%';
DELETE FROM event_attendees WHERE id::text LIKE 'db000000-%';
DELETE FROM events WHERE id IN (SELECT id FROM demo_events);
-- Do dashboard-sample-data.sql bật; trước khi demo production chưa có tick này.
DELETE FROM module_permissions WHERE module = 'SPONSORS' AND department = 'DOI_NGOAI';
DELETE FROM users WHERE id IN (SELECT id FROM demo_users);

COMMIT;
