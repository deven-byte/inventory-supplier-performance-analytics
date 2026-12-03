
-- =====================================================
-- SUPPLY CHAIN ANALYTICS PROJECT
-- SCRIPT: 03_STAGING_TABLES.SQL
-- PURPOSE: Create staging tables from RAW data
-- =====================================================

-- Select the dedicated project warehouse
USE WAREHOUSE DEV_INVENTORY_WH;

-- Select the project database
USE DATABASE DEV_INVENTORY_DB;

-- Select the STAGING schema
USE SCHEMA DEV_INVENTORY_STAGING;


-- =====================================================
-- 1. CREATE STAGING TABLES
-- =====================================================

-- Create staging table for suppliers
CREATE OR REPLACE TABLE STG_SUPPLIERS
LIKE DEV_INVENTORY_RAW.SUPPLIERS_RAW;

-- Create staging table for parts
CREATE OR REPLACE TABLE STG_PARTS
LIKE DEV_INVENTORY_RAW.PARTS_RAW;

-- Create staging table for warehouses
CREATE OR REPLACE TABLE STG_WAREHOUSES
LIKE DEV_INVENTORY_RAW.WAREHOUSES_RAW;

-- Create staging table for customer demand
CREATE OR REPLACE TABLE STG_DEMAND
LIKE DEV_INVENTORY_RAW.DEMAND_RAW;

-- Create staging table for purchase receipts
CREATE OR REPLACE TABLE STG_PURCHASE_RECEIPTS
LIKE DEV_INVENTORY_RAW.PURCHASE_RECEIPTS_RAW;

-- Create staging table for inventory snapshots
CREATE OR REPLACE TABLE STG_INVENTORY_SNAPSHOT
LIKE DEV_INVENTORY_RAW.INVENTORY_SNAPSHOT_RAW;

-- Create staging table for the data dictionary
CREATE OR REPLACE TABLE STG_DATA_DICTIONARY
LIKE DEV_INVENTORY_RAW.DATA_DICTIONARY_RAW;


-- =====================================================
-- 2. VERIFY STAGING TABLE CREATION
-- =====================================================

-- Display all staging tables
SHOW TABLES IN SCHEMA DEV_INVENTORY_DB.DEV_INVENTORY_STAGING;




-- =====================================================
-- 3. LOAD CLEANED DATA INTO STAGING TABLES
-- =====================================================

-- Load supplier data and remove unwanted whitespace
INSERT INTO STG_SUPPLIERS
SELECT
    TRIM(SUPPLIER_ID),
    TRIM(SUPPLIER_NAME),
    TRIM(REGION),
    TRIM(SUPPLIER_TIER)
FROM DEV_INVENTORY_RAW.SUPPLIERS_RAW;


-- Load parts data and standardize text fields
INSERT INTO STG_PARTS
SELECT
    TRIM(PART_ID),
    TRIM(PART_NAME),
    TRIM(CATEGORY),
    UNIT_COST,
    TRIM(PREFERRED_SUPPLIER_ID),
    LEAD_TIME_DAYS,
    PACK_SIZE
FROM DEV_INVENTORY_RAW.PARTS_RAW;


-- Load warehouse data
INSERT INTO STG_WAREHOUSES
SELECT
    TRIM(WAREHOUSE_ID),
    TRIM(WAREHOUSE_NAME),
    TRIM(CITY)
FROM DEV_INVENTORY_RAW.WAREHOUSES_RAW;


-- Load demand and shipment data
INSERT INTO STG_DEMAND
SELECT
    TRIM(ORDER_ID),
    ORDER_DATE,
    TRIM(PART_ID),
    TRIM(WAREHOUSE_ID),
    QTY_ORDERED,
    QTY_SHIPPED
FROM DEV_INVENTORY_RAW.DEMAND_RAW;


-- Load purchase receipt data
INSERT INTO STG_PURCHASE_RECEIPTS
SELECT
    TRIM(PO_ID),
    TRIM(SUPPLIER_ID),
    TRIM(PART_ID),
    TRIM(WAREHOUSE_ID),
    ORDER_DATE,
    PROMISED_DATE,
    RECEIVED_DATE,
    QTY_ORDERED,
    QTY_RECEIVED
FROM DEV_INVENTORY_RAW.PURCHASE_RECEIPTS_RAW;


-- Load inventory snapshot data
INSERT INTO STG_INVENTORY_SNAPSHOT
SELECT
    SNAPSHOT_DATE,
    TRIM(PART_ID),
    TRIM(WAREHOUSE_ID),
    ON_HAND_QTY
FROM DEV_INVENTORY_RAW.INVENTORY_SNAPSHOT_RAW;


-- Load data dictionary
INSERT INTO STG_DATA_DICTIONARY
SELECT
    TRIM(TABLE_NAME),
    TRIM(COLUMN_NAME),
    TRIM(DATA_TYPE)
FROM DEV_INVENTORY_RAW.DATA_DICTIONARY_RAW;



-- =====================================================
-- 4. VERIFY STAGING TABLE ROW COUNTS
-- =====================================================

-- Compare record counts across all seven staging tables
SELECT 'STG_SUPPLIERS' AS TABLE_NAME, COUNT(*) AS ROW_COUNT
FROM STG_SUPPLIERS

UNION ALL

SELECT 'STG_PARTS', COUNT(*)
FROM STG_PARTS

UNION ALL

SELECT 'STG_WAREHOUSES', COUNT(*)
FROM STG_WAREHOUSES

UNION ALL

SELECT 'STG_DEMAND', COUNT(*)
FROM STG_DEMAND

UNION ALL

SELECT 'STG_PURCHASE_RECEIPTS', COUNT(*)
FROM STG_PURCHASE_RECEIPTS

UNION ALL

SELECT 'STG_INVENTORY_SNAPSHOT', COUNT(*)
FROM STG_INVENTORY_SNAPSHOT

UNION ALL

SELECT 'STG_DATA_DICTIONARY', COUNT(*)
FROM STG_DATA_DICTIONARY;

