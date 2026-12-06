-- ==========================================================
-- gov_transactions : سكربت البيانات التجريبية
-- شغّله بعد ما تنفّذ سكربت إنشاء الجداول (السكيما) بنجاح
-- ملاحظة: البيانات عشوائية، فكل مرة تشغّله الأرقام بتتغير شوي
-- ==========================================================

USE gov_transactions;

-- السماح بالتعديل الجماعي (Workbench بيمنعه افتراضياً)
SET SQL_SAFE_UPDATES = 0;

-- ----------------------------------------------------------
-- 0) تفريغ الجداول (عشان تقدر تعيد تشغيل السكربت أكثر من مرة)
-- ----------------------------------------------------------
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE documents;
TRUNCATE TABLE payments;
TRUNCATE TABLE transaction_history;
TRUNCATE TABLE transactions;
TRUNCATE TABLE transaction_types;
TRUNCATE TABLE statuses;
TRUNCATE TABLE citizens;
TRUNCATE TABLE employees;
TRUNCATE TABLE departments;
SET FOREIGN_KEY_CHECKS = 1;

-- ----------------------------------------------------------
-- 1) الأقسام (7 أقسام، منهم 3 أقسام فرعية تابعة لوزارة الداخلية)
-- ----------------------------------------------------------
INSERT INTO departments (name, parent_id) VALUES
  ('وزارة الداخلية',          NULL),  -- 1
  ('وزارة الصحة',             NULL),  -- 2
  ('وزارة التربية والتعليم',  NULL),  -- 3
  ('دائرة الأحوال المدنية',   1),     -- 4
  ('دائرة الجوازات',          1),     -- 5
  ('دائرة الترخيص',           1),     -- 6
  ('أمانة عمان',              NULL);  -- 7

-- ----------------------------------------------------------
-- 2) الحالات
-- ----------------------------------------------------------
INSERT INTO statuses (name, is_final) VALUES
  ('جديدة',           FALSE),  -- 1
  ('قيد المعالجة',    FALSE),  -- 2
  ('بانتظار مستندات', FALSE),  -- 3
  ('مكتملة',          TRUE),   -- 4
  ('مرفوضة',          TRUE);   -- 5

-- ----------------------------------------------------------
-- 3) أنواع المعاملات (14 نوع، لكل واحد رسوم ومدة إنجاز بالأيام)
-- ----------------------------------------------------------
INSERT INTO transaction_types (department_id, name, fee, sla_days) VALUES
  (4, 'استخراج هوية شخصية',        5.00,   3),
  (4, 'استخراج شهادة ميلاد',       2.00,   1),
  (4, 'تسجيل عقد زواج',           10.00,   5),
  (5, 'إصدار جواز سفر',           50.00,   7),
  (5, 'تجديد جواز سفر',           30.00,   5),
  (6, 'ترخيص مركبة',              40.00,   4),
  (6, 'تجديد رخصة قيادة',         20.00,   3),
  (6, 'إصدار رخصة قيادة جديدة',   35.00,  10),
  (2, 'تقرير طبي',                 8.00,   2),
  (2, 'بطاقة تأمين صحي',          12.00,   6),
  (3, 'معادلة شهادة',             25.00,  14),
  (3, 'كشف علامات',                3.00,   2),
  (7, 'رخصة مهن',                 30.00,   8),
  (7, 'ترخيص بناء',              100.00,  20);

-- ----------------------------------------------------------
-- 4) الموظفين (30 موظف)
-- أول 5 مدراء بدون مدير فوقهم
-- ----------------------------------------------------------
-- ملاحظة: بنحدد employee_id بنفسنا (= n) لأن MySQL بيترك فراغات بأرقام
-- الـ AUTO_INCREMENT لما نستعمل INSERT ... SELECT، وهاد كان بيسبب خطأ 1452
INSERT INTO employees (employee_id, department_id, manager_id, full_name, job_title, email, hire_date, salary)
WITH RECURSIVE nums AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 FROM nums WHERE n < 5
)
SELECT
  n,
  1 + (n MOD 7),
  NULL,
  CONCAT(
    ELT(1 + (n MOD 10), 'أحمد','محمد','خالد','عمر','سارة','ليلى','نور','هدى','يوسف','رنا'),
    ' ',
    ELT(1 + (n MOD 8), 'الخطيب','العلي','حداد','المصري','النجار','الشريف','القاسم','الزعبي')
  ),
  'مدير قسم',
  CONCAT('emp', n, '@gov.jo'),
  DATE_SUB('2020-01-01', INTERVAL (n * 200) DAY),
  1200 + (n * 100)
