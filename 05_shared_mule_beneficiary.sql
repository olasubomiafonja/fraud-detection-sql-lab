-- 05 · Shared outbound beneficiary
-- Several suspected mules paying the same account points to the
-- person at the end of the chain. Run after 04.
SELECT
  counterparty                       AS beneficiary,
  counterparty_bank,
  COUNT(DISTINCT customer_id)        AS paying_customers,
  SUM(amount)                        AS total_received_ngn
FROM transactions
WHERE direction = 'out'
GROUP BY counterparty, counterparty_bank
HAVING COUNT(DISTINCT customer_id) >= 2
ORDER BY total_received_ngn DESC;
