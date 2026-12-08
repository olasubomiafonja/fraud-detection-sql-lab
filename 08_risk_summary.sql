-- 08 · One-line risk summary per customer
-- Combines the signals above into a simple score an analyst can sort by.
-- Weights are illustrative: in practice, set them from reviewed cases.
WITH face_dup   AS (SELECT face_id,        COUNT(*) AS n FROM customers GROUP BY face_id),
     device_dup AS (SELECT device_id,      COUNT(*) AS n FROM customers GROUP BY device_id),
     payout_dup AS (SELECT payout_account, COUNT(*) AS n FROM customers GROUP BY payout_account),
     senders    AS (SELECT customer_id, COUNT(DISTINCT counterparty) AS n
                    FROM transactions WHERE direction = 'in' GROUP BY customer_id)
SELECT c.customer_id,
       (CASE WHEN f.n >= 2 THEN 40 ELSE 0 END)
     + (CASE WHEN d.n >= 3 THEN 25 ELSE 0 END)
     + (CASE WHEN p.n >= 2 THEN 20 ELSE 0 END)
     + (CASE WHEN COALESCE(s.n, 0) >= 8 THEN 30 ELSE 0 END)    AS risk_score,
       f.n AS accounts_on_face, d.n AS accounts_on_device,
       p.n AS accounts_on_payout, COALESCE(s.n, 0) AS inbound_senders
FROM customers c
JOIN face_dup   f ON f.face_id = c.face_id
JOIN device_dup d ON d.device_id = c.device_id
JOIN payout_dup p ON p.payout_account = c.payout_account
LEFT JOIN senders s ON s.customer_id = c.customer_id
WHERE f.n >= 2 OR d.n >= 3 OR p.n >= 2 OR COALESCE(s.n, 0) >= 8
ORDER BY risk_score DESC, c.customer_id;
