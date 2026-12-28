-- =====================================================
-- PROJECT: Kimia Farma Business Performance Analysis
-- PERIOD : 2020-2023
-- STEP   : Data Cleaning & Transformation
-- FILE   : 08. Create Final Analytical Table
-- =====================================================

CREATE OR REPLACE TABLE
    `kimia-farma-business-analysis.kimia_farma.kf_analysis`

AS

-- 1. Inventory Aggregation

WITH inventory_aggregated AS (
    SELECT
        branch_id,
        product_id,

        COUNT(*) AS inventory_record_count,

        ROUND(AVG(opname_stock), 2)
            AS avg_stock,

        MIN(opname_stock) AS min_stock,

        MAX(opname_stock) AS max_stock,

        ROUND(STDDEV_POP(opname_stock), 2)
            AS std_stock,

        COUNTIF(opname_stock = 0)
            AS zero_stock_records,

        ROUND(
            SAFE_DIVIDE(
                COUNTIF(opname_stock = 0),
                COUNT(*)
            ) * 100, 2
        ) AS zero_stock_percentage

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_inventory`

    GROUP BY
        branch_id,
        product_id
),

-- 2. Data Integration

integrated_data AS (
    SELECT
        t.transaction_id,
        t.date,
        t.branch_id,
        b.branch_name,
        b.kota,
        b.provinsi,

        CAST(b.rating AS NUMERIC)
            AS rating_cabang,

        t.customer_name,
        t.product_id,
        p.product_name,

        CAST(t.price AS NUMERIC)
            AS actual_price,

        CAST(t.discount_percentage AS NUMERIC)
            AS discount_percentage,

        CAST(t.rating AS NUMERIC)
            AS rating_transaksi,

        b.branch_category,
        p.product_category,

        i.inventory_record_count,
        i.avg_stock,
        i.min_stock,
        i.max_stock,
        i.std_stock,
        i.zero_stock_records,
        i.zero_stock_percentage

    FROM
        `kimia-farma-business-analysis.kimia_farma.kf_final_transaction` AS t

    LEFT JOIN
        `kimia-farma-business-analysis.kimia_farma.kf_kantor_cabang` AS b
    ON
        t.branch_id = b.branch_id

    LEFT JOIN
        `kimia-farma-business-analysis.kimia_farma.kf_product` AS p
    ON
        t.product_id = p.product_id

    LEFT JOIN inventory_aggregated AS i
    ON
        t.branch_id = i.branch_id
        AND t.product_id = i.product_id
),

-- 3. Gross Profit Classification

profit_classification AS (
    SELECT
        *,

        CASE
            WHEN actual_price <= 50000
                THEN NUMERIC '0.10'

            WHEN actual_price <= 100000
                THEN NUMERIC '0.15'

            WHEN actual_price <= 300000
                THEN NUMERIC '0.20'

            WHEN actual_price <= 500000
                THEN NUMERIC '0.25'

            ELSE NUMERIC '0.30'

        END AS persentase_gross_laba

    FROM integrated_data
),

-- 4. Financial Feature Engineering

financial_features AS (
    SELECT
        *,

        actual_price * discount_percentage
            AS discount_amount,

        actual_price * persentase_gross_laba
            AS gross_profit,

        actual_price * (1 - persentase_gross_laba)
            AS estimated_cogs,

        actual_price * (1 - discount_percentage)
            AS nett_sales

    FROM profit_classification
),

-- 5. Temporal and Rating Features

additional_features AS (
    SELECT
        *,

        nett_sales - estimated_cogs
            AS nett_profit,

        SAFE_DIVIDE(
            nett_sales - estimated_cogs,
            nett_sales
        ) AS profit_margin,

        -- Temporal Features

        EXTRACT(YEAR FROM date)
            AS transaction_year,

        EXTRACT(QUARTER FROM date)
            AS transaction_quarter,

        CONCAT(
            CAST(EXTRACT(YEAR FROM date) AS STRING),
            '-Q',
            CAST(EXTRACT(QUARTER FROM date) AS STRING)
        ) AS year_quarter,

        EXTRACT(MONTH FROM date)
            AS transaction_month,

        FORMAT_DATE('%B', date)
            AS month_name,

        DATE_TRUNC(date, MONTH)
            AS year_month,

        FORMAT_DATE('%A', date)
            AS day_of_week,

        CASE
            WHEN EXTRACT(DAYOFWEEK FROM date) IN (1, 7)
                THEN 'Weekend'
            ELSE 'Weekday'
        END AS day_type,

        -- Rating Features

        rating_cabang - rating_transaksi
            AS rating_gap,

        ABS(rating_cabang - rating_transaksi)
            AS rating_gap_absolute,

        CASE
            WHEN rating_transaksi < rating_cabang
                THEN 'Below Branch Rating'

            WHEN rating_transaksi = rating_cabang
                THEN 'Equal to Branch Rating'

            WHEN rating_transaksi > rating_cabang
                THEN 'Above Branch Rating'

            ELSE 'Unknown'
        END AS rating_status

    FROM financial_features
)

-- 6. Final Analytical Table

SELECT

    -- Mandatory Columns (16)

    transaction_id,
    date,
    branch_id,
    branch_name,
    kota,
    provinsi,
    rating_cabang,
    customer_name,
    product_id,
    product_name,
    actual_price,
    discount_percentage,
    persentase_gross_laba,
    nett_sales,
    nett_profit,
    rating_transaksi,

    -- Business Categories (2)

    branch_category,
    product_category,

    -- Additional Financial Features (4)

    discount_amount,
    gross_profit,
    estimated_cogs,
    profit_margin,

    -- Temporal Features (8)

    transaction_year,
    transaction_quarter,
    year_quarter,
    transaction_month,
    month_name,
    year_month,
    day_of_week,
    day_type,

    -- Rating Features (3)

    rating_gap,
    rating_gap_absolute,
    rating_status,

    -- Inventory Features (7)

    inventory_record_count,
    avg_stock,
    min_stock,
    max_stock,
    std_stock,
    zero_stock_records,
    zero_stock_percentage

FROM additional_features;