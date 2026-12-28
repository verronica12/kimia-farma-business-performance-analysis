-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- STEP   : Final Analytical Table Validation
-- FILE   : 09A. Structural Validation
-- =====================================================

WITH raw_summary AS (
    SELECT
        COUNT(*) AS raw_total_records,

        COUNT(DISTINCT transaction_id)
            AS raw_unique_transactions

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_final_transaction`
),

final_summary AS (
    SELECT
        COUNT(*) AS final_total_records,

        COUNT(DISTINCT transaction_id)
            AS final_unique_transactions,

        COUNTIF(transaction_id IS NULL)
            AS null_transaction_ids,

        COUNT(DISTINCT branch_id)
            AS total_branches,

        COUNT(DISTINCT product_id)
            AS total_products,

        COUNT(DISTINCT provinsi)
            AS total_provinces,

        COUNT(DISTINCT kota)
            AS total_cities,

        MIN(date) AS earliest_date,

        MAX(date) AS latest_date

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_analysis`
),

schema_summary AS (
    SELECT
        COUNT(*) AS total_columns,

        COUNTIF(column_name IN (
            'transaction_id',
            'date',
            'branch_id',
            'branch_name',
            'kota',
            'provinsi',
            'rating_cabang',
            'customer_name',
            'product_id',
            'product_name',
            'actual_price',
            'discount_percentage',
            'persentase_gross_laba',
            'nett_sales',
            'nett_profit',
            'rating_transaksi'
        )) AS mandatory_columns

    FROM
        `kimia-farma-business-analysis.kimia_farma.INFORMATION_SCHEMA.COLUMNS`

    WHERE table_name = 'kf_analysis'
),

id_validation AS (
    SELECT
        COUNTIF(r.transaction_id IS NULL)
            AS unexpected_transaction_ids,

        COUNTIF(f.transaction_id IS NULL)
            AS missing_transaction_ids

    FROM (
        SELECT DISTINCT transaction_id
        FROM
            `kimia-farma-business-analysis.kimia_farma.kf_final_transaction`
        WHERE transaction_id IS NOT NULL
    ) AS r

    FULL OUTER JOIN (
        SELECT DISTINCT transaction_id
        FROM
            `kimia-farma-business-analysis.kimia_farma.kf_analysis`
        WHERE transaction_id IS NOT NULL
    ) AS f

    ON r.transaction_id = f.transaction_id
)

SELECT
    r.raw_total_records,
    r.raw_unique_transactions,

    f.final_total_records,
    f.final_unique_transactions,

    f.final_total_records - r.raw_total_records
        AS row_count_difference,

    f.final_total_records
        - f.null_transaction_ids
        - f.final_unique_transactions
        AS duplicate_transaction_ids,

    f.null_transaction_ids,

    i.missing_transaction_ids,
    i.unexpected_transaction_ids,

    ROUND(
        SAFE_DIVIDE(
            f.final_total_records,
            r.raw_total_records
        ) * 100, 2
    ) AS row_retention_percentage,

    s.total_columns,
    s.mandatory_columns,

    f.total_branches,
    f.total_products,
    f.total_provinces,
    f.total_cities,

    f.earliest_date,
    f.latest_date

FROM raw_summary AS r

CROSS JOIN final_summary AS f
CROSS JOIN schema_summary AS s
CROSS JOIN id_validation AS i;