-- VALIDATION: How many transactions are dated before the user's own signup date (an impossible sequence)?
SELECT COUNT(*) AS txns_before_signup,
       COUNT(DISTINCT t.user_id) AS users_affected
FROM transactions t
JOIN users u ON u.user_id = t.user_id
WHERE t.txn_date < u.signup_date;

-- Q(a): How many users do we have in each county?
SELECT county, COUNT(*) AS users
FROM users
GROUP BY county
ORDER BY users DESC;

-- Q(b): Which acquisition channel brings in the most users, and what share is that?
SELECT acquisition_channel AS channel,
       COUNT(*) AS users,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM users), 1) AS pct_share
FROM users
GROUP BY acquisition_channel
ORDER BY users DESC;

-- Q(c): What are monthly transaction value, count and average transaction size?
SELECT strftime('%Y-%m', txn_date) AS month,
       COUNT(*) AS transactions,
       SUM(amount) AS total_value,
       ROUND(AVG(amount), 0) AS avg_transaction
FROM transactions
GROUP BY month
ORDER BY month;

-- Q(d): Who are the ten highest-value users?
SELECT user_id, COUNT(*) AS transactions, SUM(amount) AS total_value
FROM transactions
GROUP BY user_id
ORDER BY total_value DESC
LIMIT 10;

-- Q(e): How many distinct users were active (transacted) in each month?
SELECT strftime('%Y-%m', txn_date) AS month,
       COUNT(DISTINCT user_id) AS active_users
FROM transactions
GROUP BY month
ORDER BY month;

-- Q(f): Which counties generate the most transaction value, ranked?
SELECT u.county,
       COUNT(DISTINCT u.user_id) AS paying_users,
       SUM(t.amount) AS total_value,
       RANK() OVER (ORDER BY SUM(t.amount) DESC) AS value_rank
FROM transactions t
JOIN users u ON u.user_id = t.user_id
GROUP BY u.county
ORDER BY value_rank;

-- Q(g): How is monthly transaction value changing month over month? (CTE + CASE WHEN + LAG)
WITH monthly AS (
    SELECT strftime('%Y-%m', txn_date) AS month, SUM(amount) AS value
    FROM transactions
    GROUP BY month
)
SELECT month,
       value,
       LAG(value) OVER (ORDER BY month) AS prev_value,
       ROUND(100.0 * (value - LAG(value) OVER (ORDER BY month))
             / LAG(value) OVER (ORDER BY month), 1) AS mom_pct,
       CASE WHEN LAG(value) OVER (ORDER BY month) IS NULL THEN 'First month'
            WHEN value > LAG(value) OVER (ORDER BY month) THEN 'Growth'
            ELSE 'Decline' END AS trend
FROM monthly
ORDER BY month;

-- Q(h): Is signup volume growing or shrinking by channel each month? (CTE + CASE WHEN + LAG)
WITH signups AS (
    SELECT acquisition_channel AS channel,
           strftime('%Y-%m', signup_date) AS month,
           COUNT(*) AS new_users
    FROM users
    GROUP BY channel, month
)
SELECT channel,
       month,
       new_users,
       LAG(new_users) OVER (PARTITION BY channel ORDER BY month) AS prev_month,
       CASE WHEN LAG(new_users) OVER (PARTITION BY channel ORDER BY month) IS NULL THEN 'First month'
            WHEN new_users > LAG(new_users) OVER (PARTITION BY channel ORDER BY month) THEN 'Up'
            WHEN new_users < LAG(new_users) OVER (PARTITION BY channel ORDER BY month) THEN 'Down'
            ELSE 'Flat' END AS trend
FROM signups
ORDER BY channel, month;