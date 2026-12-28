-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- PERIOD : 2020-2023
-- STEP   : Exploratory Data Analysis
-- FILE   : 06B. Branch Rating Gap & Top 5
-- =====================================================

WITH branch_rating_performance AS (

    SELECT
        branch_id,
        branch_name,
        branch_category,
        kota AS city,
        provinsi AS province,

        -- Business Coverage

        COUNT(DISTINCT transaction_id)
            AS total_transactions,

        COUNT(DISTINCT product_id)
            AS total_products,

        -- Rating Performance

        MAX(rating_cabang)
            AS branch_rating,

        AVG(rating_transaksi)
            AS average_transaction_rating,

        MIN(rating_transaksi)
            AS minimum_transaction_rating,

        MAX(rating_transaksi)
            AS maximum_transaction_rating,

        STDDEV_POP(rating_transaksi)
            AS transaction_rating_stddev,

        AVG(rating_gap)
            AS average_rating_gap,

        AVG(ABS(rating_gap))
            AS average_absolute_rating_gap,

        -- Rating Status

        COUNTIF(rating_transaksi < rating_cabang)
            AS below_branch_rating_transactions,

        COUNTIF(rating_transaksi = rating_cabang)
            AS equal_branch_rating_transactions,

        COUNTIF(rating_transaksi > rating_cabang)
            AS above_branch_rating_transactions,

        COUNTIF(rating_transaksi >= 4.5)
            AS high_rating_transactions,

        COUNTIF(rating_transaksi < 3.5)
            AS low_rating_transactions,

        -- Financial Performance

        SUM(nett_sales)
            AS nett_sales,

        SUM(nett_profit)
            AS estimated_nett_profit,

        SAFE_DIVIDE(
            SUM(nett_profit),
            SUM(nett_sales)
        ) * 100 AS profit_margin

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_analysis`

    GROUP BY
        branch_id,
        branch_name,
        branch_category,
        kota,
        provinsi
),

branch_rating_comparison AS (

    SELECT
        *,

        -- Overall Benchmarks

        AVG(branch_rating) OVER ()
            AS benchmark_branch_rating,

        SAFE_DIVIDE(
            SUM(
                average_transaction_rating
                * total_transactions
            ) OVER (),
            SUM(total_transactions) OVER ()
        ) AS benchmark_transaction_rating,

        SAFE_DIVIDE(
            SUM(
                average_rating_gap
                * total_transactions
            ) OVER (),
            SUM(total_transactions) OVER ()
        ) AS benchmark_rating_gap,

        -- Mandatory Dashboard Ranking

        ROW_NUMBER() OVER (
            ORDER BY
                branch_rating DESC,
                average_transaction_rating ASC,
                branch_id ASC
        ) AS mandatory_top5_rank,

        -- Additional Rankings

        DENSE_RANK() OVER (
            ORDER BY average_rating_gap DESC
        ) AS rating_gap_rank,

        DENSE_RANK() OVER (
            ORDER BY average_transaction_rating ASC
        ) AS lowest_transaction_rating_rank,

        DENSE_RANK() OVER (
            ORDER BY branch_rating DESC
        ) AS branch_rating_rank

    FROM branch_rating_performance
)

SELECT
    branch_id,
    branch_name,
    branch_category,
    city,
    province,

    total_transactions,
    total_products,

    -- Rating Performance

    branch_rating,

    ROUND(average_transaction_rating, 4)
        AS average_transaction_rating,

    minimum_transaction_rating,
    maximum_transaction_rating,

    ROUND(transaction_rating_stddev, 4)
        AS transaction_rating_stddev,

    ROUND(average_rating_gap, 4)
        AS average_rating_gap,

    ROUND(average_absolute_rating_gap, 4)
        AS average_absolute_rating_gap,

    -- Rating Status

    below_branch_rating_transactions,
    equal_branch_rating_transactions,
    above_branch_rating_transactions,

    ROUND(
        SAFE_DIVIDE(
            below_branch_rating_transactions,
            total_transactions
        ) * 100, 2
    ) AS below_branch_rating_percentage,

    ROUND(
        SAFE_DIVIDE(
            equal_branch_rating_transactions,
            total_transactions
        ) * 100, 2
    ) AS equal_branch_rating_percentage,

    ROUND(
        SAFE_DIVIDE(
            above_branch_rating_transactions,
            total_transactions
        ) * 100, 2
    ) AS above_branch_rating_percentage,

    high_rating_transactions,
    low_rating_transactions,

    ROUND(
        SAFE_DIVIDE(
            high_rating_transactions,
            total_transactions
        ) * 100, 2
    ) AS high_rating_percentage,

    ROUND(
        SAFE_DIVIDE(
            low_rating_transactions,
            total_transactions
        ) * 100, 2
    ) AS low_rating_percentage,

    -- Financial Performance

    ROUND(nett_sales, 2)
        AS nett_sales,

    ROUND(estimated_nett_profit, 2)
        AS estimated_nett_profit,

    ROUND(profit_margin, 2)
        AS profit_margin_percentage,

    -- Benchmarks

    ROUND(benchmark_branch_rating, 4)
        AS benchmark_branch_rating,

    ROUND(benchmark_transaction_rating, 4)
        AS benchmark_transaction_rating,

    ROUND(benchmark_rating_gap, 4)
        AS benchmark_rating_gap,

    -- Rankings

    mandatory_top5_rank,
    rating_gap_rank,
    lowest_transaction_rating_rank,
    branch_rating_rank,

    -- Mandatory Dashboard Flag

    CASE
        WHEN mandatory_top5_rank <= 5
            THEN 'Top 5 Priority Branch'
        ELSE 'Other Branch'
    END AS mandatory_top5_status,

    -- Customer Experience Segmentation

    CASE
        WHEN branch_rating >= benchmark_branch_rating
            AND average_transaction_rating
                >= benchmark_transaction_rating
            THEN 'Consistent High Rating'

        WHEN branch_rating >= benchmark_branch_rating
            AND average_transaction_rating
                < benchmark_transaction_rating
            THEN 'Rating Improvement Priority'

        WHEN branch_rating < benchmark_branch_rating
            AND average_transaction_rating
                >= benchmark_transaction_rating
            THEN 'Positive Transaction Experience'

        ELSE 'Overall Rating Improvement'

    END AS customer_experience_segment

FROM branch_rating_comparison

ORDER BY mandatory_top5_rank;