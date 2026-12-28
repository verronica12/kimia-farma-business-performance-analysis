-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- PERIOD : 2020-2023
-- STEP   : Exploratory Data Analysis
-- FILE   : 06A. Rating Distribution
-- =====================================================

WITH rating_data AS (

    SELECT
        transaction_id,
        branch_id,
        branch_category,
        transaction_year,
        rating_cabang,
        rating_transaksi,
        rating_gap,
        rating_status,
        nett_sales,
        nett_profit

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_analysis`
),

rating_groups AS (

    SELECT
        r.*,
        g.analysis_type,
        g.rating_group

    FROM rating_data r

    CROSS JOIN UNNEST([

        STRUCT(
            'Transaction Rating Distribution'
                AS analysis_type,
            CAST(rating_transaksi AS STRING)
                AS rating_group
        ),

        STRUCT(
            'Rating Status Distribution'
                AS analysis_type,
            rating_status
                AS rating_group
        ),

        STRUCT(
            'Annual Rating Performance'
                AS analysis_type,
            CAST(transaction_year AS STRING)
                AS rating_group
        ),

        STRUCT(
            'Branch Category Rating'
                AS analysis_type,
            branch_category
                AS rating_group
        ),

        STRUCT(
            'Branch Rating Distribution'
                AS analysis_type,
            CAST(rating_cabang AS STRING)
                AS rating_group
        )

    ]) AS g
),

rating_summary AS (

    SELECT
        analysis_type,
        rating_group,

        -- Business Coverage

        COUNT(DISTINCT transaction_id)
            AS total_transactions,

        COUNT(DISTINCT branch_id)
            AS total_branches,

        -- Rating Performance

        AVG(rating_cabang)
            AS average_branch_rating,

        AVG(rating_transaksi)
            AS average_transaction_rating,

        STDDEV_POP(rating_transaksi)
            AS transaction_rating_stddev,

        MIN(rating_transaksi)
            AS minimum_transaction_rating,

        MAX(rating_transaksi)
            AS maximum_transaction_rating,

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

        -- Customer Rating Classification

        COUNTIF(rating_transaksi >= 4.5)
            AS high_rating_transactions,

        COUNTIF(rating_transaksi < 3.5)
            AS low_rating_transactions,

        -- Financial Performance

        SUM(nett_sales)
            AS nett_sales,

        SUM(nett_profit)
            AS estimated_nett_profit,

        AVG(nett_sales)
            AS average_transaction_value

    FROM rating_groups

    GROUP BY
        analysis_type,
        rating_group
)

SELECT
    analysis_type,
    rating_group,

    total_transactions,
    total_branches,

    -- Rating Performance

    ROUND(average_branch_rating, 4)
        AS average_branch_rating,

    ROUND(average_transaction_rating, 4)
        AS average_transaction_rating,

    ROUND(transaction_rating_stddev, 4)
        AS transaction_rating_stddev,

    minimum_transaction_rating,
    maximum_transaction_rating,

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

    -- High and Low Rating Transactions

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

    ROUND(average_transaction_value, 2)
        AS average_transaction_value,

    -- Transaction Contribution

    ROUND(
        SAFE_DIVIDE(
            total_transactions,
            SUM(total_transactions) OVER (
                PARTITION BY analysis_type
            )
        ) * 100, 2
    ) AS transaction_contribution_percentage,

    -- Revenue Contribution

    ROUND(
        SAFE_DIVIDE(
            nett_sales,
            SUM(nett_sales) OVER (
                PARTITION BY analysis_type
            )
        ) * 100, 2
    ) AS sales_contribution_percentage

FROM rating_summary

ORDER BY
    analysis_type,
    rating_group;