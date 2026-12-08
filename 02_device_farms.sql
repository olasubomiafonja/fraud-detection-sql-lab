-- 02 · Device farms: one device, many accounts
-- Genuine customers rarely share a phone with five strangers.
SELECT
  c.device_id,
  COUNT(DISTINCT c.customer_id)                                   AS accounts,
  COUNT(DISTINCT c.face_id)                                       AS distinct_faces,
  SUM(CASE WHEN l.status = 'defaulted' THEN 1 ELSE 0 END)         AS defaulted_loans,
  ROUND((JULIANDAY(MAX(c.signup_at)) - JULIANDAY(MIN(c.signup_at))) * 24, 1) AS signup_window_hours
FROM customers c
LEFT JOIN loans l ON l.customer_id = c.customer_id
GROUP BY c.device_id
HAVING COUNT(DISTINCT c.customer_id) >= 3
ORDER BY accounts DESC;
