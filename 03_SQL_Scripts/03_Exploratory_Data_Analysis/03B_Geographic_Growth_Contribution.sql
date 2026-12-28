-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- PERIOD : 2020-2023
-- STEP   : Exploratory Data Analysis
-- FILE   : 03B. Geographic Growth & Contribution
-- =====================================================

WITH provincial_annual AS (

    SELECT
        provinsi AS province,
        transaction_year AS year,

        -- Operational Performance

        COUNT(DISTINCT branch_id)
            AS total_branches,

        COUNT(DISTINCT transaction_id)
            AS total_transactions,

        COUNT(DISTINCT date)
            AS active_days,

        -- Financial Performance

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
            COUNT(DISTINCT branch_id)
        ) AS sales_per_branch,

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
        provinsi,
        transaction_year
),

annual_contribution AS (

    SELECT
        *,

        -- Annual Revenue Contribution

        SAFE_DIVIDE(
            nett_sales,
            SUM(nett_sales) OVER (
                PARTITION BY year
            )
        ) * 100 AS sales_contribution,

        -- Annual Transaction Contribution

        SAFE_DIVIDE(
            total_transactions,
            SUM(total_transactions) OVER (
                PARTITION BY year
            )
        ) * 100 AS transaction_contribution,

        -- Annual Profit Contribution

        SAFE_DIVIDE(
            estimated_nett_profit,
            SUM(estimated_nett_profit) OVER (
                PARTITION BY year
            )
        ) * 100 AS profit_contribution,

        -- Annual Rankings

        DENSE_RANK() OVER (
            PARTITION BY year
            ORDER BY nett_sales DESC
        ) AS annual_sales_rank,

        DENSE_RANK() OVER (
            PARTITION BY year
            ORDER BY sales_per_branch DESC
        ) AS annual_productivity_rank

    FROM provincial_annual
),

growth_comparison AS (

    SELECT
        *,

        LAG(nett_sales) OVER (
            PARTITION BY province
            ORDER BY year
        ) AS previous_year_sales,

        LAG(total_transactions) OVER (
            PARTITION BY province
            ORDER BY year
        ) AS previous_year_transactions,

        LAG(estimated_nett_profit) OVER (
            PARTITION BY province
            ORDER BY year
        ) AS previous_year_profit,

        LAG(average_daily_sales) OVER (
            PARTITION BY province
            ORDER BY year
        ) AS previous_year_daily_sales,

        LAG(sales_contribution) OVER (
            PARTITION BY province
            ORDER BY year
        ) AS previous_year_contribution,

        FIRST_VALUE(nett_sales) OVER (
            PARTITION BY province
            ORDER BY year
        ) AS baseline_sales_2020

    FROM annual_contribution
),

growth_metrics AS (

    SELECT
        *,

        SAFE_DIVIDE(
            nett_sales - previous_year_sales,
            previous_year_sales
        ) * 100 AS sales_yoy_growth,

        SAFE_DIVIDE(
            total_transactions
                - previous_year_transactions,
            previous_year_transactions
        ) * 100 AS transaction_yoy_growth,

        SAFE_DIVIDE(
            estimated_nett_profit
                - previous_year_profit,
            previous_year_profit
        ) * 100 AS profit_yoy_growth,

        SAFE_DIVIDE(
            average_daily_sales
                - previous_year_daily_sales,
            previous_year_daily_sales
        ) * 100 AS daily_sales_yoy_growth

    FROM growth_comparison
)

SELECT
    province,
    year,

    total_branches,
    total_transactions,
    active_days,

    ROUND(nett_sales, 2)
        AS nett_sales,

    ROUND(estimated_nett_profit, 2)
        AS estimated_nett_profit,

    ROUND(profit_margin, 2)
        AS profit_margin_percentage,

    ROUND(average_transaction_value, 2)
        AS average_transaction_value,

    ROUND(sales_per_branch, 2)
        AS sales_per_branch,

    ROUND(average_daily_sales, 2)
        AS average_daily_sales,

    ROUND(average_transaction_rating, 4)
        AS average_transaction_rating,

    ROUND(average_rating_gap, 4)
        AS average_rating_gap,

    -- Contribution Metrics

    ROUND(sales_contribution, 2)
        AS sales_contribution_percentage,

    ROUND(transaction_contribution, 2)
        AS transaction_contribution_percentage,

    ROUND(profit_contribution, 2)
        AS profit_contribution_percentage,

    -- Year-over-Year Growth

    ROUND(sales_yoy_growth, 2)
        AS sales_yoy_growth,

    ROUND(transaction_yoy_growth, 2)
        AS transaction_yoy_growth,

    ROUND(profit_yoy_growth, 2)
        AS profit_yoy_growth,

    ROUND(daily_sales_yoy_growth, 2)
        AS daily_sales_yoy_growth,

    -- Contribution Change

    ROUND(
        sales_contribution
            - previous_year_contribution,
        2
    ) AS contribution_change_pp,

    -- Cumulative Growth Since 2020

    ROUND(
        SAFE_DIVIDE(
            nett_sales - baseline_sales_2020,
            baseline_sales_2020
        ) * 100, 2
    ) AS cumulative_sales_growth,

    -- Compound Annual Growth Rate

    CASE
        WHEN year > 2020 THEN
            ROUND(
                (
                    POW(
                        SAFE_DIVIDE(
                            nett_sales,
                            baseline_sales_2020
                        ),
                        SAFE_DIVIDE(1.0, year - 2020)
                    ) - 1
                ) * 100, 2
            )
        ELSE NULL
    END AS sales_cagr,

    -- Growth Classification

    CASE
        WHEN sales_yoy_growth IS NULL
            THEN 'Baseline'
        WHEN sales_yoy_growth > 0
            THEN 'Growing'
        WHEN sales_yoy_growth < 0
            THEN 'Declining'
        ELSE 'Stable'
    END AS growth_status,

    annual_sales_rank,
    annual_productivity_rank,

    CASE
        WHEN year > 2020 THEN
            DENSE_RANK() OVER (
                PARTITION BY year
                ORDER BY sales_yoy_growth DESC
            )
        ELSE NULL
    END AS annual_growth_rank

FROM growth_metrics

ORDER BY
    province,
    year;