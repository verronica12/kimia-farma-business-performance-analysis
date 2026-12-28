-- Data Quality Assessment
-- 03D. Missing Values - Product

SELECT
    'kf_product' AS table_name,
    COUNT(*) AS total_rows,
    COUNTIF(product_id IS NULL) AS product_id_null,
    COUNTIF(product_name IS NULL) AS product_name_null,
    COUNTIF(product_category IS NULL) AS product_category_null,
    COUNTIF(price IS NULL) AS price_null
FROM
    `kimia-farma-business-analysis.kimia_farma.kf_product`;