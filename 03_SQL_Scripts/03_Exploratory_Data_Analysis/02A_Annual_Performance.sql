-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- PERIOD : 2020-2023
-- STEP   : Exploratory Data Analysis
-- FILE   : 02A. Annual Performance & YoY Growth
-- =====================================================

WITH annual_performance AS (
    SELECT
        transaction_year AS year,

        -- Business Coverage

        COUNT(DISTINCT transaction_id)
            AS total_transactions,

        COUNT(DISTINCT branch_id)
            AS total_branches,

        COUNT(DISTINCT product_id)
            AS total_products,

        COUNT(DISTINCT date)
            AS active_days,

        -- Financial Performance

        SUM(actual_price)
            AS gross_sales,

        SUM(discount_amount)
            AS total_discount,

        SUM(nett_sales)
            AS nett_sales,

        SUM(nett_profit)
            AS estimated_nett_profit,

        SAFE_DIVIDE(
            SUM(nett_profit),
            SUM(nett_sales)
        ) * 100 AS profit_margin,

        AVG(nett_sales)
            AS average_transaction_value,

        SAFE_DIVIDE(
            SUM(nett_sales),
            COUNT(DISTINCT date)
        ) AS average_daily_sales,

        -- Customer Satisfaction

        AVG(rating_transaksi)
            AS average_transaction_rating,

        AVG(rating_gap)
            AS average_rating_gap

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_analysis`

    GROUP BY transaction_year
),

annual_comparison AS (
    SELECT
        *,

        LAG(total_transactions) OVER (
            ORDER BY year
        ) AS previous_year_transactions,

        LAG(nett_sales) OVER (
            ORDER BY year
        ) AS previous_year_sales,

        LAG(estimated_nett_profit) OVER (
            ORDER BY year
        ) AS previous_year_profit,

        LAG(profit_margin) OVER (
            ORDER BY year
        ) AS previous_year_margin,

        LAG(average_transaction_value) OVER (
            ORDER BY year
        ) AS previous_year_atv

    FROM annual_performance
)

SELECT
    year,

    total_transactions,
    total_branches,
    total_products,
    active_days,

    ROUND(gross_sales, 2)
        AS gross_sales,

    ROUND(total_discount, 2)
        AS total_discount,

    ROUND(nett_sales, 2)
        AS nett_sales,

    ROUND(estimated_nett_profit, 2)
        AS estimated_nett_profit,

    ROUND(profit_margin, 2)
        AS profit_margin_percentage,

    ROUND(average_transaction_value, 2)
        AS average_transaction_value,

    ROUND(average_daily_sales, 2)
        AS average_daily_sales,

    ROUND(average_transaction_rating, 4)
        AS average_transaction_rating,

    ROUND(average_rating_gap, 4)
        AS average_rating_gap,

    -- Year-over-Year Growth

    ROUND(
        SAFE_DIVIDE(
            total_transactions
                - previous_year_transactions,
            previous_year_transactions
        ) * 100, 2
    ) AS transaction_yoy_growth,

    ROUND(
        SAFE_DIVIDE(
            nett_sales - previous_year_sales,
            previous_year_sales
        ) * 100, 2
    ) AS sales_yoy_growth,

    ROUND(
        SAFE_DIVIDE(
            estimated_nett_profit
                - previous_year_profit,
            previous_year_profit
        ) * 100, 2
    ) AS profit_yoy_growth,

    ROUND(
        profit_margin - previous_year_margin,
        2
    ) AS margin_change_percentage_points,

    ROUND(
        SAFE_DIVIDE(
            average_transaction_value
                - previous_year_atv,
            previous_year_atv
        ) * 100, 2
    ) AS atv_yoy_growth,

    -- Contribution to Total Sales

    ROUND(
        SAFE_DIVIDE(
            nett_sales,
            SUM(nett_sales) OVER ()
        ) * 100, 2
    ) AS sales_contribution_percentage

FROM annual_comparison

ORDER BY year;