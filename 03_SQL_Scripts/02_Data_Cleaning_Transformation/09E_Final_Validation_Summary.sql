-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- PERIOD : 2020-2023
-- STEP   : Final Analytical Table Validation
-- FILE   : 09E. Final Validation Summary
-- =====================================================

WITH raw_summary AS (
    SELECT
        COUNT(*) AS raw_records
    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_final_transaction`
),

schema_summary AS (
    SELECT
        COUNT(*) AS total_variables
    FROM
        `kimia-farma-business-analysis.kimia_farma.INFORMATION_SCHEMA.COLUMNS`
    WHERE table_name = 'kf_analysis'
),

final_summary AS (
    SELECT

        -- Dataset Structure

        COUNT(*) AS final_records,

        COUNT(DISTINCT transaction_id)
            AS unique_transactions,

        COUNTIF(transaction_id IS NULL)
            AS null_transaction_ids,

        -- Business Coverage

        COUNT(DISTINCT branch_id)
            AS total_branches,

        COUNT(DISTINCT product_id)
            AS total_products,

        COUNT(DISTINCT branch_category)
            AS total_branch_categories,

        COUNT(DISTINCT product_category)
            AS total_product_categories,

        COUNT(DISTINCT provinsi)
            AS total_provinces,

        COUNT(DISTINCT kota)
            AS total_cities,

        -- Temporal Coverage

        MIN(date) AS earliest_date,

        MAX(date) AS latest_date,

        COUNT(DISTINCT transaction_year)
            AS total_years,

        COUNT(DISTINCT year_quarter)
            AS total_quarters,

        COUNT(DISTINCT year_month)
            AS total_months,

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
            ) * 100, 4
        ) AS overall_profit_margin,

        ROUND(AVG(nett_sales), 2)
            AS average_transaction_value,

        COUNTIF(nett_profit > 0)
            AS positive_profit_transactions,

        COUNTIF(nett_profit = 0)
            AS zero_profit_transactions,

        COUNTIF(nett_profit < 0)
            AS negative_profit_transactions,

        -- Rating Performance

        ROUND(AVG(rating_cabang), 4)
            AS transaction_weighted_branch_rating,

        ROUND(AVG(rating_transaksi), 4)
            AS average_transaction_rating,

        ROUND(AVG(rating_gap), 4)
            AS average_rating_gap,

        COUNTIF(rating_status = 'Below Branch Rating')
            AS below_branch_rating_transactions,

        -- Inventory Coverage

        COUNTIF(inventory_record_count IS NOT NULL)
            AS matched_inventory_transactions,

        COUNTIF(inventory_record_count IS NULL)
            AS unmatched_inventory_transactions,

        ROUND(
            SAFE_DIVIDE(
                COUNTIF(inventory_record_count IS NOT NULL),
                COUNT(*)
            ) * 100, 4
        ) AS inventory_coverage_percentage

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_analysis`
),

branch_summary AS (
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
    r.raw_records,

    f.final_records,
    f.unique_transactions,

    f.final_records
        - f.null_transaction_ids
        - f.unique_transactions
        AS duplicate_transactions,

    ROUND(
        SAFE_DIVIDE(
            f.final_records,
            r.raw_records
        ) * 100, 4
    ) AS row_retention_percentage,

    s.total_variables,

    f.* EXCEPT (
        final_records,
        unique_transactions
    ),

    b.average_branch_rating

FROM raw_summary AS r

CROSS JOIN schema_summary AS s
CROSS JOIN final_summary AS f
CROSS JOIN branch_summary AS b;