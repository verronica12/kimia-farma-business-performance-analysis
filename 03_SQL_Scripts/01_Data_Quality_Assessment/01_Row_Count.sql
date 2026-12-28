-- Data Quality Assessment
-- 01. Row Count

SELECT
    'kf_final_transaction' AS table_name,
    COUNT(*) AS total_rows
FROM `kimia-farma-business-analysis.kimia_farma.kf_final_transaction`

UNION ALL

SELECT
    'kf_inventory',
    COUNT(*)
FROM `kimia-farma-business-analysis.kimia_farma.kf_inventory`

UNION ALL

SELECT
    'kf_kantor_cabang',
    COUNT(*)
FROM `kimia-farma-business-analysis.kimia_farma.kf_kantor_cabang`

UNION ALL

SELECT
    'kf_product',
    COUNT(*)
FROM `kimia-farma-business-analysis.kimia_farma.kf_product`

ORDER BY total_rows DESC;