-- Data Quality Assessment
-- 05C. Cross-table Consistency

SELECT
    'Product Name Consistency' AS assessment,
    'Inventory vs Product' AS comparison,
    COUNT(*) AS matched_records,
    COUNTIF(
        LOWER(TRIM(i.product_name)) =
        LOWER(TRIM(p.product_name))
    ) AS consistent_records,
    COUNTIF(
        LOWER(TRIM(i.product_name)) !=
        LOWER(TRIM(p.product_name))
    ) AS inconsistent_records,
    ROUND(
        SAFE_DIVIDE(
            COUNTIF(
                LOWER(TRIM(i.product_name)) =
                LOWER(TRIM(p.product_name))
            ),
            COUNT(*)
        ) * 100, 2
    ) AS consistency_percentage
FROM
    `kimia-farma-business-analysis.kimia_farma.kf_inventory` AS i
INNER JOIN
    `kimia-farma-business-analysis.kimia_farma.kf_product` AS p
ON
    i.product_id = p.product_id

UNION ALL

SELECT
    'Product Price Consistency',
    'Transaction vs Product',
    COUNT(*),
    COUNTIF(t.price = p.price),
    COUNTIF(t.price != p.price),
    ROUND(
        SAFE_DIVIDE(
            COUNTIF(t.price = p.price),
            COUNT(*)
        ) * 100, 2
    )
FROM
    `kimia-farma-business-analysis.kimia_farma.kf_final_transaction` AS t
INNER JOIN
    `kimia-farma-business-analysis.kimia_farma.kf_product` AS p
ON
    t.product_id = p.product_id;