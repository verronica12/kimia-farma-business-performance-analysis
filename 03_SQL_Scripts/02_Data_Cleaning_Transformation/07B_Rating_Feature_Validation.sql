-- Data Cleaning & Transformation
-- 07B. Rating Feature Validation

WITH rating_base AS (
    SELECT
        t.transaction_id,
        t.branch_id,

        CAST(b.rating AS NUMERIC)
            AS rating_cabang,

        CAST(t.rating AS NUMERIC)
            AS rating_transaksi

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_final_transaction` AS t

    LEFT JOIN
        `kimia-farma-business-analysis.kimia_farma.kf_kantor_cabang` AS b
    ON
        t.branch_id = b.branch_id
),

rating_features AS (
    SELECT
        *,

        rating_cabang - rating_transaksi
            AS rating_gap,

        ABS(rating_cabang - rating_transaksi)
            AS rating_gap_absolute,

        CASE
            WHEN rating_transaksi < rating_cabang
                THEN 'Below Branch Rating'

            WHEN rating_transaksi = rating_cabang
                THEN 'Equal to Branch Rating'

            WHEN rating_transaksi > rating_cabang
                THEN 'Above Branch Rating'

            ELSE 'Unknown'
        END AS rating_status

    FROM rating_base
)

SELECT
    rating_status,

    COUNT(*) AS total_transactions,

    COUNT(DISTINCT branch_id)
        AS total_branches,

    ROUND(AVG(rating_cabang), 4)
        AS avg_branch_rating,

    ROUND(AVG(rating_transaksi), 4)
        AS avg_transaction_rating,

    ROUND(AVG(rating_gap), 4)
        AS avg_rating_gap,

    MIN(rating_gap) AS min_rating_gap,

    MAX(rating_gap) AS max_rating_gap,

    ROUND(AVG(rating_gap_absolute), 4)
        AS avg_absolute_rating_gap,

    COUNTIF(
        rating_cabang IS NULL
        OR rating_transaksi IS NULL
        OR rating_cabang NOT BETWEEN 0 AND 5
        OR rating_transaksi NOT BETWEEN 0 AND 5
        OR rating_gap NOT BETWEEN -5 AND 5
        OR rating_status = 'Unknown'
    ) AS invalid_rating_records

FROM rating_features

GROUP BY rating_status

ORDER BY rating_status;