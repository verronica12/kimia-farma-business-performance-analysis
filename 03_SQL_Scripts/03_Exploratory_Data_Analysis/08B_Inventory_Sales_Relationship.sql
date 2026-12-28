-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- STEP   : Exploratory Data Analysis
-- FILE   : 08B. Inventory & Sales Relationship
-- =====================================================

WITH sales_performance AS (

    SELECT
        product_id,
        product_name,
        product_category,

        COUNT(DISTINCT transaction_id)
            AS total_transactions,

        COUNT(DISTINCT branch_id)
            AS total_sales_branches,

        SUM(nett_sales)
            AS nett_sales,

        SUM(nett_profit)
            AS estimated_nett_profit,

        AVG(nett_sales)
            AS average_transaction_value

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_analysis`

    GROUP BY
        product_id,
        product_name,
        product_category
),

inventory_performance AS (

    SELECT
        product_id,

        COUNT(*) AS total_inventory_records,

        COUNT(DISTINCT branch_id)
            AS total_inventory_branches,

        AVG(opname_stock)
            AS average_stock,

        MIN(opname_stock)
            AS minimum_stock,

        MAX(opname_stock)
            AS maximum_stock,

        STDDEV_POP(opname_stock)
            AS stock_stddev,

        COUNTIF(opname_stock = 0)
            AS zero_stock_records,

        COUNTIF(opname_stock BETWEEN 1 AND 20)
            AS low_stock_records,

        SAFE_DIVIDE(
            COUNTIF(opname_stock = 0),
            COUNT(*)
        ) * 100 AS zero_stock_rate,

        SAFE_DIVIDE(
            COUNTIF(opname_stock BETWEEN 1 AND 20),
            COUNT(*)
        ) * 100 AS low_stock_rate

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_inventory`

    GROUP BY product_id
),

integrated_performance AS (

    SELECT
        s.*,

        i.total_inventory_records,
        i.total_inventory_branches,
        i.average_stock,
        i.minimum_stock,
        i.maximum_stock,
        i.stock_stddev,
        i.zero_stock_records,
        i.low_stock_records,
        i.zero_stock_rate,
        i.low_stock_rate

    FROM sales_performance s

    LEFT JOIN inventory_performance i
        ON s.product_id = i.product_id
),

performance_benchmark AS (

    SELECT
        *,

        AVG(total_transactions) OVER ()
            AS benchmark_transactions,

        AVG(nett_sales) OVER ()
            AS benchmark_sales,

        SAFE_DIVIDE(
            SUM(
                average_stock * total_inventory_records
            ) OVER (),
            SUM(total_inventory_records) OVER ()
        ) AS benchmark_average_stock,

        SAFE_DIVIDE(
            SUM(zero_stock_records) OVER (),
            SUM(total_inventory_records) OVER ()
        ) * 100 AS benchmark_zero_stock_rate,

        -- Pearson Correlation

        CORR(
            total_transactions,
            average_stock
        ) OVER () AS corr_transactions_stock,

        CORR(
            total_transactions,
            zero_stock_rate
        ) OVER () AS corr_transactions_zero_stock,

        CORR(
            nett_sales,
            average_stock
        ) OVER () AS corr_sales_stock,

        CORR(
            nett_sales,
            zero_stock_rate
        ) OVER () AS corr_sales_zero_stock

    FROM integrated_performance
)

SELECT
    product_id,
    product_name,
    product_category,

    -- Sales Performance

    total_transactions,
    total_sales_branches,

    ROUND(nett_sales, 2)
        AS nett_sales,

    ROUND(estimated_nett_profit, 2)
        AS estimated_nett_profit,

    ROUND(average_transaction_value, 2)
        AS average_transaction_value,

    -- Inventory Performance

    total_inventory_records,
    total_inventory_branches,

    ROUND(average_stock, 4)
        AS average_stock,

    minimum_stock,
    maximum_stock,

    ROUND(stock_stddev, 4)
        AS stock_stddev,

    zero_stock_records,
    low_stock_records,

    ROUND(zero_stock_rate, 4)
        AS zero_stock_percentage,

    ROUND(low_stock_rate, 4)
        AS low_stock_percentage,

    -- Overall Benchmarks

    ROUND(benchmark_transactions, 2)
        AS benchmark_transactions,

    ROUND(benchmark_sales, 2)
        AS benchmark_sales,

    ROUND(benchmark_average_stock, 4)
        AS benchmark_average_stock,

    ROUND(benchmark_zero_stock_rate, 4)
        AS benchmark_zero_stock_percentage,

    -- Performance Indices

    ROUND(
        SAFE_DIVIDE(
            total_transactions,
            benchmark_transactions
        ) * 100, 2
    ) AS transaction_index,

    ROUND(
        SAFE_DIVIDE(
            nett_sales,
            benchmark_sales
        ) * 100, 2
    ) AS sales_index,

    ROUND(
        SAFE_DIVIDE(
            average_stock,
            benchmark_average_stock
        ) * 100, 2
    ) AS stock_index,

    ROUND(
        SAFE_DIVIDE(
            zero_stock_rate,
            benchmark_zero_stock_rate
        ) * 100, 2
    ) AS zero_stock_index,

    -- Pearson Correlation Results

    ROUND(corr_transactions_stock, 4)
        AS correlation_transactions_stock,

    ROUND(corr_transactions_zero_stock, 4)
        AS correlation_transactions_zero_stock,

    ROUND(corr_sales_stock, 4)
        AS correlation_sales_stock,

    ROUND(corr_sales_zero_stock, 4)
        AS correlation_sales_zero_stock,

    -- Rankings

    DENSE_RANK() OVER (
        ORDER BY total_transactions DESC
    ) AS transaction_rank,

    DENSE_RANK() OVER (
        ORDER BY nett_sales DESC
    ) AS sales_rank,

    DENSE_RANK() OVER (
        ORDER BY zero_stock_rate DESC
    ) AS zero_stock_rank,

    -- Inventory Segmentation

    CASE
        WHEN total_inventory_records IS NULL
            THEN 'Missing Inventory Data'

        WHEN total_transactions >= benchmark_transactions
            AND zero_stock_rate > benchmark_zero_stock_rate
            THEN 'High Volume - Priority Review'

        WHEN total_transactions >= benchmark_transactions
            AND zero_stock_rate <= benchmark_zero_stock_rate
            THEN 'High Volume - Maintain Availability'

        WHEN total_transactions < benchmark_transactions
            AND zero_stock_rate > benchmark_zero_stock_rate
            THEN 'Low Volume - Inventory Review'

        ELSE 'Low Volume - Monitor'

    END AS inventory_segment,

    -- Revenue-Based Priority

    CASE
        WHEN total_inventory_records IS NULL
            THEN 'Missing Inventory Data'

        WHEN nett_sales >= benchmark_sales
            AND zero_stock_rate > benchmark_zero_stock_rate
            THEN 'High Revenue - Priority Review'

        ELSE 'Regular Monitoring'

    END AS revenue_inventory_priority

FROM performance_benchmark

ORDER BY
    transaction_rank,
    product_id;