-- Data Quality Assessment
-- 03. Missing Values Assessment

SELECT
    'kf_final_transaction' AS table_name,
    COUNT(*) AS total_rows,
    COUNTIF(transaction_id IS NULL) AS transaction_id_null,
    COUNTIF(date IS NULL) AS date_null,
    COUNTIF(branch_id IS NULL) AS branch_id_null,
    COUNTIF(customer_name IS NULL) AS customer_name_null,
    COUNTIF(product_id IS NULL) AS product_id_null,
    COUNTIF(price IS NULL) AS price_null,
    COUNTIF(discount_percentage IS NULL) AS discount_null,
    COUNTIF(rating IS NULL) AS rating_null
FROM
    `kimia-farma-business-analysis.kimia_farma.kf_final_transaction`;