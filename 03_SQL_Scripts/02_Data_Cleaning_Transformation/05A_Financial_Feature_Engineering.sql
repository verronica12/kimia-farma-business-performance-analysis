-- Data Cleaning & Transformation
-- 05A. Financial Feature Engineering

WITH financial_base AS (
    SELECT
        transaction_id,
        product_id,
        CAST(price AS NUMERIC) AS actual_price,
        CAST(discount_percentage AS NUMERIC)
            AS discount_percentage,

        CASE
            WHEN price <= 50000 THEN NUMERIC '0.10'
            WHEN price <= 100000 THEN NUMERIC '0.15'
            WHEN price <= 300000 THEN NUMERIC '0.20'
            WHEN price <= 500000 THEN NUMERIC '0.25'
            ELSE NUMERIC '0.30'
        END AS persentase_gross_laba

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_final_transaction`
),

financial_calculation AS (
    SELECT
        *,

        actual_price * discount_percentage
            AS discount_amount,

        actual_price * persentase_gross_laba
            AS gross_profit,

        actual_price * (1 - persentase_gross_laba)
            AS estimated_cogs,

        actual_price * (1 - discount_percentage)
            AS nett_sales

    FROM financial_base
)

SELECT
    *,

    nett_sales - estimated_cogs
        AS nett_profit,

    SAFE_DIVIDE(
        nett_sales - estimated_cogs,
        nett_sales
    ) AS profit_margin

FROM financial_calculation;