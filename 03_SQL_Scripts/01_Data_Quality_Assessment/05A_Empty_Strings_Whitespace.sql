-- Data Quality Assessment
-- 05A. Empty Strings and Whitespace

WITH text_columns AS (

    SELECT
        'kf_final_transaction' AS table_name,
        col.column_name,
        col.column_value
    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_final_transaction`,
        UNNEST([
            STRUCT('transaction_id' AS column_name, transaction_id AS column_value),
            STRUCT('customer_name', customer_name),
            STRUCT('product_id', product_id)
        ]) AS col

    UNION ALL

    SELECT
        'kf_inventory',
        col.column_name,
        col.column_value
    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_inventory`,
        UNNEST([
            STRUCT('Inventory_ID' AS column_name, Inventory_ID AS column_value),
            STRUCT('product_id', product_id),
            STRUCT('product_name', product_name)
        ]) AS col

    UNION ALL

    SELECT
        'kf_kantor_cabang',
        col.column_name,
        col.column_value
    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_kantor_cabang`,
        UNNEST([
            STRUCT('branch_category' AS column_name, branch_category AS column_value),
            STRUCT('branch_name', branch_name),
            STRUCT('kota', kota),
            STRUCT('provinsi', provinsi)
        ]) AS col

    UNION ALL

    SELECT
        'kf_product',
        col.column_name,
        col.column_value
    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_product`,
        UNNEST([
            STRUCT('product_id' AS column_name, product_id AS column_value),
            STRUCT('product_name', product_name),
            STRUCT('product_category', product_category)
        ]) AS col
)

SELECT
    table_name,
    column_name,
    COUNT(*) AS total_rows,
    COUNTIF(TRIM(column_value) = '') AS empty_strings,
    COUNTIF(column_value != TRIM(column_value)) AS extra_whitespace
FROM
    text_columns
GROUP BY
    table_name,
    column_name
ORDER BY
    table_name,
    column_name;