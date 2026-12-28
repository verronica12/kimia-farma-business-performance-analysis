-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- PERIOD : 2020-2023
-- STEP   : Exploratory Data Analysis
-- FILE   : 07A. Discount Performance
-- =====================================================

WITH discount_data AS (

    SELECT
        transaction_id,
        branch_id,
        product_id,
        actual_price,
        discount_percentage,
        persentase_gross_laba,
        discount_amount,
        gross_profit,
        estimated_cogs,
        nett_sales,
        nett_profit,
        rating_transaksi,

        CASE
            WHEN discount_percentage = 0
                THEN 'No Discount'
            WHEN discount_percentage <= 0.05
                THEN 'Low Discount'
            WHEN discount_percentage <= 0.10
                THEN 'Moderate Discount'
            WHEN discount_percentage <= 0.15
                THEN 'High Discount'
            ELSE 'Other Discount'
        END AS discount_group

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_analysis`
),

discount_groups AS (

    SELECT
        d.*,
        g.analysis_type,
        g.analysis_group

    FROM discount_data d

    CROSS JOIN UNNEST([

        STRUCT(
            'Discount Level' AS analysis_type,
            CAST(
                discount_percentage * 100 AS STRING
            ) AS analysis_group
        ),

        STRUCT(
            'Discount Classification' AS analysis_type,
            discount_group AS analysis_group
        ),

        STRUCT(
            'Gross Profit Tier' AS analysis_type,
            CAST(
                persentase_gross_laba * 100 AS STRING
            ) AS analysis_group
        ),

        STRUCT(
            'Discount vs Gross Profit' AS analysis_type,

            CASE
                WHEN discount_percentage
                    < persentase_gross_laba
                    THEN 'Discount Below Gross Profit'

                WHEN discount_percentage
                    = persentase_gross_laba
                    THEN 'Discount Equal to Gross Profit'

                ELSE 'Discount Above Gross Profit'

            END AS analysis_group
        )

    ]) AS g
),

discount_summary AS (

    SELECT
        analysis_type,
        analysis_group,

        -- Business Coverage

        COUNT(DISTINCT transaction_id)
            AS total_transactions,

        COUNT(DISTINCT product_id)
            AS total_products,

        COUNT(DISTINCT branch_id)
            AS total_branches,

        -- Financial Performance

        SUM(actual_price)
            AS gross_sales,

        SUM(discount_amount)
            AS total_discount,

        SUM(gross_profit)
            AS total_gross_profit,

        SUM(estimated_cogs)
            AS total_estimated_cogs,

        SUM(nett_sales)
            AS nett_sales,

        SUM(nett_profit)
            AS estimated_nett_profit,

        SAFE_DIVIDE(
            SUM(nett_profit),
            SUM(nett_sales)
        ) * 100 AS profit_margin,

        AVG(discount_percentage) * 100
            AS average_discount_percentage,

        AVG(persentase_gross_laba) * 100
            AS average_gross_profit_percentage,

        AVG(nett_sales)
            AS average_transaction_value,

        AVG(nett_profit)
            AS average_profit_per_transaction,

        -- Profitability

        COUNTIF(nett_profit > 0)
            AS profitable_transactions,

        COUNTIF(nett_profit = 0)
            AS zero_profit_transactions,

        COUNTIF(nett_profit < 0)
            AS loss_transactions,

        SUM(
            CASE
                WHEN nett_profit < 0
                    THEN ABS(nett_profit)
                ELSE 0
            END
        ) AS total_estimated_loss,

        MIN(nett_profit)
            AS minimum_transaction_profit,

        MAX(nett_profit)
            AS maximum_transaction_profit,

        AVG(rating_transaksi)
            AS average_transaction_rating

    FROM discount_groups

    GROUP BY
        analysis_type,
        analysis_group
)

SELECT
    analysis_type,
    analysis_group,

    total_transactions,
    total_products,
    total_branches,

    ROUND(gross_sales, 2)
        AS gross_sales,

    ROUND(total_discount, 2)
        AS total_discount,

    ROUND(total_gross_profit, 2)
        AS total_gross_profit,

    ROUND(total_estimated_cogs, 2)
        AS total_estimated_cogs,

    ROUND(nett_sales, 2)
        AS nett_sales,

    ROUND(estimated_nett_profit, 2)
        AS estimated_nett_profit,

    ROUND(profit_margin, 2)
        AS profit_margin_percentage,

    ROUND(average_discount_percentage, 2)
        AS average_discount_percentage,

    ROUND(average_gross_profit_percentage, 2)
        AS average_gross_profit_percentage,

    ROUND(average_transaction_value, 2)
        AS average_transaction_value,

    ROUND(average_profit_per_transaction, 2)
        AS average_profit_per_transaction,

    profitable_transactions,
    zero_profit_transactions,
    loss_transactions,

    ROUND(
        SAFE_DIVIDE(
            loss_transactions,
            total_transactions
        ) * 100, 2
    ) AS loss_transaction_percentage,

    ROUND(total_estimated_loss, 2)
        AS total_estimated_loss,

    ROUND(
        SAFE_DIVIDE(
            total_estimated_loss,
            loss_transactions
        ), 2
    ) AS average_loss_per_negative_transaction,

    ROUND(minimum_transaction_profit, 2)
        AS minimum_transaction_profit,

    ROUND(maximum_transaction_profit, 2)
        AS maximum_transaction_profit,

    ROUND(average_transaction_rating, 4)
        AS average_transaction_rating,

    -- Discount Cost Ratio

    ROUND(
        SAFE_DIVIDE(
            total_discount,
            gross_sales
        ) * 100, 2
    ) AS discount_cost_percentage,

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
    ) AS sales_contribution_percentage,

    -- Profit Contribution

    ROUND(
        SAFE_DIVIDE(
            estimated_nett_profit,
            SUM(estimated_nett_profit) OVER (
                PARTITION BY analysis_type
            )
        ) * 100, 2
    ) AS profit_contribution_percentage

FROM discount_summary

ORDER BY
    analysis_type,
    average_discount_percentage,
    analysis_group;