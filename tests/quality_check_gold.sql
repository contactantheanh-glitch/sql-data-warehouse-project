/* 
===================================================================================
Quality Checks
===================================================================================
Script Purpose:
  This script performs quality checks to validate the integrity, consistency, and accuracy of the Gold Layer. These checks ensure:
  - Uniqueness of surrogate keys in dimension tables.
  - Referential integrity between fact and dimension tables.
  - Validation of relationships in the data model for analytical purposes.

Usage Notes:
  - Run these checks after data loading Silver Layer.
  - Investigate and resolve any discrepancies found during the checks.
====================================================================================
*/

-- Check if there are duplicates after join
SELECT cst_id, count(*) FROM (
SELECT
	ci.cst_id,
	ci.cst_key,
	ci.cst_firstname,
	ci.cst_lastname,
	ci.cst_marital_status,
	ci.cst_gndr,
	ci.cst_create_date,
	ca.bdate,
	ca.gen,
	la.cntry
FROM silver.crm_cust_info ci
LEFT JOIN silver.erp_cust_az12 ca
ON 			ci.cst_key = ca.cid
LEFT JOIN silver.erp_loc_a101 la
ON 			ci.cst_key = la.cid
)t GROUP BY cst_id
HAVING count(*) > 1 

-- Check qualty gold.dim_customers
SELECT DISTINCT gender FROM gold.dim_customers;
SELECT * FROM gold.dim_customers

-- Check if prd_key is unique
SELECT prd_key, count(*) FROM (
SELECT
	pn.prd_id,
	pn.cat_id,
	pn.prd_key,
	pn.prd_nm,
	pn.prd_cost,
	pn.prd_line,
	pn.prd_start_dt,
	pc.cat,
	pc.subcat,
	pc.maintenance
FROM silver.crm_prd_info pn
LEFT JOIN silver.erp_px_cat_g1v2 pc 
ON pn.cat_id = pc.id
WHERE prd_end_dt IS NULL -- Filter out all historical data
)t GROUP BY prd_key
HAVING count(*) > 1 

-- check quality gold.dim_products
SELECT * FROM gold.dim_products

-- check quality of gold.fact_sales
SELECT * FROM gold.fact_sales AS f

-- Foreign Key Integrity (Dimensions)
SELECT * FROM gold.fact_sales AS f
LEFT JOIN gold.dim_customers c 
ON c.customer_key = f.customer_key
LEFT JOIN gold.dim_products p
ON p.product_key = f.product_key
WHERE 
	 p.product_key IS null
