-- Data Quality Assessment
-- 06A. Numerical Range Assessment

WITH numerical_data AS (

    SELECT
        'kf_final_transaction' AS table_name,
        'price' AS column_name,
        CAST(price AS FLOAT64) AS column_value,
        1.0 AS lower_bound,
        CAST(NULL AS FLOAT64) AS upper_bound
    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_final_transaction`

    UNION ALL

    SELECT
        'kf_final_transaction',
        'discount_percentage',
        discount_percentage,
        0.0,
        1.0
    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_final_transaction`

    UNION ALL

    SELECT
        'kf_final_transaction',
        'rating',
        rating,
        0.0,
        5.0
    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_final_transaction`

    UNION ALL

    SELECT
        'kf_inventory',
        'opname_stock',
        CAST(opname_stock AS FLOAT64),
        0.0,
        NULL
    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_inventory`

    UNION ALL

    SELECT
        'kf_kantor_cabang',
        'rating',
        rating,
        0.0,
        5.0
    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_kantor_cabang`

    UNION ALL

    SELECT
        'kf_product',
        'price',
        CAST(price AS FLOAT64),
        1.0,
        NULL
    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_product`
)

SELECT
    table_name,
    column_name,
    COUNT(*) AS total_records,
    MIN(column_value) AS min_value,
    MAX(column_value) AS max_value,
    ROUND(AVG(column_value), 4) AS mean_value,
    ROUND(STDDEV(column_value), 4) AS std_dev,
    MIN(lower_bound) AS valid_minimum,
    MAX(upper_bound) AS valid_maximum,
    COUNTIF(
        column_value < lower_bound
        OR (
            upper_bound IS NOT NULL
            AND column_value > upper_bound
        )
        OR IS_NAN(column_value)
        OR IS_INF(column_value)
    ) AS invalid_records
FROM
    numerical_data
GROUP BY
    table_name,
    column_name
ORDER BY
    table_name,
    column_name;