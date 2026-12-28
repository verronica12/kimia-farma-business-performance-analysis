-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- STEP   : Final Analytical Table Validation
-- FILE   : 09D. Feature Validation
-- =====================================================

-- 1. Recalculate Inventory Aggregation

WITH inventory_reference AS (
    SELECT
        branch_id,
        product_id,

        COUNT(*) AS expected_inventory_count,

        ROUND(AVG(opname_stock), 2)
            AS expected_avg_stock,

        MIN(opname_stock)
            AS expected_min_stock,

        MAX(opname_stock)
            AS expected_max_stock,

        ROUND(STDDEV_POP(opname_stock), 2)
            AS expected_std_stock,

        COUNTIF(opname_stock = 0)
            AS expected_zero_stock_records,

        ROUND(
            SAFE_DIVIDE(
                COUNTIF(opname_stock = 0),
                COUNT(*)
            ) * 100, 2
        ) AS expected_zero_stock_percentage

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_inventory`

    GROUP BY branch_id, product_id
),

-- 2. Compare Final Table with Original Data

validation AS (
    SELECT
        f.*,

        t.date AS raw_date,

        CAST(t.rating AS NUMERIC)
            AS raw_transaction_rating,

        CAST(b.rating AS NUMERIC)
            AS raw_branch_rating,

        i.expected_inventory_count,
        i.expected_avg_stock,
        i.expected_min_stock,
        i.expected_max_stock,
        i.expected_std_stock,
        i.expected_zero_stock_records,
        i.expected_zero_stock_percentage

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_analysis` AS f

    LEFT JOIN
        `kimia-farma-business-analysis.kimia_farma.kf_final_transaction` AS t
        ON f.transaction_id = t.transaction_id

    LEFT JOIN
        `kimia-farma-business-analysis.kimia_farma.kf_kantor_cabang` AS b
        ON t.branch_id = b.branch_id

    LEFT JOIN inventory_reference AS i
        ON t.branch_id = i.branch_id
        AND t.product_id = i.product_id
)

-- 3. Final Feature Validation

SELECT
    COUNT(*) AS total_transactions,

    -- Temporal Validation

    COUNTIF(
        date IS DISTINCT FROM raw_date
    ) AS raw_date_mismatches,

    COUNTIF(
        transaction_year IS DISTINCT FROM
            EXTRACT(YEAR FROM date)

        OR transaction_quarter IS DISTINCT FROM
            EXTRACT(QUARTER FROM date)

        OR transaction_month IS DISTINCT FROM
            EXTRACT(MONTH FROM date)

        OR year_month IS DISTINCT FROM
            DATE_TRUNC(date, MONTH)

        OR month_name IS DISTINCT FROM
            FORMAT_DATE('%B', date)

        OR year_quarter IS DISTINCT FROM
            CONCAT(
                CAST(EXTRACT(YEAR FROM date) AS STRING),
                '-Q',
                CAST(EXTRACT(QUARTER FROM date) AS STRING)
            )

        OR day_of_week IS DISTINCT FROM
            FORMAT_DATE('%A', date)

        OR day_type IS DISTINCT FROM
            CASE
                WHEN EXTRACT(DAYOFWEEK FROM date)
                    IN (1, 7)
                    THEN 'Weekend'
                ELSE 'Weekday'
            END

    ) AS invalid_temporal_features,

    COUNT(DISTINCT transaction_year)
        AS total_years,

    COUNT(DISTINCT year_quarter)
        AS total_quarters,

    COUNT(DISTINCT year_month)
        AS total_months,

    -- Rating Validation

    COUNTIF(
        rating_cabang IS DISTINCT FROM
            raw_branch_rating

        OR rating_transaksi IS DISTINCT FROM
            raw_transaction_rating
    ) AS raw_rating_mismatches,

    COUNTIF(
        rating_gap IS DISTINCT FROM
            rating_cabang - rating_transaksi

        OR rating_gap_absolute IS DISTINCT FROM
            ABS(rating_cabang - rating_transaksi)

        OR rating_status IS DISTINCT FROM
            CASE
                WHEN rating_transaksi < rating_cabang
                    THEN 'Below Branch Rating'
                WHEN rating_transaksi = rating_cabang
                    THEN 'Equal to Branch Rating'
                WHEN rating_transaksi > rating_cabang
                    THEN 'Above Branch Rating'
                ELSE 'Unknown'
            END
    ) AS invalid_rating_features,

    COUNTIF(
        rating_cabang NOT BETWEEN 0 AND 5
        OR rating_transaksi NOT BETWEEN 0 AND 5
        OR rating_gap NOT BETWEEN -5 AND 5
        OR rating_status = 'Unknown'
    ) AS invalid_rating_ranges,

    -- Inventory Coverage

    COUNTIF(inventory_record_count IS NOT NULL)
        AS matched_inventory_transactions,

    COUNTIF(inventory_record_count IS NULL)
        AS unmatched_inventory_transactions,

    COUNTIF(expected_inventory_count IS NULL)
        AS expected_unmatched_inventory,

    ROUND(
        SAFE_DIVIDE(
            COUNTIF(inventory_record_count IS NOT NULL),
            COUNT(*)
        ) * 100, 4
    ) AS inventory_coverage_percentage,

    COUNTIF(
        (inventory_record_count IS NULL)
        != (expected_inventory_count IS NULL)
    ) AS inventory_coverage_mismatches,

    -- Inventory Aggregation Validation

    COUNTIF(
        inventory_record_count IS DISTINCT FROM
            expected_inventory_count

        OR avg_stock IS DISTINCT FROM
            expected_avg_stock

        OR min_stock IS DISTINCT FROM
            expected_min_stock

        OR max_stock IS DISTINCT FROM
            expected_max_stock

        OR std_stock IS DISTINCT FROM
            expected_std_stock

        OR zero_stock_records IS DISTINCT FROM
            expected_zero_stock_records

        OR zero_stock_percentage IS DISTINCT FROM
            expected_zero_stock_percentage
    ) AS inventory_aggregation_mismatches,

    -- Inventory Range Validation

    COUNTIF(
        inventory_record_count IS NOT NULL
        AND (
            inventory_record_count <= 0
            OR min_stock < 0
            OR max_stock < min_stock
            OR avg_stock NOT BETWEEN min_stock AND max_stock
            OR std_stock < 0
            OR zero_stock_records < 0
            OR zero_stock_records > inventory_record_count
            OR zero_stock_percentage NOT BETWEEN 0 AND 100
        )
    ) AS invalid_inventory_ranges

FROM validation;