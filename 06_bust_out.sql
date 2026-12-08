-- 06 · Bust-out: good repayment history, then a big jump and default
-- Compare each customer's largest loan with the average of their earlier loans.
WITH ranked AS (
  SELECT l.*,
         ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY disbursed_at DESC) AS rn,
         COUNT(*)     OVER (PARTITION BY customer_id)                            AS n_loans
  FROM loans l
),
history AS (
  SELECT customer_id,
         AVG(amount) AS avg_earlier_amount,
         SUM(CASE WHEN status = 'repaid' THEN 1 ELSE 0 END) AS earlier_repaid
  FROM ranked
  WHERE rn > 1
  GROUP BY customer_id
)
SELECT r.customer_id, r.n_loans, h.earlier_repaid,
       ROUND(h.avg_earlier_amount) AS avg_earlier_ngn,
       r.amount                    AS last_loan_ngn,
       ROUND(r.amount / h.avg_earlier_amount, 1) AS jump_x,
       r.status                    AS last_status
FROM ranked r
JOIN history h USING (customer_id)
WHERE r.rn = 1
  AND h.earlier_repaid >= 3
  AND r.amount >= 3 * h.avg_earlier_amount
ORDER BY jump_x DESC;
