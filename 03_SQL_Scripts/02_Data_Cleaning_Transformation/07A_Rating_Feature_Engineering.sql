-- Data Cleaning & Transformation
-- 07A. Rating Feature Engineering

WITH rating_base AS (
    SELECT
        t.transaction_id,
        t.branch_id,
        b.branch_name,
        b.provinsi,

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
)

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

FROM rating_base;