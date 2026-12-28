-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- PERIOD : 2020-2023
-- STEP   : Exploratory Data Analysis
-- FILE   : 02D. Seasonality & Day Pattern
-- =====================================================

WITH pattern_base AS (

    SELECT
        p.analysis_type,
        p.period_name,
        p.period_order,

        date,
        transaction_id,
        nett_sales,
        nett_profit,
        discount_percentage,
        rating_transaksi,
        rating_gap

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_analysis`

    CROSS JOIN UNNEST([

        STRUCT(
            'Monthly Pattern' AS analysis_type,
            month_name AS period_name,
            transaction_month AS period_order
        ),

        STRUCT(
            'Day of Week',
            day_of_week,
            MOD(EXTRACT(DAYOFWEEK FROM date) + 5, 7) + 1
        ),

        STRUCT(
            'Day Type',
            day_type,
            CASE
                WHEN day_type = 'Weekday' THEN 1
                ELSE 2
            END
        )

    ]) AS p
),

pattern_summary AS (

    SELECT
        analysis_type,
        period_name,
        period_order,

        -- Operational Performance

        COUNT(DISTINCT date)
            AS active_days,

        COUNT(DISTINCT transaction_id)
            AS total_transactions,

        -- Financial Performance

        SUM(nett_sales)
            AS total_nett_sales,

        SUM(nett_profit)
            AS total_estimated_nett_profit,

        SAFE_DIVIDE(
            SUM(nett_profit),
            SUM(nett_sales)
        ) * 100 AS profit_margin,

        AVG(nett_sales)
            AS average_transaction_value,

        AVG(discount_percentage) * 100
            AS average_discount_percentage,

        -- Calendar-Adjusted Performance

        SAFE_DIVIDE(
            SUM(nett_sales),
            COUNT(DISTINCT date)
        ) AS average_daily_sales,

        SAFE_DIVIDE(
            COUNT(DISTINCT transaction_id),
            COUNT(DISTINCT date)
        ) AS average_daily_transactions,

        SAFE_DIVIDE(
            SUM(nett_profit),
            COUNT(DISTINCT date)
        ) AS average_daily_profit,

        -- Customer Satisfaction

        AVG(rating_transaksi)
            AS average_transaction_rating,

        AVG(rating_gap)
            AS average_rating_gap

    FROM pattern_base

    GROUP BY
        analysis_type,
        period_name,
        period_order
),

pattern_comparison AS (

    SELECT
        *,

        -- Overall Daily Sales Benchmark

        SAFE_DIVIDE(
            SUM(total_nett_sales) OVER (
                PARTITION BY analysis_type
            ),
            SUM(active_days) OVER (
                PARTITION BY analysis_type
            )
        ) AS benchmark_daily_sales,

        -- Ranking by Total Revenue

        DENSE_RANK() OVER (
            PARTITION BY analysis_type
            ORDER BY total_nett_sales DESC
        ) AS total_sales_rank,

        -- Ranking by Daily Revenue

        DENSE_RANK() OVER (
            PARTITION BY analysis_type
            ORDER BY average_daily_sales DESC
        ) AS daily_sales_rank

    FROM pattern_summary
)

SELECT
    analysis_type,
    period_name,
    period_order,

    active_days,
    total_transactions,

    ROUND(total_nett_sales, 2)
        AS total_nett_sales,

    ROUND(total_estimated_nett_profit, 2)
        AS total_estimated_nett_profit,

    ROUND(profit_margin, 2)
        AS profit_margin_percentage,

    ROUND(average_transaction_value, 2)
        AS average_transaction_value,

    ROUND(average_discount_percentage, 2)
        AS average_discount_percentage,

    ROUND(average_daily_sales, 2)
        AS average_daily_sales,

    ROUND(average_daily_transactions, 2)
        AS average_daily_transactions,

    ROUND(average_daily_profit, 2)
        AS average_daily_profit,

    ROUND(average_transaction_rating, 4)
        AS average_transaction_rating,

    ROUND(average_rating_gap, 4)
        AS average_rating_gap,

    ROUND(benchmark_daily_sales, 2)
        AS benchmark_daily_sales,

    -- Sales Contribution

    ROUND(
        SAFE_DIVIDE(
            total_nett_sales,
            SUM(total_nett_sales) OVER (
                PARTITION BY analysis_type
            )
        ) * 100, 2
    ) AS sales_contribution_percentage,

    -- Calendar-Adjusted Performance Index

    ROUND(
        SAFE_DIVIDE(
            average_daily_sales,
            benchmark_daily_sales
        ) * 100, 2
    ) AS daily_sales_index,

    total_sales_rank,
    daily_sales_rank

FROM pattern_comparison

ORDER BY
    CASE analysis_type
        WHEN 'Monthly Pattern' THEN 1
        WHEN 'Day of Week' THEN 2
        WHEN 'Day Type' THEN 3
    END,
    period_order;