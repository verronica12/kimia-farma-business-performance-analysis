-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- PERIOD : 2020-2023
-- STEP   : Exploratory Data Analysis
-- FILE   : 05A. Product Category Performance
-- =====================================================

WITH category_performance AS (

    SELECT
        product_category,

        -- Business Coverage

        COUNT(DISTINCT product_id)
            AS total_products,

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
            COUNT(DISTINCT product_id)
        ) AS sales_per_product,

        SAFE_DIVIDE(
            SUM(nett_profit),
            COUNT(DISTINCT product_id)
        ) AS profit_per_product,

        SAFE_DIVIDE(
            COUNT(DISTINCT transaction_id),
            COUNT(DISTINCT product_id)
        ) AS transactions_per_product,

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

    GROUP BY product_category
),

category_comparison AS (

    SELECT
        *,

        -- Overall Product Benchmark

        SAFE_DIVIDE(
            SUM(nett_sales) OVER (),
            SUM(total_products) OVER ()
        ) AS benchmark_sales_per_product,

        SAFE_DIVIDE(
            SUM(estimated_nett_profit) OVER (),
            SUM(nett_sales) OVER ()
        ) * 100 AS benchmark_profit_margin,

        -- Rankings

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
            ORDER BY sales_per_product DESC
        ) AS productivity_rank

    FROM category_performance
)

SELECT
    product_category,

    -- Business Coverage

    total_products,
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

    ROUND(sales_per_product, 2)
        AS sales_per_product,

    ROUND(profit_per_product, 2)
        AS profit_per_product,

    ROUND(transactions_per_product, 2)
        AS transactions_per_product,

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

    -- Product Contribution

    ROUND(
        SAFE_DIVIDE(
            total_products,
            SUM(total_products) OVER ()
        ) * 100, 2
    ) AS product_contribution_percentage,

    -- Transaction Contribution

    ROUND(
        SAFE_DIVIDE(
            total_transactions,
            SUM(total_transactions) OVER ()
        ) * 100, 2
    ) AS transaction_contribution_percentage,

    -- Revenue Contribution

    ROUND(
        SAFE_DIVIDE(
            nett_sales,
            SUM(nett_sales) OVER ()
        ) * 100, 2
    ) AS sales_contribution_percentage,

    -- Profit Contribution

    ROUND(
        SAFE_DIVIDE(
            estimated_nett_profit,
            SUM(estimated_nett_profit) OVER ()
        ) * 100, 2
    ) AS profit_contribution_percentage,

    -- Product Productivity Index

    ROUND(
        SAFE_DIVIDE(
            sales_per_product,
            benchmark_sales_per_product
        ) * 100, 2
    ) AS product_productivity_index,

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
    productivity_rank

FROM category_comparison

ORDER BY
    sales_rank,
    product_category;