
-- VALIDATION QUERY
-- Business question: How many transactions occurred before users registered?
SELECT
    COUNT(*) AS invalid_transactions,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM transactions), 2
    ) AS percentage_of_transactions,
    COUNT(DISTINCT t.user_id) AS affected_users
FROM transactions t
JOIN users u
    ON t.user_id = u.user_id
WHERE date(t.txn_date) < date(u.signup_date);


-- QUESTION A
-- Business question: What are the ten largest valid transactions?
SELECT
    t.txn_id,
    t.user_id,
    u.county,
    t.product,
    t.txn_date,
    t.amount
FROM transactions t
JOIN users u
    ON t.user_id = u.user_id
WHERE date(t.txn_date) >= date(u.signup_date)
ORDER BY t.amount DESC
LIMIT 10;


-- QUESTION B
-- Business question: What are transaction value, transaction count
-- and average transaction value per county?
SELECT
    u.county,
    ROUND(SUM(t.amount), 2) AS total_transaction_value,
    COUNT(t.txn_id) AS transaction_count,
    ROUND(AVG(t.amount), 2) AS average_transaction_value
FROM transactions t
JOIN users u
    ON t.user_id = u.user_id
WHERE date(t.txn_date) >= date(u.signup_date)
GROUP BY u.county
ORDER BY total_transaction_value DESC;


-- QUESTION C
-- Business question: Which products have more than 200 valid transactions?
SELECT
    t.product,
    COUNT(t.txn_id) AS transaction_count,
    ROUND(SUM(t.amount), 2) AS total_transaction_value
FROM transactions t
JOIN users u
    ON t.user_id = u.user_id
WHERE date(t.txn_date) >= date(u.signup_date)
GROUP BY t.product
HAVING COUNT(t.txn_id) > 200
ORDER BY transaction_count DESC;


-- QUESTION D
-- Business question: How do acquisition channels rank by
-- total transaction value?
SELECT
    u.acquisition_channel,
    COUNT(t.txn_id) AS transaction_count,
    ROUND(SUM(t.amount), 2) AS total_transaction_value,
    RANK() OVER (
        ORDER BY SUM(t.amount) DESC
    ) AS channel_rank
FROM transactions t
JOIN users u
    ON t.user_id = u.user_id
WHERE date(t.txn_date) >= date(u.signup_date)
GROUP BY u.acquisition_channel
ORDER BY channel_rank;


-- QUESTION E
-- Business question: How many transactions fall into Small,
-- Medium and Large transaction-value categories?
-- Small: Below KSh 1,000
-- Medium: KSh 1,000 to below KSh 5,000
-- Large: KSh 5,000 and above
SELECT
    CASE
        WHEN t.amount < 1000 THEN 'Small'
        WHEN t.amount < 5000 THEN 'Medium'
        ELSE 'Large'
    END AS transaction_size,
    COUNT(*) AS transaction_count,
    ROUND(SUM(t.amount), 2) AS total_transaction_value
FROM transactions t
JOIN users u
    ON t.user_id = u.user_id
WHERE date(t.txn_date) >= date(u.signup_date)
GROUP BY transaction_size
ORDER BY
    CASE transaction_size
        WHEN 'Small' THEN 1
        WHEN 'Medium' THEN 2
        WHEN 'Large' THEN 3
    END;


-- QUESTION F
-- Business question: What is the monthly gross transaction value?
SELECT
    strftime('%Y-%m', t.txn_date) AS transaction_month,
    COUNT(t.txn_id) AS transaction_count,
    ROUND(SUM(t.amount), 2) AS monthly_transaction_value
FROM transactions t
JOIN users u
    ON t.user_id = u.user_id
WHERE date(t.txn_date) >= date(u.signup_date)
GROUP BY strftime('%Y-%m', t.txn_date)
ORDER BY transaction_month;


-- QUESTION G
-- Business question: How does monthly transaction value change
-- compared with the previous month?
-- Uses a CTE, CASE WHEN and LAG.
WITH monthly_revenue AS (
    SELECT
        strftime('%Y-%m', t.txn_date) AS transaction_month,
        SUM(t.amount) AS monthly_value
    FROM transactions t
    JOIN users u
        ON t.user_id = u.user_id
    WHERE date(t.txn_date) >= date(u.signup_date)
    GROUP BY strftime('%Y-%m', t.txn_date)
),
monthly_comparison AS (
    SELECT
        transaction_month,
        monthly_value,
        LAG(monthly_value) OVER (
            ORDER BY transaction_month
        ) AS previous_month_value
    FROM monthly_revenue
)
SELECT
    transaction_month,
    ROUND(monthly_value, 2) AS current_month_value,
    ROUND(previous_month_value, 2) AS previous_month_value,
    ROUND(monthly_value - previous_month_value, 2) AS value_change,
    CASE
        WHEN previous_month_value IS NULL THEN 'No previous month'
        WHEN monthly_value > previous_month_value THEN 'Increase'
        WHEN monthly_value < previous_month_value THEN 'Decrease'
        ELSE 'No change'
    END AS growth_status
FROM monthly_comparison
ORDER BY transaction_month;


-- QUESTION H
-- Business question: How does monthly active-user activity
-- change compared with the previous month?
-- Uses a CTE, CASE WHEN and LAG.
WITH monthly_active_users AS (
    SELECT
        strftime('%Y-%m', t.txn_date) AS activity_month,
        COUNT(DISTINCT t.user_id) AS active_users
    FROM transactions t
    JOIN users u
        ON t.user_id = u.user_id
    WHERE date(t.txn_date) >= date(u.signup_date)
    GROUP BY strftime('%Y-%m', t.txn_date)
),
user_comparison AS (
    SELECT
        activity_month,
        active_users,
        LAG(active_users) OVER (
            ORDER BY activity_month
        ) AS previous_month_users
    FROM monthly_active_users
)
SELECT
    activity_month,
    active_users,
    previous_month_users,
    active_users - previous_month_users AS user_change,
    CASE
        WHEN previous_month_users IS NULL THEN 'No previous month'
        WHEN active_users > previous_month_users THEN 'Growth'
        WHEN active_users < previous_month_users THEN 'Decline'
        ELSE 'Stable'
    END AS activity_status
FROM user_comparison
ORDER BY activity_month;
