-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- PERIOD : 2020-2023
-- STEP   : Exploratory Data Analysis
-- FILE   : 05C. Product Portfolio Segmentation
-- METHOD : ABC Analysis
-- =====================================================

WITH product_performance AS (

    SELECT
        product_id,
        product_name,
        product_category,

        COUNT(DISTINCT transaction_id)
            AS total_transactions,

        SUM(actual_price)
            AS gross_sales,

        SUM(discount_amount)
            AS total_discount,

        SUM(nett_sales)
            AS nett_sales,

        SUM(nett_profit)
            AS estimated_nett_profit,

        COUNTIF(nett_profit < 0)
            AS loss_transactions,

        AVG(rating_transaksi)
            AS average_transaction_rating

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_analysis`

    GROUP BY
        product_id,
        product_name,
        product_category
),

product_ranking AS (

    SELECT
        *,

        ROW_NUMBER() OVER (
            ORDER BY nett_sales DESC, product_id
        ) AS sales_rank,

        SUM(nett_sales) OVER ()
            AS overall_nett_sales,

        SUM(nett_sales) OVER (
            ORDER BY nett_sales DESC, product_id
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_nett_sales

    FROM product_performance
),

product_contribution AS (

    SELECT
        *,

        SAFE_DIVIDE(
            nett_sales,
            overall_nett_sales
        ) * 100 AS sales_contribution,

        SAFE_DIVIDE(
            cumulative_nett_sales,
            overall_nett_sales
        ) * 100 AS cumulative_sales_percentage,

        SAFE_DIVIDE(
            cumulative_nett_sales - nett_sales,
            overall_nett_sales
        ) * 100 AS previous_cumulative_percentage

    FROM product_ranking
),

product_segmentation AS (

    SELECT
        *,

        CASE

            WHEN previous_cumulative_percentage < 80
                THEN 'Class A'

            WHEN previous_cumulative_percentage < 95
                THEN 'Class B'

            ELSE 'Class C'

        END AS abc_class

    FROM product_contribution
),

segment_summary AS (

    SELECT
        abc_class,

        COUNT(*) AS total_products,

        COUNT(DISTINCT product_category)
            AS total_product_categories,

        SUM(total_transactions)
            AS total_transactions,

        SUM(gross_sales)
            AS total_gross_sales,

        SUM(total_discount)
            AS total_discount,

        SUM(nett_sales)
            AS total_nett_sales,

        SUM(estimated_nett_profit)
            AS total_estimated_nett_profit,

        SAFE_DIVIDE(
            SUM(estimated_nett_profit),
            SUM(nett_sales)
        ) * 100 AS profit_margin,

        AVG(nett_sales)
            AS average_sales_per_product,

        AVG(estimated_nett_profit)
            AS average_profit_per_product,

        AVG(total_transactions)
            AS average_transactions_per_product,

        SAFE_DIVIDE(
            SUM(nett_sales),
            SUM(total_transactions)
        ) AS average_transaction_value,

        SUM(loss_transactions)
            AS total_loss_transactions,

        SAFE_DIVIDE(
            SUM(loss_transactions),
            SUM(total_transactions)
        ) * 100 AS loss_transaction_percentage,

        SAFE_DIVIDE(
            SUM(
                average_transaction_rating
                * total_transactions
            ),
            SUM(total_transactions)
        ) AS average_transaction_rating,

        MIN(sales_rank)
            AS starting_sales_rank,

        MAX(sales_rank)
            AS ending_sales_rank,

        MAX(cumulative_sales_percentage)
            AS cumulative_sales_percentage

    FROM product_segmentation

    GROUP BY abc_class
)

SELECT
    abc_class,

    total_products,
    total_product_categories,
    total_transactions,

    -- Financial Performance

    ROUND(total_gross_sales, 2)
        AS total_gross_sales,

    ROUND(total_discount, 2)
        AS total_discount,

    ROUND(total_nett_sales, 2)
        AS total_nett_sales,

    ROUND(total_estimated_nett_profit, 2)
        AS total_estimated_nett_profit,

    ROUND(profit_margin, 2)
        AS profit_margin_percentage,

    -- Product Productivity

    ROUND(average_sales_per_product, 2)
        AS average_sales_per_product,

    ROUND(average_profit_per_product, 2)
        AS average_profit_per_product,

    ROUND(average_transactions_per_product, 2)
        AS average_transactions_per_product,

    ROUND(average_transaction_value, 2)
        AS average_transaction_value,

    -- Profitability

    total_loss_transactions,

    ROUND(loss_transaction_percentage, 2)
        AS loss_transaction_percentage,

    ROUND(average_transaction_rating, 4)
        AS average_transaction_rating,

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

    -- ABC Classification

    starting_sales_rank,
    ending_sales_rank,

    ROUND(cumulative_sales_percentage, 4)
        AS cumulative_sales_percentage,

    -- Strategic Priority

    CASE abc_class

        WHEN 'Class A'
            THEN 'High Priority'

        WHEN 'Class B'
            THEN 'Medium Priority'

        ELSE 'Low Revenue Priority'

    END AS strategic_priority,

    -- Strategic Recommendation

    CASE abc_class

        WHEN 'Class A'
            THEN 'Maintain availability and monitor performance'

        WHEN 'Class B'
            THEN 'Evaluate growth and profitability opportunities'

        ELSE
            'Review demand, profitability and clinical importance'

    END AS strategic_recommendation

FROM segment_summary

ORDER BY abc_class;