-- Data Cleaning & Transformation
-- 04B. Inventory Aggregation Validation

WITH inventory_aggregated AS (
    SELECT
        branch_id,
        product_id,
        COUNT(*) AS inventory_record_count,
        AVG(opname_stock) AS avg_stock,
        MIN(opname_stock) AS min_stock,
        MAX(opname_stock) AS max_stock,
        COUNTIF(opname_stock = 0) AS zero_stock_records

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_inventory`

    GROUP BY
        branch_id,
        product_id
)

SELECT
    COUNT(*) AS total_aggregated_records,

    COUNT(
        DISTINCT TO_JSON_STRING(
            STRUCT(branch_id, product_id)
        )
    ) AS unique_combinations,

    COUNT(*) - COUNT(
        DISTINCT TO_JSON_STRING(
            STRUCT(branch_id, product_id)
        )
    ) AS duplicate_combinations,

    SUM(inventory_record_count) AS total_original_records,

    ROUND(
        AVG(inventory_record_count), 4
    ) AS avg_records_per_combination,

    SUM(zero_stock_records) AS total_zero_stock_records,

    ROUND(
        SAFE_DIVIDE(
            SUM(zero_stock_records),
            SUM(inventory_record_count)
        ) * 100, 4
    ) AS zero_stock_percentage,

    COUNTIF(
        avg_stock < min_stock
        OR avg_stock > max_stock
    ) AS invalid_aggregations

FROM
    inventory_aggregated;