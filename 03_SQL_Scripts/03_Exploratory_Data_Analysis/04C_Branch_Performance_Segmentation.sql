-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- PERIOD : 2020-2023
-- STEP   : Exploratory Data Analysis
-- FILE   : 04C. Branch Performance Segmentation
-- =====================================================

WITH branch_performance AS (

    SELECT
        branch_id,
        branch_name,
        branch_category,
        kota AS city,
        provinsi AS province,

        COUNT(DISTINCT transaction_id)
            AS total_transactions,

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

        MAX(rating_cabang)
            AS branch_rating,

        AVG(rating_transaksi)
            AS average_transaction_rating,

        AVG(rating_gap)
            AS average_rating_gap,

        COUNTIF(nett_profit < 0)
            AS loss_transactions

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_analysis`

    GROUP BY
        branch_id,
        branch_name,
        branch_category,
        kota,
        provinsi
),

branch_benchmark AS (

    SELECT
        *,

        AVG(nett_sales) OVER ()
            AS benchmark_branch_sales,

        SAFE_DIVIDE(
            SUM(estimated_nett_profit) OVER (),
            SUM(nett_sales) OVER ()
        ) * 100 AS benchmark_profit_margin

    FROM branch_performance
),

branch_segmentation AS (

    SELECT
        *,

        CASE

            WHEN nett_sales >= benchmark_branch_sales
                AND profit_margin >= benchmark_profit_margin
                THEN 'High Performers'

            WHEN nett_sales < benchmark_branch_sales
                AND profit_margin >= benchmark_profit_margin
                THEN 'Growth Potential'

            WHEN nett_sales >= benchmark_branch_sales
                AND profit_margin < benchmark_profit_margin
                THEN 'Margin Improvement'

            ELSE 'Priority Improvement'

        END AS performance_segment

    FROM branch_benchmark
),

segment_summary AS (

    SELECT
        performance_segment,

        COUNT(*) AS total_branches,

        COUNT(DISTINCT province)
            AS total_provinces,

        SUM(total_transactions)
            AS total_transactions,

        SUM(nett_sales)
            AS total_nett_sales,

        SUM(estimated_nett_profit)
            AS total_estimated_nett_profit,

        SAFE_DIVIDE(
            SUM(estimated_nett_profit),
            SUM(nett_sales)
        ) * 100 AS profit_margin,

        AVG(nett_sales)
            AS average_sales_per_branch,

        AVG(estimated_nett_profit)
            AS average_profit_per_branch,

        AVG(total_transactions)
            AS average_transactions_per_branch,

        SAFE_DIVIDE(
            SUM(nett_sales),
            SUM(total_transactions)
        ) AS average_transaction_value,

        SAFE_DIVIDE(
            SUM(
                average_discount_percentage
                * total_transactions
            ),
            SUM(total_transactions)
        ) AS average_discount_percentage,

        AVG(branch_rating)
            AS average_branch_rating,

        SAFE_DIVIDE(
            SUM(
                average_transaction_rating
                * total_transactions
            ),
            SUM(total_transactions)
        ) AS average_transaction_rating,

        SAFE_DIVIDE(
            SUM(
                average_rating_gap
                * total_transactions
            ),
            SUM(total_transactions)
        ) AS average_rating_gap,

        SUM(loss_transactions)
            AS total_loss_transactions,

        SAFE_DIVIDE(
            SUM(loss_transactions),
            SUM(total_transactions)
        ) * 100 AS loss_transaction_percentage,

        MAX(benchmark_branch_sales)
            AS benchmark_branch_sales,

        MAX(benchmark_profit_margin)
            AS benchmark_profit_margin

    FROM branch_segmentation

    GROUP BY performance_segment
)

SELECT
    performance_segment,

    total_branches,
    total_provinces,
    total_transactions,

    ROUND(total_nett_sales, 2)
        AS total_nett_sales,

    ROUND(total_estimated_nett_profit, 2)
        AS total_estimated_nett_profit,

    ROUND(profit_margin, 2)
        AS profit_margin_percentage,

    ROUND(average_sales_per_branch, 2)
        AS average_sales_per_branch,

    ROUND(average_profit_per_branch, 2)
        AS average_profit_per_branch,

    ROUND(average_transactions_per_branch, 2)
        AS average_transactions_per_branch,

    ROUND(average_transaction_value, 2)
        AS average_transaction_value,

    ROUND(average_discount_percentage, 2)
        AS average_discount_percentage,

    ROUND(average_branch_rating, 4)
        AS average_branch_rating,

    ROUND(average_transaction_rating, 4)
        AS average_transaction_rating,

    ROUND(average_rating_gap, 4)
        AS average_rating_gap,

    total_loss_transactions,

    ROUND(loss_transaction_percentage, 2)
        AS loss_transaction_percentage,

    ROUND(benchmark_branch_sales, 2)
        AS benchmark_branch_sales,

    ROUND(benchmark_profit_margin, 4)
        AS benchmark_profit_margin,

    -- Branch Contribution

    ROUND(
        SAFE_DIVIDE(
            total_branches,
            SUM(total_branches) OVER ()
        ) * 100, 2
    ) AS branch_contribution_percentage,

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
            total_nett_sales,
            SUM(total_nett_sales) OVER ()
        ) * 100, 2
    ) AS sales_contribution_percentage,

    -- Profit Contribution

    ROUND(
        SAFE_DIVIDE(
            total_estimated_nett_profit,
            SUM(total_estimated_nett_profit) OVER ()
        ) * 100, 2
    ) AS profit_contribution_percentage,

    -- Productivity Index

    ROUND(
        SAFE_DIVIDE(
            average_sales_per_branch,
            benchmark_branch_sales
        ) * 100, 2
    ) AS branch_productivity_index,

    ROUND(
        profit_margin - benchmark_profit_margin,
        2
    ) AS profit_margin_gap,

    -- Strategic Recommendation

    CASE performance_segment

        WHEN 'High Performers'
            THEN 'Maintain and benchmark performance'

        WHEN 'Growth Potential'
            THEN 'Evaluate transaction and revenue growth'

        WHEN 'Margin Improvement'
            THEN 'Optimize discount and product mix'

        ELSE
            'Prioritize comprehensive performance review'

    END AS strategic_recommendation

FROM segment_summary

ORDER BY
    CASE performance_segment
        WHEN 'High Performers' THEN 1
        WHEN 'Growth Potential' THEN 2
        WHEN 'Margin Improvement' THEN 3
        WHEN 'Priority Improvement' THEN 4
    END;