-- Data Cleaning & Transformation
-- 04A. Inventory Aggregation

SELECT
    branch_id,
    product_id,

    COUNT(*) AS inventory_record_count,

    ROUND(AVG(opname_stock), 2) AS avg_stock,

    MIN(opname_stock) AS min_stock,

    MAX(opname_stock) AS max_stock,

    ROUND(STDDEV_POP(opname_stock), 2) AS std_stock,

    COUNTIF(opname_stock = 0) AS zero_stock_records,

    ROUND(
        SAFE_DIVIDE(
            COUNTIF(opname_stock = 0),
            COUNT(*)
        ) * 100, 2
    ) AS zero_stock_percentage

FROM
    `kimia-farma-business-analysis.kimia_farma.kf_inventory`

GROUP BY
    branch_id,
    product_id

ORDER BY
    branch_id,
    product_id;