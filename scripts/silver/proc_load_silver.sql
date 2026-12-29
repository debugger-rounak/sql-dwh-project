-- Data Load into Silver Layer
/*------------------------------------------------
Data Insert into "silver.crm_cust_info" table
--------------------------------------------------*/
TRUNCATE TABLE silver.crm_cust_info;

INSERT INTO silver.crm_cust_info (
    cst_id,
    cst_key,
    cst_firstname,
    cst_lastname,
    cst_marital_status,
    cst_gndr,
    cst_create_date
)
-- Filter duplicate values
SELECT
    cst_id,
    cst_key,
    TRIM(cst_firstname) AS cst_firstname,
    TRIM(cst_lastname) AS cst_lastname,
    CASE
        WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
        WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
        WHEN cst_marital_status IS NULL THEN 'N/A'
        ELSE 'Not Available'
    END AS cst_marital_status,
    CASE
        WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
        WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
        WHEN cst_gndr IS NULL THEN 'N/A'
        ELSE 'Unknown'
    END AS cst_gndr,
    cst_create_date
FROM (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY cst_id
            ORDER BY cst_create_date DESC
        ) AS flag_last
    FROM bronze.crm_cust_info
    WHERE cst_id IS NOT NULL
) t
WHERE flag_last = 1;



/*------------------------------------------------
Modify the datastructures "silver.crm_prd_info" table
--------------------------------------------------*/
IF OBJECT_ID ('silver.crm_prd_info', 'U') IS NOT NULL
    DROP TABLE silver.crm_prd_info;
CREATE TABLE silver.crm_prd_info (
    prd_id              INT,
    cat_id              NVARCHAR(50),
    prd_key             NVARCHAR(50),
    prd_nm              NVARCHAR(50),
    prd_cost            INT,
    prd_line            NVARCHAR(50),
    prd_start_date      DATE,
    prd_end_date        DATE,
    dwh_create_date     DATETIME2 DEFAULT GETDATE()
);
/*------------------------------------------------
Insert cleaned data into "silver.crm_prd_info" table
--------------------------------------------------*/
INSERT INTO silver.crm_prd_info (
    prd_id,
    cat_id,
    prd_key,
    prd_nm,
    prd_cost,
    prd_line,
    prd_start_date,
    prd_end_date
)
SELECT
     prd_id,
     REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') AS cat_id,    -- Extract Categord ID
     SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key,           -- Extract Product Key
     prd_nm,
     ISNULL (prd_cost, 0) AS prd_cost,
     CASE WHEN UPPER(TRIM(prd_line)) = 'M' THEN 'Mountain'
          WHEN UPPER(TRIM(prd_line)) = 'R' THEN 'Road'
          WHEN UPPER(TRIM(prd_line)) = 'S' THEN 'Other Sales'
          WHEN UPPER(TRIM(prd_line)) = 'T' THEN 'Touring'
          ELSE 'Unknown'
     END AS prd_line,                                          -- Map product line codes to descriptive values
     CAST(prd_start_date AS DATE) AS prd_start_date,
     CAST(LEAD(prd_start_date) OVER (PARTITION BY prd_key ORDER BY prd_start_date)-1 AS DATE) AS prd_end_date   -- Calculate end date as one day before the next start date
FROM bronze.crm_prd_info
/* ===================================================================================================
-- To check whether any Primary key (prd_key) for 'crm_prd_info' is missing in 'erp_px_cat_g1v2' table
WHERE REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') NOT IN             
(SELECT DISTINCT id FROM bronze.erp_px_cat_g1v2)
====================================================================================================== */
/* ====================================================================================================
-- To check whether any Primary key (prd_key) for 'crm_prd_info' is missing in 'crm_sales_details' table
WHERE SUBSTRING(prd_key, 7, LEN(prd_key)) NOT IN 
(SELECT sls_prd_key FROM bronze.crm_sales_details)
==================================================================================================== */
;
