-- Data Quality Assessment
-- 07. Referential Integrity Assessment

SELECT
    'Transaction - Branch' AS relationship,
    'branch_id' AS foreign_key,
    COUNT(*) AS total_records,
    COUNTIF(b.branch_id IS NOT NULL) AS matched_records,
    COUNTIF(b.branch_id IS NULL) AS unmatched_records,
    ROUND(
        SAFE_DIVIDE(
            COUNTIF(b.branch_id IS NOT NULL),
            COUNT(*)
        ) * 100, 2
    ) AS integrity_percentage
FROM
    `kimia-farma-business-analysis.kimia_farma.kf_final_transaction` AS t
LEFT JOIN
    `kimia-farma-business-analysis.kimia_farma.kf_kantor_cabang` AS b
ON
    t.branch_id = b.branch_id

UNION ALL

SELECT
    'Transaction - Product',
    'product_id',
    COUNT(*),
    COUNTIF(p.product_id IS NOT NULL),
    COUNTIF(p.product_id IS NULL),
    ROUND(
        SAFE_DIVIDE(
            COUNTIF(p.product_id IS NOT NULL),
            COUNT(*)
        ) * 100, 2
    )
FROM
    `kimia-farma-business-analysis.kimia_farma.kf_final_transaction` AS t
LEFT JOIN
    `kimia-farma-business-analysis.kimia_farma.kf_product` AS p
ON
    t.product_id = p.product_id

UNION ALL

SELECT
    'Inventory - Branch',
    'branch_id',
    COUNT(*),
    COUNTIF(b.branch_id IS NOT NULL),
    COUNTIF(b.branch_id IS NULL),
    ROUND(
        SAFE_DIVIDE(
            COUNTIF(b.branch_id IS NOT NULL),
            COUNT(*)
        ) * 100, 2
    )
FROM
    `kimia-farma-business-analysis.kimia_farma.kf_inventory` AS i
LEFT JOIN
    `kimia-farma-business-analysis.kimia_farma.kf_kantor_cabang` AS b
ON
    i.branch_id = b.branch_id

UNION ALL

SELECT
    'Inventory - Product',
    'product_id',
    COUNT(*),
    COUNTIF(p.product_id IS NOT NULL),
    COUNTIF(p.product_id IS NULL),
    ROUND(
        SAFE_DIVIDE(
            COUNTIF(p.product_id IS NOT NULL),
            COUNT(*)
        ) * 100, 2
    )
FROM
    `kimia-farma-business-analysis.kimia_farma.kf_inventory` AS i
LEFT JOIN
    `kimia-farma-business-analysis.kimia_farma.kf_product` AS p
ON
    i.product_id = p.product_id;