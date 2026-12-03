
-- ============================================================
-- PROJECT  : INVENTORY & SUPPLIER PERFORMANCE ANALYTICS
-- SCRIPT   : 01_setup.sql
-- PURPOSE  : Create warehouse, database, schemas, file format
--            and RAW tables
-- ============================================================


-- ------------------------------------------------------------
-- 1. CHECK CURRENT SNOWFLAKE SESSION
-- ------------------------------------------------------------

-- Display current account, user, role and active environment
SELECT
    CURRENT_ACCOUNT() AS ACCOUNT_NAME,
    CURRENT_USER() AS USER_NAME,
    CURRENT_ROLE() AS ACTIVE_ROLE,
    CURRENT_WAREHOUSE() AS ACTIVE_WAREHOUSE,
    CURRENT_DATABASE() AS ACTIVE_DATABASE,
    CURRENT_SCHEMA() AS ACTIVE_SCHEMA;


-- ------------------------------------------------------------
-- 2. CREATE DEDICATED PROJECT WAREHOUSE
-- ------------------------------------------------------------

-- Create a separate XSMALL warehouse for this project
CREATE WAREHOUSE IF NOT EXISTS DEV_INVENTORY_WH
    WAREHOUSE_SIZE = 'XSMALL'
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE;

-- Activate the project warehouse
USE WAREHOUSE DEV_INVENTORY_WH;


-- ------------------------------------------------------------
-- 3. CREATE PROJECT DATABASE
-- ------------------------------------------------------------

-- Create the dedicated inventory analytics database
CREATE DATABASE IF NOT EXISTS DEV_INVENTORY_DB;

-- Select the project database
USE DATABASE DEV_INVENTORY_DB;


-- ------------------------------------------------------------
-- 4. CREATE PROJECT SCHEMAS
-- ------------------------------------------------------------

-- Store original source data
CREATE SCHEMA IF NOT EXISTS DEV_INVENTORY_RAW;

-- Store cleaned and prepared data
CREATE SCHEMA IF NOT EXISTS DEV_INVENTORY_STAGING;

-- Store final analytical tables
CREATE SCHEMA IF NOT EXISTS DEV_INVENTORY_ANALYTICS;

-- Select the RAW schema
USE SCHEMA DEV_INVENTORY_RAW;


-- ------------------------------------------------------------
-- 5. CREATE REUSABLE CSV FILE FORMAT
-- ------------------------------------------------------------

-- Configure how Snowflake reads project CSV files
CREATE FILE FORMAT IF NOT EXISTS INVENTORY_CSV_FORMAT
    TYPE = 'CSV'
    SKIP_HEADER = 1
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    EMPTY_FIELD_AS_NULL = TRUE
    NULL_IF = ('NULL', 'null');


-- ------------------------------------------------------------
-- 6. CREATE RAW TABLES
-- ------------------------------------------------------------

-- 6.1 Supplier master data
CREATE TABLE IF NOT EXISTS SUPPLIERS_RAW (
    SUPPLIER_ID VARCHAR(20),
    SUPPLIER_NAME VARCHAR(100),
    REGION VARCHAR(50),
    SUPPLIER_TIER VARCHAR(30)
);


-- 6.2 Part master data
CREATE TABLE IF NOT EXISTS PARTS_RAW (
    PART_ID VARCHAR(20),
    PART_NAME VARCHAR(100),
    CATEGORY VARCHAR(50),
    UNIT_COST NUMBER(12,2),
    PREFERRED_SUPPLIER_ID VARCHAR(20),
    LEAD_TIME_DAYS NUMBER(10,0),
    PACK_SIZE NUMBER(10,0)
);


-- 6.3 Warehouse master data
CREATE TABLE IF NOT EXISTS WAREHOUSES_RAW (
    WAREHOUSE_ID VARCHAR(20),
    WAREHOUSE_NAME VARCHAR(100),
    CITY VARCHAR(50)
);


-- 6.4 Customer demand and shipment data
CREATE TABLE IF NOT EXISTS DEMAND_RAW (
    ORDER_ID VARCHAR(30),
    ORDER_DATE DATE,
    PART_ID VARCHAR(20),
    WAREHOUSE_ID VARCHAR(20),
    QTY_ORDERED NUMBER(10,0),
    QTY_SHIPPED NUMBER(10,0)
);


-- 6.5 Purchase order receipt data
CREATE TABLE IF NOT EXISTS PURCHASE_RECEIPTS_RAW (
    PO_ID VARCHAR(30),
    SUPPLIER_ID VARCHAR(20),
    PART_ID VARCHAR(20),
    WAREHOUSE_ID VARCHAR(20),
    ORDER_DATE DATE,
    PROMISED_DATE DATE,
    RECEIVED_DATE DATE,
    QTY_ORDERED NUMBER(10,0),
    QTY_RECEIVED NUMBER(10,0)
);


-- 6.6 Inventory snapshot data
CREATE TABLE IF NOT EXISTS INVENTORY_SNAPSHOT_RAW (
    SNAPSHOT_DATE DATE,
    PART_ID VARCHAR(20),
    WAREHOUSE_ID VARCHAR(20),
    ON_HAND_QTY NUMBER(10,0)
);


-- 6.7 Data dictionary
CREATE TABLE IF NOT EXISTS DATA_DICTIONARY_RAW (
    TABLE_NAME VARCHAR(100),
    COLUMN_NAME VARCHAR(100),
    DESCRIPTION VARCHAR(500),
    DATA_TYPE VARCHAR(50)
);


-- ------------------------------------------------------------
-- 7. VERIFY PROJECT SETUP
-- ------------------------------------------------------------

-- Verify active project warehouse, database and schema
SELECT
    CURRENT_WAREHOUSE() AS ACTIVE_WAREHOUSE,
    CURRENT_DATABASE() AS ACTIVE_DATABASE,
    CURRENT_SCHEMA() AS ACTIVE_SCHEMA;

-- Verify all project schemas
SHOW SCHEMAS IN DATABASE DEV_INVENTORY_DB;

-- Verify all seven RAW tables
SHOW TABLES IN SCHEMA DEV_INVENTORY_DB.DEV_INVENTORY_RAW;

-- Verify CSV file format configuration
DESC FILE FORMAT INVENTORY_CSV_FORMAT;



