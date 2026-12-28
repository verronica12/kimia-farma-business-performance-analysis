-- Data Cleaning & Transformation
-- 06A. Temporal Feature Engineering

SELECT
    transaction_id,
    date,

    EXTRACT(YEAR FROM date)
        AS transaction_year,

    EXTRACT(QUARTER FROM date)
        AS transaction_quarter,

    CONCAT(
        CAST(EXTRACT(YEAR FROM date) AS STRING),
        '-Q',
        CAST(EXTRACT(QUARTER FROM date) AS STRING)
    ) AS year_quarter,

    EXTRACT(MONTH FROM date)
        AS transaction_month,

    FORMAT_DATE('%B', date)
        AS month_name,

    DATE_TRUNC(date, MONTH)
        AS year_month,

    FORMAT_DATE('%A', date)
        AS day_of_week,

    CASE
        WHEN EXTRACT(DAYOFWEEK FROM date) IN (1, 7)
            THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type

FROM
    `kimia-farma-business-analysis.kimia_farma.kf_final_transaction`;