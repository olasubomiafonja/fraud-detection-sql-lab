-- 07 · Returning defaulters
-- A new account whose face matches an EARLIER account that defaulted.
-- This is what face search at onboarding should catch before disbursement.
WITH defaulted_accounts AS (
  SELECT DISTINCT c.customer_id, c.face_id, c.signup_at
  FROM customers c
  JOIN loans l ON l.customer_id = c.customer_id AND l.status = 'defaulted'
)
SELECT n.customer_id                       AS new_customer,
       n.signup_at                         AS new_signup,
       n.face_id,
       COUNT(DISTINCT d.customer_id)       AS earlier_defaulted_accounts,
       (SELECT COALESCE(SUM(amount), 0) FROM loans WHERE customer_id = n.customer_id) AS new_exposure_ngn
FROM customers n
JOIN defaulted_accounts d
  ON d.face_id = n.face_id
 AND d.customer_id <> n.customer_id
 AND d.signup_at < n.signup_at
GROUP BY n.customer_id, n.signup_at, n.face_id
ORDER BY earlier_defaulted_accounts DESC, new_exposure_ngn DESC;
