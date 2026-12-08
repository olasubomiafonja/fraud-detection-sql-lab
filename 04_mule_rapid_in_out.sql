-- 04 · Mule accounts: many senders in, money out within the hour
-- For each customer, find days where 5+ distinct senders paid in
-- and most of the money left within 60 minutes of the last inflow.
WITH daily_in AS (
  SELECT customer_id, DATE(txn_at) AS day,
         COUNT(DISTINCT counterparty) AS senders,
         SUM(amount)                  AS total_in,
         MAX(txn_at)                  AS last_in
  FROM transactions
  WHERE direction = 'in'
  GROUP BY customer_id, DATE(txn_at)
),
fast_out AS (
  SELECT d.customer_id, d.day, SUM(t.amount) AS out_within_60m
  FROM daily_in d
  JOIN transactions t
    ON t.customer_id = d.customer_id
   AND t.direction = 'out'
   AND t.txn_at BETWEEN d.last_in AND DATETIME(d.last_in, '+60 minutes')
  GROUP BY d.customer_id, d.day
)
SELECT d.customer_id, d.day, d.senders, d.total_in,
       f.out_within_60m,
       ROUND(100.0 * f.out_within_60m / d.total_in, 0) AS pct_moved_out
FROM daily_in d
JOIN fast_out f USING (customer_id, day)
WHERE d.senders >= 5
  AND f.out_within_60m >= 0.8 * d.total_in
ORDER BY d.total_in DESC;
