-- QUALITY CHECKS

-- Data quality check for 'silver.crm_cust_info'
-- Expectation: No Results
SELECT cst_id,
COUNT(*)
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL

SELECT cst_key
FROM silver.crm_cust_info
WHERE cst_key <> TRIM(cst_key)

-- Firstname
SELECT cst_firstname
FROM silver.crm_cust_info
WHERE cst_firstname <> TRIM(cst_firstname);
-- Lastname
SELECT cst_lastname
FROM silver.crm_cust_info
WHERE cst_lastname <> TRIM(cst_lastname);

-- Data Standardization & Consistency
SELECT DISTINCT cst_marital_status
FROM silver.crm_cust_info;

SELECT DISTINCT cst_gndr
FROM silver.crm_cust_info;

SELECT COUNT(cst_id)
FROM silver.crm_cust_info;

SELECT DISTINCT cst_marital_status FROM bronze.crm_cust_info;
SELECT DISTINCT cst_gndr FROM bronze.crm_cust_info;

/* ------------------------------------------------------------------------ 
Check for Nulls or Duplicates in Primary Key of "silver.crm_prd_info" table
Expectation: No Result
--------------------------------------------------------------------------- */
SELECT 
	prd_id,
	COUNT(*)
FROM silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL;

/* ------------------------------------------------------------------------ 
Check for unwanted space for 'prd_nm' column of "silver.crm_prd_info" table
Expectation: No Result
--------------------------------------------------------------------------- */
SELECT 
	prd_nm
FROM silver.crm_prd_info
WHERE prd_nm <> TRIM(prd_nm)

/* ------------------------------------------------------------------------ 
Check for NULLs or Negative Numbers for 'prd_cost' column of "silver.crm_prd_info" table
Expectation: No Result
--------------------------------------------------------------------------- */
SELECT 
	prd_cost
FROM silver.crm_prd_info
WHERE prd_cost < 0 or prd_cost IS NULL;

/* ------------------------------------------------------------------------ 
Data Standardization or Consenstency using for 'prd_line' column of "silver.crm_prd_info" table
--------------------------------------------------------------------------- */
SELECT DISTINCT
	prd_line
FROM silver.crm_prd_info;

/* ------------------------------------------------------------------------ 
Check for invalid Date orders of "silver.crm_prd_info" table
--------------------------------------------------------------------------- */
SELECT * FROM
silver.crm_prd_info
WHERE prd_end_date < prd_start_date;

/* ------------------------------------------------------------------------ 
Final look of "silver.crm_prd_info" table
--------------------------------------------------------------------------- */
SELECT * FROM
silver.crm_prd_info;

/* ------------------------------------------------------------------------ 
POC to modify date columns "silver.crm_prd_info" table
--------------------------------------------------------------------------- */
SELECT 
prd_id,
prd_key,
prd_nm,
prd_start_date,
prd_end_date,
LEAD(prd_start_date) OVER (PARTITION BY prd_key ORDER BY prd_start_date)-1 AS prd_end_date_test
FROM bronze.crm_prd_info
WHERE prd_key IN ('AC-HE-HL-U509-R', 'AC-HE-HL-U509');
