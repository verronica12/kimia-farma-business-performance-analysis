-- Data Quality Assessment
-- 03B. Missing Values - Inventory

SELECT
    'kf_inventory' AS table_name,
    COUNT(*) AS total_rows,
    COUNTIF(Inventory_ID IS NULL) AS inventory_id_null,
    COUNTIF(branch_id IS NULL) AS branch_id_null,
    COUNTIF(product_id IS NULL) AS product_id_null,
    COUNTIF(product_name IS NULL) AS product_name_null,
    COUNTIF(opname_stock IS NULL) AS opname_stock_null
FROM
    `kimia-farma-business-analysis.kimia_farma.kf_inventory`;