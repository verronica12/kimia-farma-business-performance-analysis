-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- PERIOD : 2020-2023
-- STEP   : Exploratory Data Analysis
-- FILE   : 05B. Individual Product Performance
-- =====================================================

WITH product_performance AS (

    SELECT
        product_id,
        product_name,
        product_category,

        -- Business Coverage

        COUNT(DISTINCT branch_id)
            AS total_branches,

        COUNT(DISTINCT provinsi)
            AS total_provinces,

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

        AVG(actual_price)
            AS average_product_price,

        AVG(nett_sales)
            AS average_transaction_value,

        AVG(discount_percentage) * 100
            AS average_discount_percentage,

        AVG(nett_profit)
            AS average_profit_per_transaction,

        -- Product Productivity

        SAFE_DIVIDE(
            SUM(nett_sales),
            COUNT(DISTINCT branch_id)
        ) AS sales_per_branch,

        SAFE_DIVIDE(
            COUNT(DISTINCT transaction_id),
            COUNT(DISTINCT branch_id)
        ) AS transactions_per_branch,

        SAFE_DIVIDE(
            SUM(nett_sales),
            COUNT(DISTINCT date)
        ) AS average_daily_sales,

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

        AVG(rating_transaksi)
            AS average_transaction_rating,

        AVG(rating_gap)
            AS average_rating_gap,

        -- Inventory Coverage

        SAFE_DIVIDE(
            COUNTIF(inventory_record_count IS NOT NULL),
            COUNT(*)
        ) * 100 AS inventory_coverage_percentage

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_analysis`

    GROUP BY
        product_id,
        product_name,
        product_category
),

product_comparison AS (

    SELECT
        *,

        -- Overall Benchmarks

        AVG(nett_sales) OVER ()
            AS benchmark_product_sales,

        AVG(total_transactions) OVER ()
            AS benchmark_product_transactions,

        SAFE_DIVIDE(
            SUM(estimated_nett_profit) OVER (),
            SUM(nett_sales) OVER ()
        ) * 100 AS benchmark_profit_margin,

        -- Category Benchmarks

        AVG(nett_sales) OVER (
            PARTITION BY product_category
        ) AS benchmark_category_sales,

        SAFE_DIVIDE(
            SUM(estimated_nett_profit) OVER (
                PARTITION BY product_category
            ),
            SUM(nett_sales) OVER (
                PARTITION BY product_category
            )
        ) * 100 AS benchmark_category_margin,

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
            ORDER BY loss_transaction_percentage DESC
        ) AS loss_rate_rank,

        -- Category Rankings

        DENSE_RANK() OVER (
            PARTITION BY product_category
            ORDER BY nett_sales DESC
        ) AS category_sales_rank,

        DENSE_RANK() OVER (
            PARTITION BY product_category
            ORDER BY estimated_nett_profit DESC
        ) AS category_profit_rank

    FROM product_performance
)

SELECT
    product_id,
    product_name,
    product_category,

    -- Business Coverage

    total_branches,
    total_provinces,
    total_transactions,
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

    ROUND(average_product_price, 2)
        AS average_product_price,

    ROUND(average_transaction_value, 2)
        AS average_transaction_value,

    ROUND(average_discount_percentage, 2)
        AS average_discount_percentage,

    ROUND(average_profit_per_transaction, 2)
        AS average_profit_per_transaction,

    -- Product Productivity

    ROUND(sales_per_branch, 2)
        AS sales_per_branch,

    ROUND(transactions_per_branch, 2)
        AS transactions_per_branch,

    ROUND(average_daily_sales, 2)
        AS average_daily_sales,

    -- Profitability

    profitable_transactions,
    zero_profit_transactions,
    loss_transactions,

    ROUND(loss_transaction_percentage, 2)
        AS loss_transaction_percentage,

    -- Customer Satisfaction

    ROUND(average_transaction_rating, 4)
        AS average_transaction_rating,

    ROUND(average_rating_gap, 4)
        AS average_rating_gap,

    ROUND(inventory_coverage_percentage, 2)
        AS inventory_coverage_percentage,

    -- Overall Revenue Contribution

    ROUND(
        SAFE_DIVIDE(
            nett_sales,
            SUM(nett_sales) OVER ()
        ) * 100, 4
    ) AS sales_contribution_percentage,

    -- Overall Profit Contribution

    ROUND(
        SAFE_DIVIDE(
            estimated_nett_profit,
            SUM(estimated_nett_profit) OVER ()
        ) * 100, 4
    ) AS profit_contribution_percentage,

    -- Category Revenue Contribution

    ROUND(
        SAFE_DIVIDE(
            nett_sales,
            SUM(nett_sales) OVER (
                PARTITION BY product_category
            )
        ) * 100, 4
    ) AS category_sales_contribution,

    -- Overall Product Sales Index

    ROUND(
        SAFE_DIVIDE(
            nett_sales,
            benchmark_product_sales
        ) * 100, 2
    ) AS product_sales_index,

    -- Product Transaction Index

    ROUND(
        SAFE_DIVIDE(
            total_transactions,
            benchmark_product_transactions
        ) * 100, 2
    ) AS product_transaction_index,

    -- Category Sales Index

    ROUND(
        SAFE_DIVIDE(
            nett_sales,
            benchmark_category_sales
        ) * 100, 2
    ) AS category_sales_index,

    -- Overall Profit Margin Gap

    ROUND(
        profit_margin - benchmark_profit_margin,
        2
    ) AS profit_margin_gap,

    -- Category Profit Margin Gap

    ROUND(
        profit_margin - benchmark_category_margin,
        2
    ) AS category_profit_margin_gap,

    -- Rankings

    sales_rank,
    transaction_rank,
    profit_rank,
    profitability_rank,
    loss_rate_rank,
    category_sales_rank,
    category_profit_rank

FROM product_comparison

ORDER BY
    sales_rank,
    product_id;