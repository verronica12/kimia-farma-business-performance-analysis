-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- STEP   : Exploratory Data Analysis
-- FILE   : 08A. Inventory Performance
-- =====================================================

WITH inventory_data AS (

    SELECT
        i.Inventory_ID AS inventory_id,
        i.branch_id,
        i.product_id,
        i.opname_stock,
        p.product_name,
        p.product_category,
        b.branch_name,
        b.branch_category,
        b.provinsi,

        CASE
            WHEN i.opname_stock = 0
                THEN 'Zero Stock'
            WHEN i.opname_stock <= 20
                THEN 'Low Stock'
            WHEN i.opname_stock <= 50
                THEN 'Moderate Stock'
            ELSE 'High Stock'
        END AS stock_level

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_inventory` i

    LEFT JOIN
        `kimia-farma-business-analysis.kimia_farma.kf_product` p
        ON i.product_id = p.product_id

    LEFT JOIN
        `kimia-farma-business-analysis.kimia_farma.kf_kantor_cabang` b
        ON i.branch_id = b.branch_id
),

inventory_groups AS (

    SELECT
        i.*,
        g.analysis_type,
        g.analysis_group,
        g.group_name

    FROM inventory_data i

    CROSS JOIN UNNEST([

        STRUCT(
            'Overall' AS analysis_type,
            'All Inventory' AS analysis_group,
            'All Inventory' AS group_name
        ),

        STRUCT(
            'Stock Level',
            stock_level,
            stock_level
        ),

        STRUCT(
            'Product',
            product_id,
            product_name
        ),

        STRUCT(
            'Product Category',
            product_category,
            product_category
        ),

        STRUCT(
            'Branch',
            CAST(branch_id AS STRING),
            branch_name
        ),

        STRUCT(
            'Branch Category',
            branch_category,
            branch_category
        ),

        STRUCT(
            'Province',
            provinsi,
            provinsi
        )

    ]) AS g
),

inventory_summary AS (

    SELECT
        analysis_type,
        analysis_group,
        group_name,

        -- Inventory Coverage

        COUNT(*) AS total_inventory_records,

        COUNT(DISTINCT inventory_id)
            AS unique_inventory_records,

        COUNT(DISTINCT branch_id)
            AS total_branches,

        COUNT(DISTINCT product_id)
            AS total_products,

        COUNT(DISTINCT TO_JSON_STRING(
            STRUCT(branch_id, product_id)
        )) AS total_branch_product_combinations,

        -- Stock Statistics

        AVG(opname_stock)
            AS average_stock,

        MIN(opname_stock)
            AS minimum_stock,

        MAX(opname_stock)
            AS maximum_stock,

        STDDEV_POP(opname_stock)
            AS stock_stddev,

        -- Stock Classification

        COUNTIF(opname_stock = 0)
            AS zero_stock_records,

        COUNTIF(opname_stock BETWEEN 1 AND 20)
            AS low_stock_records,

        COUNTIF(opname_stock BETWEEN 21 AND 50)
            AS moderate_stock_records,

        COUNTIF(opname_stock > 50)
            AS high_stock_records

    FROM inventory_groups

    GROUP BY
        analysis_type,
        analysis_group,
        group_name
),

inventory_comparison AS (

    SELECT
        *,

        SAFE_DIVIDE(
            zero_stock_records,
            total_inventory_records
        ) * 100 AS zero_stock_rate,

        SAFE_DIVIDE(
            SUM(zero_stock_records) OVER (
                PARTITION BY analysis_type
            ),
            SUM(total_inventory_records) OVER (
                PARTITION BY analysis_type
            )
        ) * 100 AS benchmark_zero_stock_rate

    FROM inventory_summary
)

SELECT
    analysis_type,
    analysis_group,
    group_name,

    total_inventory_records,
    unique_inventory_records,
    total_branches,
    total_products,
    total_branch_product_combinations,

    ROUND(average_stock, 2)
        AS average_stock,

    minimum_stock,
    maximum_stock,

    ROUND(stock_stddev, 2)
        AS stock_stddev,

    zero_stock_records,
    low_stock_records,
    moderate_stock_records,
    high_stock_records,

    -- Stock Level Distribution

    ROUND(zero_stock_rate, 4)
        AS zero_stock_percentage,

    ROUND(
        SAFE_DIVIDE(
            low_stock_records,
            total_inventory_records
        ) * 100, 2
    ) AS low_stock_percentage,

    ROUND(
        SAFE_DIVIDE(
            moderate_stock_records,
            total_inventory_records
        ) * 100, 2
    ) AS moderate_stock_percentage,

    ROUND(
        SAFE_DIVIDE(
            high_stock_records,
            total_inventory_records
        ) * 100, 2
    ) AS high_stock_percentage,

    -- Benchmark Comparison

    ROUND(benchmark_zero_stock_rate, 4)
        AS benchmark_zero_stock_percentage,

    ROUND(
        SAFE_DIVIDE(
            zero_stock_rate,
            benchmark_zero_stock_rate
        ) * 100, 2
    ) AS zero_stock_index,

    ROUND(
        SAFE_DIVIDE(
            total_inventory_records,
            SUM(total_inventory_records) OVER (
                PARTITION BY analysis_type
            )
        ) * 100, 4
    ) AS inventory_record_contribution,

    ROUND(
        SAFE_DIVIDE(
            zero_stock_records,
            SUM(zero_stock_records) OVER (
                PARTITION BY analysis_type
            )
        ) * 100, 4
    ) AS zero_stock_contribution,

    -- Rankings

    DENSE_RANK() OVER (
        PARTITION BY analysis_type
        ORDER BY zero_stock_rate DESC
    ) AS zero_stock_rate_rank,

    DENSE_RANK() OVER (
        PARTITION BY analysis_type
        ORDER BY zero_stock_records DESC
    ) AS zero_stock_count_rank,

    CASE
        WHEN zero_stock_records = 0
            THEN 'No Recorded Zero Stock'

        WHEN zero_stock_rate > benchmark_zero_stock_rate
            THEN 'Priority Review'

        ELSE 'Monitor'

    END AS inventory_status

FROM inventory_comparison

ORDER BY
    analysis_type,
    zero_stock_rate_rank,
    analysis_group;