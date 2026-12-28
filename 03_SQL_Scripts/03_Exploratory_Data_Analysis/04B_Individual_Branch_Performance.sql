-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- PERIOD : 2020-2023
-- STEP   : Exploratory Data Analysis
-- FILE   : 04B. Individual Branch Performance
-- =====================================================

WITH branch_performance AS (

    SELECT
        branch_id,
        branch_name,
        branch_category,
        kota AS city,
        provinsi AS province,

        -- Operational Performance

        COUNT(DISTINCT transaction_id)
            AS total_transactions,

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

        AVG(discount_percentage) * 100
            AS average_discount_percentage,

        AVG(nett_profit)
            AS average_profit_per_transaction,

        -- Daily Performance

        SAFE_DIVIDE(
            SUM(nett_sales),
            COUNT(DISTINCT date)
        ) AS average_daily_sales,

        SAFE_DIVIDE(
            COUNT(DISTINCT transaction_id),
            COUNT(DISTINCT date)
        ) AS average_daily_transactions,

        -- Profitability

        COUNTIF(nett_profit > 0)
            AS profitable_transactions,

        COUNTIF(nett_profit = 0)
            AS zero_profit_transactions,

        COUNTIF(nett_profit < 0)
            AS loss_transactions,

        SAFE_DIVIDE(
            COUNTIF(nett_profit < 0),
            COUNT(*)
        ) * 100 AS loss_transaction_percentage,

        -- Customer Satisfaction

        MAX(rating_cabang)
            AS branch_rating,

        AVG(rating_transaksi)
            AS average_transaction_rating,

        AVG(rating_gap)
            AS average_rating_gap,

        SAFE_DIVIDE(
            COUNTIF(rating_transaksi < rating_cabang),
            COUNT(*)
        ) * 100 AS below_branch_rating_percentage,

        -- Inventory Coverage

        SAFE_DIVIDE(
            COUNTIF(inventory_record_count IS NOT NULL),
            COUNT(*)
        ) * 100 AS inventory_coverage_percentage

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_analysis`

    GROUP BY
        branch_id,
        branch_name,
        branch_category,
        kota,
        provinsi
),

branch_comparison AS (

    SELECT
        *,

        -- Overall Benchmarks

        AVG(nett_sales) OVER ()
            AS benchmark_branch_sales,

        AVG(total_transactions) OVER ()
            AS benchmark_branch_transactions,

        SAFE_DIVIDE(
            SUM(estimated_nett_profit) OVER (),
            SUM(nett_sales) OVER ()
        ) * 100 AS benchmark_profit_margin,

        -- Category Benchmark

        AVG(nett_sales) OVER (
            PARTITION BY branch_category
        ) AS benchmark_category_sales,

        -- Provincial Benchmark

        AVG(nett_sales) OVER (
            PARTITION BY province
        ) AS benchmark_provincial_sales,

        -- Overall Rankings

        DENSE_RANK() OVER (
            ORDER BY nett_sales DESC
        ) AS sales_rank,

        DENSE_RANK() OVER (
            ORDER BY total_transactions DESC
        ) AS transaction_rank,

        DENSE_RANK() OVER (
            ORDER BY estimated_nett_profit DESC
        ) AS profit_rank,

        DENSE_RANK() OVER (
            ORDER BY profit_margin DESC
        ) AS profitability_rank,

        DENSE_RANK() OVER (
            ORDER BY average_transaction_rating DESC
        ) AS transaction_rating_rank,

        DENSE_RANK() OVER (
            ORDER BY average_rating_gap DESC
        ) AS rating_gap_rank,

        -- Category Ranking

        DENSE_RANK() OVER (
            PARTITION BY branch_category
            ORDER BY nett_sales DESC
        ) AS category_sales_rank,

        -- Provincial Ranking

        DENSE_RANK() OVER (
            PARTITION BY province
            ORDER BY nett_sales DESC
        ) AS provincial_sales_rank

    FROM branch_performance
)

SELECT
    branch_id,
    branch_name,
    branch_category,
    city,
    province,

    total_transactions,
    total_products,
    active_days,

    -- Financial Performance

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

    ROUND(average_discount_percentage, 2)
        AS average_discount_percentage,

    ROUND(average_profit_per_transaction, 2)
        AS average_profit_per_transaction,

    -- Daily Performance

    ROUND(average_daily_sales, 2)
        AS average_daily_sales,

    ROUND(average_daily_transactions, 2)
        AS average_daily_transactions,

    -- Profitability

    profitable_transactions,
    zero_profit_transactions,
    loss_transactions,

    ROUND(loss_transaction_percentage, 2)
        AS loss_transaction_percentage,

    -- Customer Satisfaction

    ROUND(branch_rating, 4)
        AS branch_rating,

    ROUND(average_transaction_rating, 4)
        AS average_transaction_rating,

    ROUND(average_rating_gap, 4)
        AS average_rating_gap,

    ROUND(below_branch_rating_percentage, 2)
        AS below_branch_rating_percentage,

    ROUND(inventory_coverage_percentage, 2)
        AS inventory_coverage_percentage,

    -- Revenue Contribution

    ROUND(
        SAFE_DIVIDE(
            nett_sales,
            SUM(nett_sales) OVER ()
        ) * 100, 4
    ) AS sales_contribution_percentage,

    -- Overall Sales Index

    ROUND(
        SAFE_DIVIDE(
            nett_sales,
            benchmark_branch_sales
        ) * 100, 2
    ) AS branch_sales_index,

    -- Transaction Index

    ROUND(
        SAFE_DIVIDE(
            total_transactions,
            benchmark_branch_transactions
        ) * 100, 2
    ) AS branch_transaction_index,

    -- Category Sales Index

    ROUND(
        SAFE_DIVIDE(
            nett_sales,
            benchmark_category_sales
        ) * 100, 2
    ) AS category_sales_index,

    -- Provincial Sales Index

    ROUND(
        SAFE_DIVIDE(
            nett_sales,
            benchmark_provincial_sales
        ) * 100, 2
    ) AS provincial_sales_index,

    -- Profit Margin Gap

    ROUND(
        profit_margin - benchmark_profit_margin,
        2
    ) AS profit_margin_gap,

    -- Rankings

    sales_rank,
    transaction_rank,
    profit_rank,
    profitability_rank,
    transaction_rating_rank,
    rating_gap_rank,
    category_sales_rank,
    provincial_sales_rank

FROM branch_comparison

ORDER BY
    sales_rank,
    branch_id;