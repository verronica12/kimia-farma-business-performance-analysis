-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- PERIOD : 2020-2023
-- STEP   : Exploratory Data Analysis
-- FILE   : 02B. Monthly Performance
-- =====================================================

WITH monthly_performance AS (
    SELECT
        year_month,
        transaction_year AS year,
        transaction_month AS month_number,
        month_name,

        -- Operational Performance

        COUNT(DISTINCT transaction_id)
            AS total_transactions,

        COUNT(DISTINCT branch_id)
            AS total_branches,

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

    GROUP BY
        year_month,
        transaction_year,
        transaction_month,
        month_name
),

monthly_comparison AS (
    SELECT
        *,

        -- Previous Month

        LAG(nett_sales, 1) OVER (
            ORDER BY year_month
        ) AS previous_month_sales,

        LAG(total_transactions, 1) OVER (
            ORDER BY year_month
        ) AS previous_month_transactions,

        LAG(estimated_nett_profit, 1) OVER (
            ORDER BY year_month
        ) AS previous_month_profit,

        -- Same Month in Previous Year

        LAG(nett_sales, 12) OVER (
            ORDER BY year_month
        ) AS previous_year_month_sales,

        -- Rolling Average

        AVG(nett_sales) OVER (
            ORDER BY year_month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ) AS rolling_3month_sales,

        -- Monthly Revenue Ranking

        DENSE_RANK() OVER (
            ORDER BY nett_sales DESC
        ) AS sales_rank

    FROM monthly_performance
)

SELECT
    year_month,
    year,
    month_number,
    month_name,

    total_transactions,
    total_branches,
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

    -- Month-over-Month Growth

    ROUND(
        SAFE_DIVIDE(
            nett_sales - previous_month_sales,
            previous_month_sales
        ) * 100, 2
    ) AS sales_mom_growth,

    ROUND(
        SAFE_DIVIDE(
            total_transactions
                - previous_month_transactions,
            previous_month_transactions
        ) * 100, 2
    ) AS transaction_mom_growth,

    ROUND(
        SAFE_DIVIDE(
            estimated_nett_profit
                - previous_month_profit,
            previous_month_profit
        ) * 100, 2
    ) AS profit_mom_growth,

    -- Monthly Year-over-Year Growth

    ROUND(
        SAFE_DIVIDE(
            nett_sales - previous_year_month_sales,
            previous_year_month_sales
        ) * 100, 2
    ) AS monthly_sales_yoy_growth,

    -- Rolling Average

    CASE
        WHEN year_month >= DATE '2020-03-01'
            THEN ROUND(rolling_3month_sales, 2)
        ELSE NULL
    END AS rolling_3month_sales,

    sales_rank

FROM monthly_comparison

ORDER BY year_month;