FROM nums;

-- باقي الموظفين (25) كل واحد تابع لواحد من المدراء الخمسة
INSERT INTO employees (employee_id, department_id, manager_id, full_name, job_title, email, hire_date, salary)
WITH RECURSIVE nums AS (
  SELECT 6 AS n
  UNION ALL
  SELECT n + 1 FROM nums WHERE n < 30
)
SELECT
  n,
  1 + (n MOD 7),
  1 + (n MOD 5),
  CONCAT(
    ELT(1 + (n MOD 10), 'أحمد','محمد','خالد','عمر','سارة','ليلى','نور','هدى','يوسف','رنا'),
    ' ',
    ELT(1 + (n MOD 8), 'الخطيب','العلي','حداد','المصري','النجار','الشريف','القاسم','الزعبي')
  ),
  ELT(1 + (n MOD 3), 'موظف', 'موظف أول', 'محاسب'),
  CONCAT('emp', n, '@gov.jo'),
  DATE_SUB('2025-06-01', INTERVAL ((n * 97) MOD 1800) DAY),
  500 + ((n MOD 7) * 75)
FROM nums;

-- ----------------------------------------------------------
-- 5) المواطنين (50 مواطن)
-- ----------------------------------------------------------
INSERT INTO citizens (citizen_id, national_no, full_name, birth_date, phone, city)
WITH RECURSIVE nums AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 FROM nums WHERE n < 50
)
SELECT
  n,
  CONCAT('99', LPAD(n, 8, '0')),
  CONCAT(
    ELT(1 + (n MOD 10), 'أحمد','محمد','خالد','عمر','سارة','ليلى','نور','هدى','يوسف','رنا'),
    ' ',
    ELT(1 + ((n DIV 3) MOD 8), 'الخطيب','العلي','حداد','المصري','النجار','الشريف','القاسم','الزعبي')
  ),
  DATE_SUB('2005-01-01', INTERVAL ((n * 173) MOD 15000) DAY),
  CONCAT('07', ELT(1 + (n MOD 3), '7','8','9'), LPAD((n * 37) MOD 10000000, 7, '0')),
  ELT(1 + (n MOD 6), 'عمان','إربد','الزرقاء','العقبة','السلط','مادبا')
FROM nums;

-- ----------------------------------------------------------
-- 6) المعاملات (300 معاملة خلال آخر 6 شهور تقريباً)
-- الحالة عشوائية، وأغلبها مكتملة
-- ----------------------------------------------------------
INSERT INTO transactions (citizen_id, type_id, status_id, assigned_to, submitted_at)
WITH RECURSIVE nums AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n + 1 FROM nums WHERE n < 300
)
SELECT
  1 + FLOOR(RAND() * 50),
  1 + FLOOR(RAND() * 14),
  ELT(1 + FLOOR(RAND() * 10), 1, 2, 2, 3, 4, 4, 4, 4, 4, 5),
  IF(RAND() < 0.1, NULL, 1 + FLOOR(RAND() * 30)),
  NOW() - INTERVAL FLOOR(RAND() * 180) DAY - INTERVAL FLOOR(RAND() * 1440) MINUTE
FROM nums;

-- تاريخ الإنجاز للمعاملات المنتهية (مكتملة أو مرفوضة)
-- بين 30% و 180% من المدة المسموحة، فبعض المعاملات بتتأخر عن الـ SLA
UPDATE transactions t
JOIN transaction_types tt ON tt.type_id = t.type_id
SET t.completed_at = LEAST(
      DATE_ADD(t.submitted_at, INTERVAL FLOOR(tt.sla_days * 24 * (0.3 + RAND() * 1.5)) HOUR),
      NOW()
    )
