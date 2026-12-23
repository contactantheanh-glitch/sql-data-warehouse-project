/* 
=============================================================================================================
Stored Procedure: Load Bronze Layer (Source -> Bronze)
=============================================================================================================
Script Purpose:
	This stored procedure loads data into the 'bronze' schema from external CSV files.
	It performs the following actions:
	- Truncates the bronze tables before loading data.
	- Uses the `BULK INSERT` command to load data from csv Files to bronze Tables.
	
Parameters:
	None.
	This stored procedure does not accept any parameters or return any values.
	
Usage Example:
	EXEC bronze.load_bronze;
=============================================================================================================
 */
CREATE OR ALTER PROCEDURE bronze.load_bronze AS 
BEGIN
	DECLARE @start_time datetime, @end_time datetime, @batch_start_time datetime, @batch_end_time datetime;
	BEGIN try
		SET @batch_start_time = getdate();
		PRINT '=============================================================================================';
		PRINT 'Loading Bronze Layer';
		PRINT '=============================================================================================';
		
		PRINT '---------------------------------------------------------------------------------------------';
		PRINT 'Loading CRM Tables';
		PRINT '---------------------------------------------------------------------------------------------';
		
		SET @start_time = getdate();
		PRINT '>> Truncating Table: bronze.crm_cust_info';
		TRUNCATE TABLE bronze.crm_cust_info;
		
		PRINT '>> Inserting Data into Table: bronze.crm_cust_info';
		BULK INSERT bronze.crm_cust_info
		FROM 'C:\Users\ADMIN\Desktop\SQL\ytb course\sql-data-warehouse-project\datasets\source_crm\cust_info.csv'
		WITH (
			firstrow = 2,
			fieldterminator = ',',
			tablock
		);
		SET @end_time = getdate();
		PRINT '>> Load Duration: ' + CAST(datediff(SECOND, @start_time, @end_time) AS nvarchar) + 'seconds';
		PRINT '>> ---------------'
		
		SET @start_time = getdate();
		PRINT '>> Truncating Table: bronze.crm_prd_info';
		TRUNCATE TABLE bronze.crm_prd_info;
		
		PRINT '>> Inserting Data into Table: bronze.crm_prd_info';
		BULK INSERT bronze.crm_prd_info
		FROM 'C:\Users\ADMIN\Desktop\SQL\ytb course\sql-data-warehouse-project\datasets\source_crm\prd_info.csv'
		WITH (
			firstrow = 2,
			fieldterminator = ',',
			tablock
		);
		SET @end_time = getdate();
		PRINT '>> Load Duration: ' + CAST(datediff(SECOND, @start_time, @end_time) AS nvarchar) + 'seconds';
		PRINT '>> ---------------'
		
		SET @start_time = getdate();
		PRINT '>> Truncating Table: bronze.crm_sales_details';
		TRUNCATE TABLE bronze.crm_sales_details;
		
		PRINT '>> Inserting Data into Table: bronze.crm_sales_details';
		BULK INSERT bronze.crm_sales_details
		FROM 'C:\Users\ADMIN\Desktop\SQL\ytb course\sql-data-warehouse-project\datasets\source_crm\sales_details.csv'
		WITH (
			firstrow = 2,
			fieldterminator = ',',
			tablock
		);
		SET @end_time = getdate();
		PRINT '>> Load Duration: ' + CAST(datediff(SECOND, @start_time, @end_time) AS nvarchar) + 'seconds';
		PRINT '>> ---------------'
		
		PRINT '---------------------------------------------------------------------------------------------';
		PRINT 'Loading ERP Tables';
		PRINT '---------------------------------------------------------------------------------------------';
		
		SET @start_time = getdate();
		PRINT '>> Truncating Table: bronze.erp_cust_az12';
		TRUNCATE TABLE bronze.erp_cust_az12;
		
		PRINT '>> Inserting Data into Table: bronze.erp_cust_az12';
		BULK INSERT bronze.erp_cust_az12
		FROM 'C:\Users\ADMIN\Desktop\SQL\ytb course\sql-data-warehouse-project\datasets\source_erp\CUST_AZ12.csv'
		WITH (
			firstrow = 2,
			fieldterminator = ',',
			tablock
		);
		SET @end_time = getdate();
		PRINT '>> Load Duration: ' + CAST(datediff(SECOND, @start_time, @end_time) AS nvarchar) + 'seconds';
		PRINT '>> ---------------'
	
		SET @start_time = getdate();
		PRINT '>> Truncating Table: bronze.erp_loc_a101';
		TRUNCATE TABLE bronze.erp_loc_a101;
		
		PRINT '>> Inserting Data into Table: bronze.erp_loc_a101';
		BULK INSERT bronze.erp_loc_a101
		FROM 'C:\Users\ADMIN\Desktop\SQL\ytb course\sql-data-warehouse-project\datasets\source_erp\LOC_A101.csv'
		WITH (
			firstrow = 2,
			fieldterminator = ',',
			tablock
		);
		SET @end_time = getdate();
		PRINT '>> Load Duration: ' + CAST(datediff(SECOND, @start_time, @end_time) AS nvarchar) + 'seconds';
		PRINT '>> ---------------'
		
		SET @start_time = getdate();
		PRINT '>> Truncating Table: bronze.erp_px_cat_g1v2';
		TRUNCATE TABLE bronze.erp_px_cat_g1v2;
		
		PRINT '>> Inserting Data into Table: bronze.erp_px_cat_g1v2';
		BULK INSERT bronze.erp_px_cat_g1v2
		FROM 'C:\Users\ADMIN\Desktop\SQL\ytb course\sql-data-warehouse-project\datasets\source_erp\PX_CAT_G1V2.csv'
		WITH (
			firstrow = 2,
			fieldterminator = ',',
			tablock
		);
		SET @end_time = getdate();
		PRINT '>> Load Duration: ' + CAST(datediff(SECOND, @start_time, @end_time) AS nvarchar) + 'seconds';
		PRINT '>> ---------------'
		
		SET @batch_end_time = getdate();
		PRINT '=================================='
		PRINT 'Loading Bronze Layer is Completed'
		PRINT '  - Total Load Duration: ' + cast(datediff(SECOND, @batch_start_time, @batch_end_time) AS nvarchar) + ' seconds';
		PRINT '=================================='
	END try 
	BEGIN catch
		PRINT '======================================================'
		PRINT 'ERROR OCCURED DURING LOADING BRONZE LAYER'
		PRINT 'Error Message' + ERROR_MESSAGE();
		PRINT '======================================================'
	END catch
END









