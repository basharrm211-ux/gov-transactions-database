

USE gov_transactions;

SELECT
  d.name                    AS department,
  COUNT(t.transaction_id)   AS total_transactions
FROM transactions t
JOIN transaction_types tt ON tt.type_id = t.type_id
JOIN departments d        ON d.department_id = tt.department_id
GROUP BY d.department_id, d.name
ORDER BY total_transactions DESC;

SELECT
  d.name         AS department,
  p.method       AS payment_method,
  COUNT(*)       AS payments_count,
  SUM(p.amount)  AS total_amount
FROM payments p
JOIN transactions t       ON t.transaction_id = p.transaction_id
JOIN transaction_types tt ON tt.type_id = t.type_id
JOIN departments d        ON d.department_id = tt.department_id
GROUP BY d.department_id, d.name, p.method
ORDER BY d.name, total_amount DESC;


SELECT
  tt.name      AS service,
  tt.sla_days,
  COUNT(*)     AS completed_count,
  SUM(TIMESTAMPDIFF(HOUR, t.submitted_at, t.completed_at) > tt.sla_days * 24) AS late_count,
  ROUND(
    100 * SUM(TIMESTAMPDIFF(HOUR, t.submitted_at, t.completed_at) > tt.sla_days * 24) / COUNT(*),
    1
  ) AS late_percent
FROM transactions t
JOIN transaction_types tt ON tt.type_id = t.type_id
WHERE t.status_id = 4         
GROUP BY tt.type_id, tt.name, tt.sla_days
ORDER BY late_percent DESC;


SELECT
  department,
  employee,
  completed_count,
  RANK() OVER (PARTITION BY department ORDER BY completed_count DESC) AS rank_in_dept
FROM (
  SELECT
    d.name       AS department,
    e.full_name  AS employee,
    COUNT(*)     AS completed_count
  FROM transactions t
  JOIN employees e   ON e.employee_id = t.assigned_to
  JOIN departments d ON d.department_id = e.department_id
  WHERE t.status_id = 4
  GROUP BY d.department_id, d.name, e.employee_id, e.full_name
) AS per_employee
ORDER BY department, rank_in_dept;


WITH monthly AS (
  SELECT
    DATE_FORMAT(submitted_at, '%Y-%m') AS month,
    COUNT(*)                           AS total
  FROM transactions
  GROUP BY DATE_FORMAT(submitted_at, '%Y-%m')
)
SELECT
  month,
  total,
  LAG(total) OVER (ORDER BY month)                  AS prev_month,
  total - LAG(total) OVER (ORDER BY month)          AS change_vs_prev,
  SUM(total) OVER (ORDER BY month)                  AS running_total
FROM monthly
ORDER BY month;


WITH RECURSIVE dept_tree AS (
  SELECT
    department_id,
    name,
    parent_id,
    0 AS level,
    CAST(name AS CHAR(500) CHARACTER SET utf8mb4) AS path
  FROM departments
  WHERE parent_id IS NULL

  UNION ALL

  SELECT
    d.department_id,
    d.name,
    d.parent_id,
    dt.level + 1,
    CONCAT(dt.path, ' > ', d.name)
  FROM departments d
  JOIN dept_tree dt ON d.parent_id = dt.department_id
)
SELECT level, path
FROM dept_tree
ORDER BY path;
