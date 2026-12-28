-- Data Quality Assessment
-- 03C. Missing Values - Kantor Cabang

SELECT
    'kf_kantor_cabang' AS table_name,
    COUNT(*) AS total_rows,
    COUNTIF(branch_id IS NULL) AS branch_id_null,
    COUNTIF(branch_category IS NULL) AS branch_category_null,
    COUNTIF(branch_name IS NULL) AS branch_name_null,
    COUNTIF(kota IS NULL) AS kota_null,
    COUNTIF(provinsi IS NULL) AS provinsi_null,
    COUNTIF(rating IS NULL) AS rating_null
FROM
    `kimia-farma-business-analysis.kimia_farma.kf_kantor_cabang`;