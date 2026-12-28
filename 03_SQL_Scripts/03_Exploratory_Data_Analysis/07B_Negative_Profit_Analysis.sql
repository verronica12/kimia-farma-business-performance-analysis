-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- PERIOD : 2020-2023
-- STEP   : Exploratory Data Analysis
-- FILE   : 07B. Negative Profit Analysis
-- =====================================================

WITH profit_groups AS (

    SELECT
        t.*,
        g.analysis_type,
        g.analysis_group,
        g.group_name

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_analysis` t

    CROSS JOIN UNNEST([

        STRUCT(
            'Product' AS analysis_type,
            product_id AS analysis_group,
            product_name AS group_name
        ),

        STRUCT(
            'Product Category',
            product_category,
            product_category
        ),

        STRUCT(
            'Branch',
            CAST(branch_id AS STRING),
            branch_name
        ),

        STRUCT(
            'Branch Category',
            branch_category,
            branch_category
        ),

        STRUCT(
            'Province',
            provinsi,
            provinsi
        ),

        STRUCT(
            'Annual',
            CAST(transaction_year AS STRING),
            CAST(transaction_year AS STRING)
        )

    ]) AS g
),

profit_summary AS (

    SELECT
        analysis_type,
        analysis_group,
        group_name,

        COUNT(DISTINCT transaction_id)
            AS total_transactions,

        COUNT(DISTINCT product_id)
            AS total_products,

        COUNT(DISTINCT branch_id)
            AS total_branches,

        SUM(nett_sales)
            AS nett_sales,

        SUM(nett_profit)
            AS estimated_nett_profit,

        COUNTIF(nett_profit > 0)
            AS profitable_transactions,

        COUNTIF(nett_profit = 0)
            AS zero_profit_transactions,

        COUNTIF(nett_profit < 0)
            AS loss_transactions,

        COUNT(DISTINCT IF(
            nett_profit < 0,
            product_id,
            NULL
        )) AS affected_products,

        COUNT(DISTINCT IF(
            nett_profit < 0,
            branch_id,
            NULL
        )) AS affected_branches,

        SUM(IF(
            nett_profit < 0,
            ABS(nett_profit),
            0
        )) AS total_estimated_loss,

        SUM(IF(
            nett_profit > 0,
            nett_profit,
            0
        )) AS total_positive_profit,

        AVG(IF(
            nett_profit < 0,
            discount_percentage * 100,
            NULL
        )) AS average_loss_discount,

        AVG(IF(
            nett_profit < 0,
            actual_price,
            NULL
        )) AS average_loss_product_price,

        SUM(IF(
            nett_profit < 0,
            nett_sales,
            0
        )) AS negative_profit_nett_sales,

        MIN(nett_profit)
            AS minimum_transaction_profit

    FROM profit_groups

    GROUP BY
        analysis_type,
        analysis_group,
        group_name
),

profit_comparison AS (

    SELECT
        *,

        SAFE_DIVIDE(
            loss_transactions,
            total_transactions
        ) * 100 AS loss_rate,

        SAFE_DIVIDE(
            SUM(loss_transactions) OVER (
                PARTITION BY analysis_type
            ),
            SUM(total_transactions) OVER (
                PARTITION BY analysis_type
            )
        ) * 100 AS benchmark_loss_rate

    FROM profit_summary
)

SELECT
    analysis_type,
    analysis_group,
    group_name,

    total_transactions,
    total_products,
    total_branches,

    ROUND(nett_sales, 2)
        AS nett_sales,

    ROUND(estimated_nett_profit, 2)
        AS estimated_nett_profit,

    ROUND(
        SAFE_DIVIDE(
            estimated_nett_profit,
            nett_sales
        ) * 100, 2
    ) AS profit_margin_percentage,

    profitable_transactions,
    zero_profit_transactions,
    loss_transactions,

    affected_products,
    affected_branches,

    ROUND(loss_rate, 2)
        AS loss_transaction_percentage,

    ROUND(total_estimated_loss, 2)
        AS total_estimated_loss,

    ROUND(total_positive_profit, 2)
        AS total_positive_profit,

    ROUND(
        SAFE_DIVIDE(
            total_estimated_loss,
            loss_transactions
        ), 2
    ) AS average_loss_per_transaction,

    ROUND(average_loss_discount, 2)
        AS average_loss_discount_percentage,

    ROUND(average_loss_product_price, 2)
        AS average_loss_product_price,

    ROUND(negative_profit_nett_sales, 2)
        AS negative_profit_nett_sales,

    ROUND(minimum_transaction_profit, 2)
        AS minimum_transaction_profit,

    ROUND(
        SAFE_DIVIDE(
            loss_transactions,
            SUM(loss_transactions) OVER (
                PARTITION BY analysis_type
            )
        ) * 100, 4
    ) AS loss_transaction_contribution,

    ROUND(
        SAFE_DIVIDE(
            total_estimated_loss,
            SUM(total_estimated_loss) OVER (
                PARTITION BY analysis_type
            )
        ) * 100, 4
    ) AS estimated_loss_contribution,

    ROUND(benchmark_loss_rate, 4)
        AS benchmark_loss_rate,

    ROUND(
        SAFE_DIVIDE(
            loss_rate,
            benchmark_loss_rate
        ) * 100, 2
    ) AS loss_rate_index,

    DENSE_RANK() OVER (
        PARTITION BY analysis_type
        ORDER BY total_estimated_loss DESC
    ) AS estimated_loss_rank,

    DENSE_RANK() OVER (
        PARTITION BY analysis_type
        ORDER BY loss_rate DESC
    ) AS loss_rate_rank,

    CASE
        WHEN loss_transactions = 0
            THEN 'No Negative Profit'

        WHEN loss_rate >= benchmark_loss_rate
            THEN 'Priority Review'

        ELSE 'Monitor'

    END AS profitability_status

FROM profit_comparison

ORDER BY
    analysis_type,
    estimated_loss_rank,
    analysis_group;