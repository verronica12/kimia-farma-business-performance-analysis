-- Data Quality Assessment
-- 05B. Categorical Consistency

WITH categorical_data AS (

    SELECT
        'kf_kantor_cabang' AS table_name,
        'branch_category' AS column_name,
        branch_category AS category_value
    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_kantor_cabang`

    UNION ALL

    SELECT
        'kf_kantor_cabang',
        'kota',
        kota
    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_kantor_cabang`

    UNION ALL

    SELECT
        'kf_kantor_cabang',
        'provinsi',
        provinsi
    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_kantor_cabang`

    UNION ALL

    SELECT
        'kf_product',
        'product_category',
        product_category
    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_product`
)

SELECT
    table_name,
    column_name,
    LOWER(TRIM(category_value)) AS normalized_value,
    COUNT(DISTINCT category_value) AS spelling_variations,
    STRING_AGG(
        DISTINCT category_value, ' | '
        ORDER BY category_value
    ) AS original_values,
    COUNT(*) AS frequency
FROM
    categorical_data
GROUP BY
    table_name,
    column_name,
    normalized_value
ORDER BY
    table_name,
    column_name,
    spelling_variations DESC,
    frequency DESC;05B_Categorical_Consistency_Result