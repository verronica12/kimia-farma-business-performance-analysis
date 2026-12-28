-- Data Cleaning & Transformation
-- 06B. Temporal Feature Validation

WITH temporal_data AS (
    SELECT
        transaction_id,
        date,

        EXTRACT(YEAR FROM date)
            AS transaction_year,

        EXTRACT(QUARTER FROM date)
            AS transaction_quarter,

        EXTRACT(MONTH FROM date)
            AS transaction_month,

        DATE_TRUNC(date, MONTH)
            AS year_month,

        CASE
            WHEN EXTRACT(DAYOFWEEK FROM date) IN (1, 7)
                THEN 'Weekend'
            ELSE 'Weekday'
        END AS day_type

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_final_transaction`
)

SELECT
    transaction_year,

    COUNT(*) AS total_transactions,

    COUNT(DISTINCT transaction_quarter)
        AS total_quarters,

    COUNT(DISTINCT transaction_month)
        AS total_months,

    COUNT(DISTINCT date)
        AS active_days,

    MIN(date) AS earliest_date,

    MAX(date) AS latest_date,

    COUNTIF(day_type = 'Weekday')
        AS weekday_transactions,

    COUNTIF(day_type = 'Weekend')
        AS weekend_transactions,

    COUNTIF(
        date IS NULL
        OR transaction_year NOT BETWEEN 2020 AND 2023
        OR transaction_quarter NOT BETWEEN 1 AND 4
        OR transaction_month NOT BETWEEN 1 AND 12
    ) AS invalid_temporal_records

FROM temporal_data

GROUP BY transaction_year

ORDER BY transaction_year;