-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- PERIOD : 2020-2023
-- STEP   : Exploratory Data Analysis
-- FILE   : 02C. Quarterly Performance
-- =====================================================

WITH quarterly_performance AS (
    SELECT
        transaction_year AS year,
        transaction_quarter AS quarter_number,
        year_quarter,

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

        SAFE_DIVIDE(
            COUNT(DISTINCT transaction_id),
            COUNT(DISTINCT date)
        ) AS average_daily_transactions,

        -- Customer Satisfaction

        AVG(rating_transaksi)
            AS average_transaction_rating,

        AVG(rating_gap)
            AS average_rating_gap

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_analysis`

    GROUP BY
        transaction_year,
        transaction_quarter,
        year_quarter
),

quarterly_comparison AS (
    SELECT
        *,

        -- Previous Quarter

        LAG(nett_sales, 1) OVER (
            ORDER BY year, quarter_number
        ) AS previous_quarter_sales,

        LAG(total_transactions, 1) OVER (
            ORDER BY year, quarter_number
        ) AS previous_quarter_transactions,

        LAG(estimated_nett_profit, 1) OVER (
            ORDER BY year, quarter_number
        ) AS previous_quarter_profit,

        LAG(average_daily_sales, 1) OVER (
            ORDER BY year, quarter_number
        ) AS previous_quarter_daily_sales,

        -- Same Quarter in Previous Year

        LAG(nett_sales, 4) OVER (
            ORDER BY year, quarter_number
        ) AS previous_year_quarter_sales,

        -- Revenue Ranking

        DENSE_RANK() OVER (
            ORDER BY nett_sales DESC
        ) AS sales_rank,

        DENSE_RANK() OVER (
            ORDER BY average_daily_sales DESC
        ) AS daily_sales_rank

    FROM quarterly_performance
)

SELECT
    year,
    quarter_number,
    year_quarter,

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

    ROUND(average_daily_transactions, 2)
        AS average_daily_transactions,

    ROUND(average_transaction_rating, 4)
        AS average_transaction_rating,

    ROUND(average_rating_gap, 4)
        AS average_rating_gap,

    -- Quarter-over-Quarter Growth

    ROUND(
        SAFE_DIVIDE(
            nett_sales - previous_quarter_sales,
            previous_quarter_sales
        ) * 100, 2
    ) AS sales_qoq_growth,

    ROUND(
        SAFE_DIVIDE(
            total_transactions
                - previous_quarter_transactions,
            previous_quarter_transactions
        ) * 100, 2
    ) AS transaction_qoq_growth,

    ROUND(
        SAFE_DIVIDE(
            estimated_nett_profit
                - previous_quarter_profit,
            previous_quarter_profit
        ) * 100, 2
    ) AS profit_qoq_growth,

    -- Normalized Growth

    ROUND(
        SAFE_DIVIDE(
            average_daily_sales
                - previous_quarter_daily_sales,
            previous_quarter_daily_sales
        ) * 100, 2
    ) AS daily_sales_qoq_growth,

    -- Quarterly Year-over-Year Growth

    ROUND(
        SAFE_DIVIDE(
            nett_sales
                - previous_year_quarter_sales,
            previous_year_quarter_sales
        ) * 100, 2
    ) AS quarterly_sales_yoy_growth,

    -- Contribution to Annual Revenue

    ROUND(
        SAFE_DIVIDE(
            nett_sales,
            SUM(nett_sales) OVER (
                PARTITION BY year
            )
        ) * 100, 2
    ) AS annual_sales_contribution,

    sales_rank,
    daily_sales_rank

FROM quarterly_comparison

ORDER BY year, quarter_number;