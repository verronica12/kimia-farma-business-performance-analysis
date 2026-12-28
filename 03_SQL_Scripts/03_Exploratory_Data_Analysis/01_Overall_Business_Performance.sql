-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- PERIOD : 2020-2023
-- STEP   : Exploratory Data Analysis
-- FILE   : 01. Overall Business Performance
-- =====================================================

WITH business_performance AS (
    SELECT

        -- Business Coverage

        COUNT(DISTINCT transaction_id)
            AS total_transactions,

        COUNT(DISTINCT branch_id)
            AS total_branches,

        COUNT(DISTINCT product_id)
            AS total_products,

        COUNT(DISTINCT provinsi)
            AS total_provinces,

        COUNT(DISTINCT date)
            AS total_active_days,

        -- Financial Performance

        ROUND(SUM(actual_price), 2)
            AS total_gross_sales,

        ROUND(SUM(discount_amount), 2)
            AS total_discount,

        ROUND(SUM(nett_sales), 2)
            AS total_nett_sales,

        ROUND(SUM(nett_profit), 2)
            AS total_estimated_nett_profit,

        ROUND(
            SAFE_DIVIDE(
                SUM(nett_profit),
                SUM(nett_sales)
            ) * 100, 2
        ) AS profit_margin_percentage,

        -- Transaction Performance

        ROUND(AVG(nett_sales), 2)
            AS average_transaction_value,

        ROUND(AVG(nett_profit), 2)
            AS average_profit_per_transaction,

        ROUND(
            SAFE_DIVIDE(
                SUM(nett_sales),
                COUNT(DISTINCT date)
            ), 2
        ) AS average_daily_sales,

        ROUND(
            SAFE_DIVIDE(
                COUNT(DISTINCT transaction_id),
                COUNT(DISTINCT date)
            ), 2
        ) AS average_daily_transactions,

        -- Branch Productivity

        ROUND(
            SAFE_DIVIDE(
                SUM(nett_sales),
                COUNT(DISTINCT branch_id)
            ), 2
        ) AS average_sales_per_branch,

        ROUND(
            SAFE_DIVIDE(
                COUNT(DISTINCT transaction_id),
                COUNT(DISTINCT branch_id)
            ), 2
        ) AS average_transactions_per_branch,

        -- Discount Performance

        ROUND(
            AVG(discount_percentage) * 100, 2
        ) AS average_discount_percentage,

        ROUND(
            SAFE_DIVIDE(
                SUM(discount_amount),
                SUM(actual_price)
            ) * 100, 2
        ) AS effective_discount_percentage,

        -- Profitability Performance

        ROUND(
            SAFE_DIVIDE(
                COUNTIF(nett_profit > 0),
                COUNT(*)
            ) * 100, 2
        ) AS profitable_transaction_percentage,

        ROUND(
            SAFE_DIVIDE(
                COUNTIF(nett_profit < 0),
                COUNT(*)
            ) * 100, 2
        ) AS loss_transaction_percentage,

        -- Customer Satisfaction

        ROUND(AVG(rating_transaksi), 4)
            AS average_transaction_rating,

        ROUND(AVG(rating_gap), 4)
            AS average_rating_gap,

        ROUND(
            SAFE_DIVIDE(
                COUNTIF(
                    rating_transaksi < rating_cabang
                ),
                COUNT(*)
            ) * 100, 2
        ) AS below_branch_rating_percentage

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_analysis`
),

branch_performance AS (
    SELECT
        ROUND(AVG(branch_rating), 4)
            AS average_branch_rating

    FROM (
        SELECT
            branch_id,
            MAX(rating_cabang) AS branch_rating

        FROM
            `kimia-farma-business-analysis.kimia_farma.kf_analysis`

        GROUP BY branch_id
    )
)

SELECT
    b.*,
    r.average_branch_rating

FROM business_performance AS b
CROSS JOIN branch_performance AS r;