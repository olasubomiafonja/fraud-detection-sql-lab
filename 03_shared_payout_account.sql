-- 03 · Shared payout account across "different" customers
-- If several borrowers send their loans to the same bank account,
-- someone is collecting.
SELECT
  c.payout_account,
  COUNT(DISTINCT c.customer_id)                                   AS customers,
  COUNT(l.loan_id)                                                AS loans,
  SUM(l.amount)                                                   AS disbursed_ngn,
  ROUND(100.0 * SUM(CASE WHEN l.status = 'defaulted' THEN 1 ELSE 0 END) / COUNT(l.loan_id), 0) AS default_rate_pct
FROM customers c
JOIN loans l ON l.customer_id = c.customer_id
GROUP BY c.payout_account
HAVING COUNT(DISTINCT c.customer_id) >= 2
ORDER BY customers DESC;
