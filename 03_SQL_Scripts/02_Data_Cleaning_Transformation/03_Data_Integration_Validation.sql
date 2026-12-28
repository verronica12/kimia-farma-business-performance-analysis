-- Data Cleaning & Transformation
-- 03. Data Integration Validation

WITH integrated_data AS (
    SELECT
        t.transaction_id,
        b.branch_id AS matched_branch,
        p.product_id AS matched_product
    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_final_transaction` AS t
    LEFT JOIN
        `kimia-farma-business-analysis.kimia_farma.kf_kantor_cabang` AS b
    ON t.branch_id = b.branch_id
    LEFT JOIN
        `kimia-farma-business-analysis.kimia_farma.kf_product` AS p
    ON t.product_id = p.product_id
)

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT transaction_id) AS unique_transactions,
    COUNT(*) - COUNT(DISTINCT transaction_id)
        AS duplicate_transactions,
    COUNTIF(matched_branch IS NULL) AS unmatched_branches,
    COUNTIF(matched_product IS NULL) AS unmatched_products
FROM integrated_data;