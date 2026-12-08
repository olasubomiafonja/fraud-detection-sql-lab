-- 01 · Same face, different identities (loan stacking)
-- One face_id behind several customer accounts is the classic sign of one
-- person borrowing under many identities.
SELECT
  c.face_id,
  COUNT(DISTINCT c.customer_id)                                   AS accounts,
  SUM(CASE WHEN l.status = 'defaulted' THEN 1 ELSE 0 END)         AS defaulted_loans,
  SUM(CASE WHEN l.status = 'defaulted' THEN l.amount ELSE 0 END)  AS defaulted_value_ngn,
  MIN(c.signup_at)                                                AS first_signup,
  MAX(c.signup_at)                                                AS last_signup
FROM customers c
LEFT JOIN loans l ON l.customer_id = c.customer_id
GROUP BY c.face_id
HAVING COUNT(DISTINCT c.customer_id) >= 2
ORDER BY defaulted_value_ngn DESC;
