-- Data Quality Assessment
-- 02. Data Schema Validation

SELECT
    table_name,
    ordinal_position,
    column_name,
    data_type,
    is_nullable
FROM
    `kimia-farma-business-analysis.kimia_farma.INFORMATION_SCHEMA.COLUMNS`
WHERE
    table_name IN (
        'kf_final_transaction',
        'kf_inventory',
        'kf_kantor_cabang',
        'kf_product'
    )
ORDER BY
    table_name,
    ordinal_position;