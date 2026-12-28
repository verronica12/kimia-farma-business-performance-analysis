-- Data Cleaning & Transformation
-- 02. Data Integration

SELECT
    t.transaction_id,
    t.date AS transaction_date,
    t.branch_id,
    b.branch_category,
    b.branch_name,
    b.kota AS city,
    b.provinsi AS province,
    b.rating AS branch_rating,
    t.customer_name,
    t.product_id,
    p.product_name,
    p.product_category,
    t.price AS actual_price,
    t.discount_percentage,
    t.rating AS transaction_rating

FROM
    `kimia-farma-business-analysis.kimia_farma.kf_final_transaction` AS t

LEFT JOIN
    `kimia-farma-business-analysis.kimia_farma.kf_kantor_cabang` AS b
ON
    t.branch_id = b.branch_id

LEFT JOIN
    `kimia-farma-business-analysis.kimia_farma.kf_product` AS p
ON
    t.product_id = p.product_id;