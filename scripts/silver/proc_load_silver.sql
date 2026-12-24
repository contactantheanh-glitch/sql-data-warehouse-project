/*
======================================================================================
Stored Procedure: Load Silver Layer (Bronze -> Silver)
======================================================================================
Script Purpose:
  This stored procedure performs the ETL (Extract, Transform, Load) process to populate the
  'silver' schema tables from the 'bronze' schema.
  Actions Performed:
    - Truncates Silver Tables
    - Insert transformed and cleansed data from Bronze into Silver Tables.

  Parameters:
    None.
    This stored procedure does not accept any parameters or return any values.

  Usage Example:
    EXEC Silver.load_silver;
  =====================================================================================
*/

CREATE OR ALTER PROCEDURE silver.load_silver AS 
begin
	DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME;
	BEGIN try
		SET @batch_start_time = getdate();
		PRINT '=======================================================';
		PRINT 'Loading Silver Layer'
		PRINT '=======================================================';

		PRINT '-------------------------------------------------------';
		PRINT 'Loading CRM Tables';
		PRINT '-------------------------------------------------------';
		
		-- Loading silver.erp_px_cat_g1v2
		SET @start_time = getdate();
		PRINT '>> Truncating Table: silver.erp_px_cat_g1v2';
		TRUNCATE TABLE silver.erp_px_cat_g1v2;
		INSERT INTO silver.erp_px_cat_g1v2 (id, cat, subcat, maintenance)
		SELECT
			id,
			cat, 
			subcat,
			maintenance
		FROM bronze.erp_px_cat_g1v2;
		SET @end_time = getdate();
		PRINT '>> Load Duration: ' + cast(datediff(SECOND, @start_time, @end_time) AS nvarchar) + ' seconds';
		PRINT '>> ------------';
		
		-- Loading silver.erp_loc_a101
		SET @start_time = getdate();
		PRINT '>> Truncating Table: silver.erp_loc_a101';
		TRUNCATE TABLE silver.erp_loc_a101;
		INSERT INTO silver.erp_loc_a101 (cid, cntry)
		SELECT
		replace(cid, '-', '') cid,
		CASE WHEN trim(cntry) = 'DE' THEN 'Germany'
			WHEN trim(cntry) IN ('US', 'USA') THEN 'United States'
			WHEN trim(cntry) = '' OR cntry IS NULL THEN 'n/a'
			ELSE trim(cntry)
		END AS cntry
		FROM bronze.erp_loc_a101;
		SET @end_time = getdate();
		PRINT '>> Load Duration: ' + cast(datediff(SECOND, @start_time, @end_time) AS nvarchar) + ' seconds';
		PRINT '>> ------------';
		
		-- Loading silver.erp_cust_az12
		SET @start_time = getdate();
		PRINT '>> Truncating Table: silver.erp_cust_az12';
		TRUNCATE TABLE silver.erp_cust_az12;
		INSERT INTO silver.erp_cust_az12 (cid, bdate, gen)
		SELECT
		CASE WHEN cid LIKE 'NAS%' THEN substring(cid, 4, len(cid))
			ELSE cid
		END cid,
		CASE WHEN bdate > getdate() THEN NULL
			ELSE bdate 
		END AS bdate,
		CASE WHEN upper(trim(gen)) IN ('F', 'FEMALE') THEN 'Female'
			WHEN upper(trim(gen)) IN ('M', 'MALE') THEN 'Male'
			ELSE 'n/a'
		END AS gen
		FROM bronze.erp_cust_az12;
		SET @end_time = getdate();
		PRINT '>> Load Duration: ' + cast(datediff(SECOND, @start_time, @end_time) AS nvarchar) + ' seconds';
		PRINT '>> ------------';
		
		-- Loading silver.crm_sales_details
		SET @start_time = getdate();
		PRINT '>> Truncating Table: silver.crm_sales_details';
		TRUNCATE TABLE silver.crm_sales_details;
		INSERT INTO silver.crm_sales_details (
			sls_order_num,
		    sls_prd_key,
		    sls_cust_id,
		    sls_order_dt,
		    sls_ship_dt,
		    sls_due_dt,
		    sls_sales,
		    sls_quantity,
		    sls_price
		)
		SELECT
		    sls_order_num,
		    sls_prd_key,
		    sls_cust_id,
		    CASE WHEN sls_order_dt = 0 OR len(sls_order_dt) != 8 THEN NULL
		    	 ELSE CAST(cast(sls_order_dt AS varchar) AS date)
		    END AS sls_order_dt,
		    CASE WHEN sls_ship_dt = 0 OR len(sls_ship_dt) != 8 THEN NULL
		    	 ELSE CAST(cast(sls_ship_dt AS varchar) AS date)
		    END AS sls_ship_dt,
		    CASE WHEN sls_due_dt = 0 OR len(sls_due_dt) != 8 THEN NULL
		    	 ELSE CAST(cast(sls_due_dt AS varchar) AS date)
		    END AS sls_due_dt,
		    CASE WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity * abs(sls_price)
				THEN sls_quantity * abs(sls_price)
			ELSE sls_sales
		END AS sls_sales, -- Recalculate sales if original value is missing or incorrect
		    sls_quantity,
		    CASE WHEN sls_price IS NULL OR sls_price <=0
				THEN sls_sales / nullif(sls_quantity, 0)
			ELSE sls_price
		END AS sls_price -- Derive price if original value is invalid
		FROM bronze.crm_sales_details;
		SET @end_time = getdate();
		PRINT '>> Load Duration: ' + cast(datediff(SECOND, @start_time, @end_time) AS nvarchar) + ' seconds';
		PRINT '>> ------------';
		
		-- Loading silver.crm_prd_info
		SET @start_time = getdate();
		PRINT '>> Truncating Table: silver.crm_prd_info';
		TRUNCATE TABLE silver.crm_prd_info;
		INSERT INTO silver.crm_prd_info (
			prd_id, 
			cat_id,
			prd_key,
			prd_nm,
			prd_cost,
			prd_line,
			prd_start_dt,
			prd_end_dt
		)
		SELECT 
			prd_id,
			replace(substring(prd_key, 1, 5), '-', '_') AS cat_id, -- Extract category ID
			substring(prd_key, 7, len(prd_key)) AS prd_key, -- Extract product key
			prd_nm,
			isnull(prd_cost, 0) AS prd_cost,
			CASE WHEN upper(trim(prd_line)) = 'M' THEN 'Mountain'
				 WHEN upper(trim(prd_line)) = 'R' THEN 'Road'
				 WHEN upper(trim(prd_line)) = 'S' THEN 'Other Sales'
				 WHEN upper(trim(prd_line)) = 'T' THEN 'Touring'
				 ELSE 'n/a'
			END AS prd_line, -- Map product line codes to descriptive values
			CAST(prd_start_dt AS date) AS prd_start_dt,
			CAST(lead(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt) - 1 AS date
			) AS prd_end_dt -- Calculate end date as one day before the next start date
		FROM bronze.crm_prd_info;
		SET @end_time = getdate();
		PRINT '>> Load Duration: ' + cast(datediff(SECOND, @start_time, @end_time) AS nvarchar) + ' seconds';
		PRINT '>> ------------';
		
		-- Loading silver.crm_cust_info
		SET @start_time = getdate();
		PRINT '>> Truncating Table: silver.crm_cust_info';
		TRUNCATE TABLE silver.crm_cust_info;
		INSERT INTO silver.crm_cust_info (
			cst_id,
			cst_key,
			cst_firstname,
			cst_lastname,
			cst_marital_status,
			cst_gndr,
			cst_create_date)
		SELECT
		cst_id, 
		cst_key,
		trim(cst_firstname) AS cst_firstname,
		trim(cst_lastname) AS cst_lastname,
		CASE WHEN upper(trim(cst_marital_status)) = 'S' THEN 'Single'
			WHEN upper(trim(cst_marital_status)) = 'M' THEN 'Married'
			ELSE 'n/a'
		END cst_marital_status, -- Normalize marital status values to readable format
		CASE WHEN upper(trim(cst_gndr)) = 'F' THEN 'Female'
			WHEN upper(trim(cst_gndr)) = 'M' THEN 'Male'
			ELSE 'n/a'
		END cst_gndr, -- Normalize gender values to readable format
		cst_create_date
		FROM (
			SELECT
			*,
			row_number() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC ) AS flag_last
			FROM bronze.crm_cust_info
			WHERE cst_id IS NOT NULL
		)t WHERE flag_last = 1 -- Select the most recent record per customer
		SET @end_time = getdate();
		PRINT '>> Load Duration: ' + cast(datediff(SECOND, @start_time, @end_time) AS nvarchar) + ' seconds';
		PRINT '>> ------------';
		
		SET @batch_end_time = getdate();
		PRINT '============================================='
		PRINT 'Loading Silver Layer is Completed';
		PRINT '  - Total Load Duration: ' + CAST(datediff(SECOND, @batch_start_time, @batch_end_time) AS nvarchar) + ' seconds';
		PRINT '============================================='
	END try
	BEGIN catch
		PRINT '============================================='
		PRINT 'ERROR OCCURED DURING LOADING BRONZE LAYER'
		PRINT 'Error Message' + ERROR_MESSAGE();
		PRINT 'Error Message' + cast(ERROR_NUMBER() AS NVARCHAR);
		PRINT 'Error Message' + cast(ERROR_STATE() AS NVARCHAR);
		PRINT '============================================='
	END catch
END
