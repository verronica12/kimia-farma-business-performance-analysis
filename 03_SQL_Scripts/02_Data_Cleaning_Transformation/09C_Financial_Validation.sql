-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- STEP   : Final Analytical Table Validation
-- FILE   : 09C. Financial Validation
-- =====================================================

WITH raw_base AS (
    SELECT
        transaction_id,

        CAST(price AS NUMERIC)
            AS actual_price,

        CAST(discount_percentage AS NUMERIC)
            AS discount_percentage,

        CASE
            WHEN price <= 50000
                THEN NUMERIC '0.10'
            WHEN price <= 100000
                THEN NUMERIC '0.15'
            WHEN price <= 300000
                THEN NUMERIC '0.20'
            WHEN price <= 500000
                THEN NUMERIC '0.25'
            ELSE NUMERIC '0.30'
        END AS gross_profit_rate

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_final_transaction`
),

raw_financial AS (
    SELECT
        *,

        actual_price * (1 - discount_percentage)
            AS expected_nett_sales,

        actual_price *
            (gross_profit_rate - discount_percentage)
            AS expected_nett_profit

    FROM raw_base
),

validation AS (
    SELECT
        f.*,

        r.expected_nett_sales,
        r.expected_nett_profit,

        r.actual_price AS raw_actual_price,

        r.discount_percentage AS raw_discount_percentage,

        r.gross_profit_rate AS expected_gross_profit_rate

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_analysis` AS f

    LEFT JOIN raw_financial AS r
        ON f.transaction_id = r.transaction_id
)

SELECT
    COUNT(*) AS total_transactions,

    -- Financial Totals

    ROUND(SUM(actual_price), 2)
        AS total_gross_sales,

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
    ) AS overall_profit_margin_percentage,

    -- Financial Validation

    COUNTIF(
        actual_price IS DISTINCT FROM raw_actual_price
        OR discount_percentage IS DISTINCT FROM
            raw_discount_percentage
    ) AS raw_financial_mismatches,

    COUNTIF(
        persentase_gross_laba IS DISTINCT FROM
            expected_gross_profit_rate
    ) AS invalid_gross_profit_rates,

    COUNTIF(
        discount_amount IS DISTINCT FROM
            actual_price * discount_percentage
    ) AS invalid_discount_calculations,

    COUNTIF(
        gross_profit IS DISTINCT FROM
            actual_price * persentase_gross_laba
    ) AS invalid_gross_profit_calculations,

    COUNTIF(
        estimated_cogs IS DISTINCT FROM
            actual_price * (1 - persentase_gross_laba)
    ) AS invalid_cogs_calculations,

    COUNTIF(
        nett_sales IS DISTINCT FROM expected_nett_sales
    ) AS invalid_nett_sales_calculations,

    COUNTIF(
        nett_profit IS DISTINCT FROM expected_nett_profit
    ) AS invalid_nett_profit_calculations,

    COUNTIF(
        profit_margin IS DISTINCT FROM
            SAFE_DIVIDE(nett_profit, nett_sales)
    ) AS invalid_profit_margin_calculations,

    COUNTIF(
        actual_price <= 0
        OR discount_percentage NOT BETWEEN 0 AND 1
        OR nett_sales < 0
        OR nett_sales > actual_price
    ) AS invalid_financial_ranges,

    -- Profitability Distribution

    COUNTIF(nett_profit > 0)
        AS positive_profit_transactions,

    COUNTIF(nett_profit = 0)
        AS zero_profit_transactions,

    COUNTIF(nett_profit < 0)
        AS negative_profit_transactions,

    -- Financial Reconciliation

    ROUND(SUM(expected_nett_sales), 2)
        AS expected_total_nett_sales,

    ROUND(SUM(expected_nett_profit), 2)
        AS expected_total_nett_profit,

    ROUND(
        SUM(nett_sales) - SUM(expected_nett_sales),
        2
    ) AS nett_sales_difference,

    ROUND(
        SUM(nett_profit) - SUM(expected_nett_profit),
        2
    ) AS nett_profit_difference

FROM validation;