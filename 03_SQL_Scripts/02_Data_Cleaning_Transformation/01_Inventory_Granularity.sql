-- Data Cleaning & Transformation
-- 01. Inventory Granularity Assessment

WITH inventory_granularity AS (
    SELECT
        branch_id,
        product_id,
        COUNT(*) AS records_per_combination
    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_inventory`
    GROUP BY
        branch_id,
        product_id
)

SELECT
    records_per_combination,
    COUNT(*) AS total_combinations,
    SUM(records_per_combination) AS total_inventory_records
FROM
    inventory_granularity
GROUP BY
    records_per_combination
ORDER BY
    records_per_combination;