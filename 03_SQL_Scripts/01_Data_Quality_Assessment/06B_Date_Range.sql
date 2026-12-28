-- Data Quality Assessment
-- 06B. Date Range Assessment

SELECT
    EXTRACT(YEAR FROM date) AS transaction_year,
    COUNT(*) AS total_transactions,
    MIN(date) AS earliest_date,
    MAX(date) AS latest_date,
    COUNT(DISTINCT date) AS active_transaction_days,
    COUNTIF(
        date < DATE '2020-01-01'
        OR date > DATE '2023-12-31'
    ) AS invalid_dates
FROM
    `kimia-farma-business-analysis.kimia_farma.kf_final_transaction`
GROUP BY
    transaction_year
ORDER BY
    transaction_year;