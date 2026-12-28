-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- STEP   : Final Analytical Table Validation
-- FILE   : 09B. Completeness Validation
-- =====================================================

WITH column_validation AS (
    SELECT
        COUNT(*) AS total_records,

        [
            -- Mandatory Columns (16)

            STRUCT('Mandatory' AS variable_group,
                'transaction_id' AS column_name,
                COUNTIF(transaction_id IS NULL) AS null_count),

            STRUCT('Mandatory', 'date',
                COUNTIF(date IS NULL)),

            STRUCT('Mandatory', 'branch_id',
                COUNTIF(branch_id IS NULL)),

            STRUCT('Mandatory', 'branch_name',
                COUNTIF(branch_name IS NULL)),

            STRUCT('Mandatory', 'kota',
                COUNTIF(kota IS NULL)),

            STRUCT('Mandatory', 'provinsi',
                COUNTIF(provinsi IS NULL)),

            STRUCT('Mandatory', 'rating_cabang',
                COUNTIF(rating_cabang IS NULL)),

            STRUCT('Mandatory', 'customer_name',
                COUNTIF(customer_name IS NULL)),

            STRUCT('Mandatory', 'product_id',
                COUNTIF(product_id IS NULL)),

            STRUCT('Mandatory', 'product_name',
                COUNTIF(product_name IS NULL)),

            STRUCT('Mandatory', 'actual_price',
                COUNTIF(actual_price IS NULL)),

            STRUCT('Mandatory', 'discount_percentage',
                COUNTIF(discount_percentage IS NULL)),

            STRUCT('Mandatory', 'persentase_gross_laba',
                COUNTIF(persentase_gross_laba IS NULL)),

            STRUCT('Mandatory', 'nett_sales',
                COUNTIF(nett_sales IS NULL)),

            STRUCT('Mandatory', 'nett_profit',
                COUNTIF(nett_profit IS NULL)),

            STRUCT('Mandatory', 'rating_transaksi',
                COUNTIF(rating_transaksi IS NULL)),

            -- Business Categories (2)

            STRUCT('Business', 'branch_category',
                COUNTIF(branch_category IS NULL)),

            STRUCT('Business', 'product_category',
                COUNTIF(product_category IS NULL)),

            -- Financial Features (4)

            STRUCT('Financial', 'discount_amount',
                COUNTIF(discount_amount IS NULL)),

            STRUCT('Financial', 'gross_profit',
                COUNTIF(gross_profit IS NULL)),

            STRUCT('Financial', 'estimated_cogs',
                COUNTIF(estimated_cogs IS NULL)),

            STRUCT('Financial', 'profit_margin',
                COUNTIF(profit_margin IS NULL)),

            -- Temporal Features (8)

            STRUCT('Temporal', 'transaction_year',
                COUNTIF(transaction_year IS NULL)),

            STRUCT('Temporal', 'transaction_quarter',
                COUNTIF(transaction_quarter IS NULL)),

            STRUCT('Temporal', 'year_quarter',
                COUNTIF(year_quarter IS NULL)),

            STRUCT('Temporal', 'transaction_month',
                COUNTIF(transaction_month IS NULL)),

            STRUCT('Temporal', 'month_name',
                COUNTIF(month_name IS NULL)),

            STRUCT('Temporal', 'year_month',
                COUNTIF(year_month IS NULL)),

            STRUCT('Temporal', 'day_of_week',
                COUNTIF(day_of_week IS NULL)),

            STRUCT('Temporal', 'day_type',
                COUNTIF(day_type IS NULL)),

            -- Rating Features (3)

            STRUCT('Rating', 'rating_gap',
                COUNTIF(rating_gap IS NULL)),

            STRUCT('Rating', 'rating_gap_absolute',
                COUNTIF(rating_gap_absolute IS NULL)),

            STRUCT('Rating', 'rating_status',
                COUNTIF(rating_status IS NULL)),

            -- Inventory Features (7)

            STRUCT('Inventory', 'inventory_record_count',
                COUNTIF(inventory_record_count IS NULL)),

            STRUCT('Inventory', 'avg_stock',
                COUNTIF(avg_stock IS NULL)),

            STRUCT('Inventory', 'min_stock',
                COUNTIF(min_stock IS NULL)),

            STRUCT('Inventory', 'max_stock',
                COUNTIF(max_stock IS NULL)),

            STRUCT('Inventory', 'std_stock',
                COUNTIF(std_stock IS NULL)),

            STRUCT('Inventory', 'zero_stock_records',
                COUNTIF(zero_stock_records IS NULL)),

            STRUCT('Inventory', 'zero_stock_percentage',
                COUNTIF(zero_stock_percentage IS NULL))

        ] AS validation_results

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_analysis`
)

SELECT
    v.variable_group,
    v.column_name,
    total_records,

    total_records - v.null_count
        AS non_null_count,

    v.null_count,

    ROUND(
        SAFE_DIVIDE(v.null_count, total_records) * 100,
        4
    ) AS null_percentage,

    ROUND(
        SAFE_DIVIDE(
            total_records - v.null_count,
            total_records
        ) * 100,
        4
    ) AS completeness_percentage,

    CASE
        WHEN v.null_count = 0
            THEN 'Complete'

        WHEN v.variable_group = 'Inventory'
            THEN 'Review Inventory Coverage'

        ELSE 'Requires Investigation'

    END AS validation_status

FROM column_validation

CROSS JOIN UNNEST(validation_results) AS v

ORDER BY
    CASE v.variable_group
        WHEN 'Mandatory' THEN 1
        WHEN 'Business' THEN 2
        WHEN 'Financial' THEN 3
        WHEN 'Temporal' THEN 4
        WHEN 'Rating' THEN 5
        WHEN 'Inventory' THEN 6
    END,

    v.column_name;