-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- PERIOD : 2020-2023
-- STEP   : Exploratory Data Analysis
-- FILE   : 03A. Provincial Performance
-- =====================================================

WITH provincial_performance AS (

    SELECT
        provinsi AS province,

        -- Business Coverage

        COUNT(DISTINCT branch_id)
            AS total_branches,

        COUNT(DISTINCT kota)
            AS total_cities,

        COUNT(DISTINCT product_id)
            AS total_products,

        COUNT(DISTINCT transaction_id)
            AS total_transactions,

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

        -- Branch Productivity

        SAFE_DIVIDE(
            SUM(nett_sales),
            COUNT(DISTINCT branch_id)
        ) AS sales_per_branch,

        SAFE_DIVIDE(
            COUNT(DISTINCT transaction_id),
            COUNT(DISTINCT branch_id)
        ) AS transactions_per_branch,

        SAFE_DIVIDE(
            SUM(nett_profit),
            COUNT(DISTINCT branch_id)
        ) AS profit_per_branch,

        -- Daily Performance

        SAFE_DIVIDE(
            SUM(nett_sales),
            COUNT(DISTINCT date)
        ) AS average_daily_sales,

        -- Customer Satisfaction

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

    GROUP BY provinsi
),

provincial_comparison AS (

    SELECT
        *,

        -- Rankings

        DENSE_RANK() OVER (
            ORDER BY total_transactions DESC
        ) AS transaction_rank,

        DENSE_RANK() OVER (
            ORDER BY nett_sales DESC
        ) AS sales_rank,

        DENSE_RANK() OVER (
            ORDER BY estimated_nett_profit DESC
        ) AS profit_rank,

        DENSE_RANK() OVER (
            ORDER BY sales_per_branch DESC
        ) AS branch_productivity_rank,

        -- Overall Benchmarks

        SAFE_DIVIDE(
            SUM(nett_sales) OVER (),
            SUM(total_branches) OVER ()
        ) AS benchmark_sales_per_branch,

        SAFE_DIVIDE(
            SUM(estimated_nett_profit) OVER (),
            SUM(nett_sales) OVER ()
        ) * 100 AS benchmark_profit_margin

    FROM provincial_performance
)

SELECT
    province,

    total_branches,
    total_cities,
    total_products,
    total_transactions,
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

    ROUND(average_discount_percentage, 2)
        AS average_discount_percentage,

    ROUND(sales_per_branch, 2)
        AS sales_per_branch,

    ROUND(transactions_per_branch, 2)
        AS transactions_per_branch,

    ROUND(profit_per_branch, 2)
        AS profit_per_branch,

    ROUND(average_daily_sales, 2)
        AS average_daily_sales,

    ROUND(average_transaction_rating, 4)
        AS average_transaction_rating,

    ROUND(average_rating_gap, 4)
        AS average_rating_gap,

    ROUND(below_branch_rating_percentage, 2)
        AS below_branch_rating_percentage,

    ROUND(inventory_coverage_percentage, 2)
        AS inventory_coverage_percentage,

    -- Contribution Analysis

    ROUND(
        SAFE_DIVIDE(
            total_transactions,
            SUM(total_transactions) OVER ()
        ) * 100, 2
    ) AS transaction_contribution_percentage,

    ROUND(
        SAFE_DIVIDE(
            nett_sales,
            SUM(nett_sales) OVER ()
        ) * 100, 2
    ) AS sales_contribution_percentage,

    ROUND(
        SAFE_DIVIDE(
            estimated_nett_profit,
            SUM(estimated_nett_profit) OVER ()
        ) * 100, 2
    ) AS profit_contribution_percentage,

    -- Productivity Index

    ROUND(
        SAFE_DIVIDE(
            sales_per_branch,
            benchmark_sales_per_branch
        ) * 100, 2
    ) AS branch_productivity_index,

    ROUND(
        profit_margin - benchmark_profit_margin,
        2
    ) AS profit_margin_gap,

    -- Rankings

    transaction_rank,
    sales_rank,
    profit_rank,
    branch_productivity_rank

FROM provincial_comparison

ORDER BY sales_rank, province;