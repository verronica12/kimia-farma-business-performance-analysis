-- Data Quality Assessment
-- 04. Duplicate Values Assessment

SELECT
    'kf_final_transaction' AS table_name,
    'transaction_id' AS key_column,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT transaction_id) AS unique_keys,
    COUNT(*) - COUNT(DISTINCT transaction_id) AS duplicate_keys,
    COUNT(*) - COUNT(DISTINCT TO_JSON_STRING(t)) AS duplicate_rows
FROM
    `kimia-farma-business-analysis.kimia_farma.kf_final_transaction` AS t

UNION ALL

SELECT
    'kf_inventory',
    'Inventory_ID',
    COUNT(*),
    COUNT(DISTINCT Inventory_ID),
    COUNT(*) - COUNT(DISTINCT Inventory_ID),
    COUNT(*) - COUNT(DISTINCT TO_JSON_STRING(t))
FROM
    `kimia-farma-business-analysis.kimia_farma.kf_inventory` AS t

UNION ALL

SELECT
    'kf_kantor_cabang',
    'branch_id',
    COUNT(*),
    COUNT(DISTINCT branch_id),
    COUNT(*) - COUNT(DISTINCT branch_id),
    COUNT(*) - COUNT(DISTINCT TO_JSON_STRING(t))
FROM
    `kimia-farma-business-analysis.kimia_farma.kf_kantor_cabang` AS t

UNION ALL

SELECT
    'kf_product',
    'product_id',
    COUNT(*),
    COUNT(DISTINCT product_id),
    COUNT(*) - COUNT(DISTINCT product_id),
    COUNT(*) - COUNT(DISTINCT TO_JSON_STRING(t))
FROM
    `kimia-farma-business-analysis.kimia_farma.kf_product` AS t

ORDER BY total_rows DESC;