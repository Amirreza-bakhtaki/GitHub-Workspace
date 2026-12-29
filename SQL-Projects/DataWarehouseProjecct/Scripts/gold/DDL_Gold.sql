/*
===============================================================================
DDL Script: Create Gold Views
===============================================================================
هدف اسکریپت:
این اسکریپت برای ایجاد نماها در لایه گلد طراحی شده است
لایه گلد شامل جداول نهایی اطلاعات توصیفی و جداول اطلاعات تراکنشی است که بر اساس ساختار ستاره‌ای سازمان‌دهی شده‌اند
هر نما با اعمال تغییرات لازم و ترکیب داده‌های موجود در لایه سیلور، مجموعه‌داده‌ای پاک‌سازی‌شده
غنی‌شده و آماده استفاده در تحلیل‌های کسب‌وکار تولید می‌کند
نحوه استفاده:
- این نماها را می‌توان مستقیماً برای انجام تحلیل‌های داده و تهیه گزارش‌های مدیریتی و کسب‌وکار مورد استفاده قرار داد
*/
-- =============================================================================
-- Create Dimension: gold.dim_customers
-- =============================================================================
IF OBJECT_ID('gold.dim_customers', 'V') IS NOT NULL
    DROP VIEW gold.dim_customers;
GO

CREATE VIEW gold.dim_customers AS
SELECT
    ROW_NUMBER() OVER (ORDER BY cst_id) AS customer_key,    --کلید جانشین
    ci.cst_id                           AS customer_id,
    ci.cst_key                          AS customer_number,
    ci.cst_firstname                    AS first_name,
    ci.cst_lastname                     AS last_name,
    la.cntry                            AS country,
    ci.cst_marital_status               AS marital_status,
    CASE
        WHEN ci.cst_gndr != 'n/a' THEN ci.cst_gndr -- سیستم مدیریت ارتباط با مشتری ، منبع اصلی و مرجع تعیین جنسیت است
        ELSE COALESCE(ca.gen, 'n/a')               -- در صورت در دسترس نبودن اطلاعات از داده‌های سیستم برنامه‌ریزی منابع سازمانی وارد میشود
    END                                 AS gender,
    ca.bdate                            AS birthdate,
    ci.cst_create_date                  AS create_date
FROM silver.crm_cust_info ci
LEFT JOIN silver.erp_cust_az12 ca
    ON ci.cst_key = ca.cid
LEFT JOIN silver.erp_loc_a101 la
    ON ci.cst_key = la.cid;
GO

-- =============================================================================
-- Create Dimension: gold.dim_products
-- =============================================================================
IF OBJECT_ID('gold.dim_products', 'V') IS NOT NULL
    DROP VIEW gold.dim_products;
GO

CREATE VIEW gold.dim_products AS
SELECT
    ROW_NUMBER() OVER (ORDER BY pn.prd_start_dt, pn.prd_key) AS product_key, -- کلید جانشین
    pn.prd_id       AS product_id,
    pn.prd_key      AS product_number,
    pn.prd_nm       AS product_name,
    pn.cat_id       AS category_id,
    pc.cat          AS category,
    pc.subcat       AS subcategory,
    pc.maintenance  AS maintenance,
    pn.prd_cost     AS cost,
    pn.prd_line     AS product_line,
    pn.prd_start_dt AS start_date
FROM silver.crm_prd_info pn
LEFT JOIN silver.erp_px_cat_g1v2 pc
    ON pn.cat_id = pc.id
WHERE pn.prd_end_dt IS NULL; -- تمام داده‌های تاریخی را فیلتر کرده و از مجموعه داده‌ها حذف کن
GO

-- =============================================================================
-- Create Fact Table: gold.fact_sales
-- =============================================================================
IF OBJECT_ID('gold.fact_sales', 'V') IS NOT NULL
    DROP VIEW gold.fact_sales;
GO

CREATE VIEW gold.fact_sales AS
SELECT
    sd.sls_ord_num  AS order_number,
    pr.product_key  AS product_key,
    cu.customer_key AS customer_key,
    sd.sls_order_dt AS order_date,
    sd.sls_ship_dt  AS shipping_date,
    sd.sls_due_dt   AS due_date,
    sd.sls_sales    AS sales_amount,
    sd.sls_quantity AS quantity,
    sd.sls_price    AS price
FROM silver.crm_sales_details sd
LEFT JOIN gold.dim_products pr
    ON sd.sls_prd_key = pr.product_number
LEFT JOIN gold.dim_customers cu
    ON sd.sls_cust_id = cu.customer_id;
GO