WHERE t.status_id IN (4, 5);

-- ----------------------------------------------------------
-- 7) سجل التتبع (history)
-- ----------------------------------------------------------
-- (أ) كل معاملة بتبدأ بحالة "جديدة"
INSERT INTO transaction_history (transaction_id, from_status_id, to_status_id, changed_by, changed_at, notes)
SELECT transaction_id, NULL, 1, COALESCE(assigned_to, 1), submitted_at, 'تم تقديم المعاملة'
FROM transactions;

-- (ب) كل معاملة تجاوزت "جديدة" بتنتقل إلى "قيد المعالجة"
INSERT INTO transaction_history (transaction_id, from_status_id, to_status_id, changed_by, changed_at, notes)
SELECT transaction_id, 1, 2, COALESCE(assigned_to, 1),
       LEAST(DATE_ADD(submitted_at, INTERVAL 2 HOUR), NOW()),
       'بدء المعالجة'
FROM transactions
WHERE status_id <> 1;

-- (ج) المعاملات "بانتظار مستندات"
INSERT INTO transaction_history (transaction_id, from_status_id, to_status_id, changed_by, changed_at, notes)
SELECT transaction_id, 2, 3, COALESCE(assigned_to, 1),
       LEAST(DATE_ADD(submitted_at, INTERVAL 1 DAY), NOW()),
       'بانتظار مستندات من المواطن'
FROM transactions
WHERE status_id = 3;

-- (د) المعاملات المنتهية (مكتملة أو مرفوضة)
INSERT INTO transaction_history (transaction_id, from_status_id, to_status_id, changed_by, changed_at, notes)
SELECT transaction_id, 2, status_id, COALESCE(assigned_to, 1), completed_at,
       IF(status_id = 4, 'تم إنجاز المعاملة', 'تم رفض المعاملة')
FROM transactions
WHERE status_id IN (4, 5);

-- ----------------------------------------------------------
-- 8) المدفوعات (كل معاملة تجاوزت "جديدة" ولم تُرفض دفعت رسومها)
-- ----------------------------------------------------------
INSERT INTO payments (transaction_id, amount, method, paid_at)
SELECT
  t.transaction_id,
  tt.fee,
  ELT(1 + FLOOR(RAND() * 3), 'cash', 'card', 'online'),
  LEAST(DATE_ADD(t.submitted_at, INTERVAL 1 HOUR), NOW())
FROM transactions t
JOIN transaction_types tt ON tt.type_id = t.type_id
WHERE t.status_id IN (2, 3, 4);

-- ----------------------------------------------------------
-- 9) المستندات (كل معاملة لها مستند، ونصفها لها مستند ثاني)
-- ----------------------------------------------------------
INSERT INTO documents (transaction_id, doc_name, file_path, uploaded_at)
SELECT transaction_id, 'صورة الهوية',
       CONCAT('/uploads/tr_', transaction_id, '/id.pdf'), submitted_at
FROM transactions;

INSERT INTO documents (transaction_id, doc_name, file_path, uploaded_at)
SELECT transaction_id, 'طلب خطي',
       CONCAT('/uploads/tr_', transaction_id, '/request.pdf'), submitted_at
FROM transactions
WHERE transaction_id MOD 2 = 0;

-- ----------------------------------------------------------
-- 10) تحقق: عدد الصفوف بكل جدول (خد screenshot لهالنتيجة للتقرير)
-- ----------------------------------------------------------
SELECT 'departments' AS table_name, COUNT(*) AS rows_count FROM departments
UNION ALL SELECT 'employees',           COUNT(*) FROM employees
UNION ALL SELECT 'citizens',            COUNT(*) FROM citizens
UNION ALL SELECT 'transaction_types',   COUNT(*) FROM transaction_types
UNION ALL SELECT 'statuses',            COUNT(*) FROM statuses
UNION ALL SELECT 'transactions',        COUNT(*) FROM transactions
UNION ALL SELECT 'transaction_history', COUNT(*) FROM transaction_history
UNION ALL SELECT 'payments',            COUNT(*) FROM payments
UNION ALL SELECT 'documents',           COUNT(*) FROM documents;
