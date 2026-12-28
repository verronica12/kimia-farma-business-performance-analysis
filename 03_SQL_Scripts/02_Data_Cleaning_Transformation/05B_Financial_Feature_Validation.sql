-- Data Cleaning & Transformation
-- 05B. Financial Feature Engineering Validation

WITH financial_base AS (
    SELECT
        transaction_id,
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
),

financial_final AS (
    SELECT
        *,
        nett_sales - estimated_cogs AS nett_profit
    FROM financial_calculation
)

SELECT
    persentase_gross_laba,

    COUNT(*) AS total_transactions,

    MIN(actual_price) AS min_price,
    MAX(actual_price) AS max_price,

    ROUND(SUM(actual_price), 2)
        AS total_actual_price,

    ROUND(SUM(discount_amount), 2)
        AS total_discount,

    ROUND(SUM(gross_profit), 2)
        AS total_gross_profit,

    ROUND(SUM(estimated_cogs), 2)
        AS total_estimated_cogs,

    ROUND(SUM(nett_sales), 2)
        AS total_nett_sales,

    ROUND(SUM(nett_profit), 2)
        AS total_nett_profit,

    ROUND(
        SAFE_DIVIDE(
            SUM(nett_profit),
            SUM(nett_sales)
        ) * 100, 4
    ) AS profit_margin_percentage,

    COUNTIF(nett_profit < 0)
        AS negative_profit_transactions,

    COUNTIF(nett_profit = 0)
        AS zero_profit_transactions,

    COUNTIF(nett_profit > 0)
        AS positive_profit_transactions,

    COUNTIF(
        nett_sales != actual_price - discount_amount
        OR nett_profit != gross_profit - discount_amount
        OR nett_sales < 0
        OR nett_sales > actual_price
    ) AS invalid_calculations

FROM financial_final

GROUP BY persentase_gross_laba

ORDER BY persentase_gross_laba;