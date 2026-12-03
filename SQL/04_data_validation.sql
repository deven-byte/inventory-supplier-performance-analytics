
-- =====================================================
-- SUPPLY CHAIN ANALYTICS PROJECT
-- SCRIPT: 04_DATA_VALIDATION.SQL
-- PURPOSE: Validate data quality in STAGING tables
-- =====================================================

-- Select the dedicated project warehouse
USE WAREHOUSE DEV_INVENTORY_WH;

-- Select the project database
USE DATABASE DEV_INVENTORY_DB;

-- Select the STAGING schema
USE SCHEMA DEV_INVENTORY_STAGING;


-- =====================================================
-- 1. NULL VALUE CHECKS
-- =====================================================

-- Check NULL values in supplier data
SELECT
    'STG_SUPPLIERS' AS TABLE_NAME,
    COUNT_IF(SUPPLIER_ID IS NULL) AS NULL_SUPPLIER_ID,
    COUNT_IF(SUPPLIER_NAME IS NULL) AS NULL_SUPPLIER_NAME,
    COUNT_IF(REGION IS NULL) AS NULL_REGION,
    COUNT_IF(SUPPLIER_TIER IS NULL) AS NULL_SUPPLIER_TIER
FROM STG_SUPPLIERS;


-- Check NULL values in parts data
SELECT
    'STG_PARTS' AS TABLE_NAME,
    COUNT_IF(PART_ID IS NULL) AS NULL_PART_ID,
    COUNT_IF(PART_NAME IS NULL) AS NULL_PART_NAME,
    COUNT_IF(CATEGORY IS NULL) AS NULL_CATEGORY,
    COUNT_IF(UNIT_COST IS NULL) AS NULL_UNIT_COST,
    COUNT_IF(PREFERRED_SUPPLIER_ID IS NULL) AS NULL_SUPPLIER_ID
FROM STG_PARTS;


-- Check NULL values in demand data
SELECT
    'STG_DEMAND' AS TABLE_NAME,
    COUNT_IF(ORDER_ID IS NULL) AS NULL_ORDER_ID,
    COUNT_IF(ORDER_DATE IS NULL) AS NULL_ORDER_DATE,
    COUNT_IF(PART_ID IS NULL) AS NULL_PART_ID,
    COUNT_IF(WAREHOUSE_ID IS NULL) AS NULL_WAREHOUSE_ID,
    COUNT_IF(QTY_ORDERED IS NULL) AS NULL_QTY_ORDERED,
    COUNT_IF(QTY_SHIPPED IS NULL) AS NULL_QTY_SHIPPED
FROM STG_DEMAND;


-- Check NULL values in purchase receipt data
SELECT
    'STG_PURCHASE_RECEIPTS' AS TABLE_NAME,
    COUNT_IF(PO_ID IS NULL) AS NULL_PO_ID,
    COUNT_IF(SUPPLIER_ID IS NULL) AS NULL_SUPPLIER_ID,
    COUNT_IF(PART_ID IS NULL) AS NULL_PART_ID,
    COUNT_IF(WAREHOUSE_ID IS NULL) AS NULL_WAREHOUSE_ID,
    COUNT_IF(ORDER_DATE IS NULL) AS NULL_ORDER_DATE,
    COUNT_IF(PROMISED_DATE IS NULL) AS NULL_PROMISED_DATE,
    COUNT_IF(QTY_ORDERED IS NULL) AS NULL_QTY_ORDERED,
    COUNT_IF(QTY_RECEIVED IS NULL) AS NULL_QTY_RECEIVED
FROM STG_PURCHASE_RECEIPTS;


-- Check NULL values in inventory snapshots
SELECT
    'STG_INVENTORY_SNAPSHOT' AS TABLE_NAME,
    COUNT_IF(SNAPSHOT_DATE IS NULL) AS NULL_SNAPSHOT_DATE,
    COUNT_IF(PART_ID IS NULL) AS NULL_PART_ID,
    COUNT_IF(WAREHOUSE_ID IS NULL) AS NULL_WAREHOUSE_ID,
    COUNT_IF(ON_HAND_QTY IS NULL) AS NULL_ON_HAND_QTY
FROM STG_INVENTORY_SNAPSHOT;




-- =====================================================
-- 2. DUPLICATE RECORD CHECKS
-- =====================================================

-- Check duplicate supplier IDs
SELECT
    SUPPLIER_ID,
    COUNT(*) AS DUPLICATE_COUNT
FROM STG_SUPPLIERS
GROUP BY SUPPLIER_ID
HAVING COUNT(*) > 1;


-- Check duplicate part IDs
SELECT
    PART_ID,
    COUNT(*) AS DUPLICATE_COUNT
FROM STG_PARTS
GROUP BY PART_ID
HAVING COUNT(*) > 1;


-- Check duplicate warehouse IDs
SELECT
    WAREHOUSE_ID,
    COUNT(*) AS DUPLICATE_COUNT
FROM STG_WAREHOUSES
GROUP BY WAREHOUSE_ID
HAVING COUNT(*) > 1;


-- Check duplicate order IDs
SELECT
    ORDER_ID,
    COUNT(*) AS DUPLICATE_COUNT
FROM STG_DEMAND
GROUP BY ORDER_ID
HAVING COUNT(*) > 1;


-- Check duplicate purchase order IDs
SELECT
    PO_ID,
    COUNT(*) AS DUPLICATE_COUNT
FROM STG_PURCHASE_RECEIPTS
GROUP BY PO_ID
HAVING COUNT(*) > 1;


-- Check duplicate inventory snapshot combinations
-- A part should have only one record per warehouse and snapshot date
SELECT
    SNAPSHOT_DATE,
    PART_ID,
    WAREHOUSE_ID,
    COUNT(*) AS DUPLICATE_COUNT
FROM STG_INVENTORY_SNAPSHOT
GROUP BY
    SNAPSHOT_DATE,
    PART_ID,
    WAREHOUSE_ID
HAVING COUNT(*) > 1;


-- Check duplicate data dictionary entries
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    COUNT(*) AS DUPLICATE_COUNT
FROM STG_DATA_DICTIONARY
GROUP BY
    TABLE_NAME,
    COLUMN_NAME
HAVING COUNT(*) > 1;



-- =====================================================
-- 3. FOREIGN KEY VALIDATION
-- =====================================================

-- Check whether every preferred supplier exists in suppliers
SELECT
    P.PART_ID,
    P.PREFERRED_SUPPLIER_ID
FROM STG_PARTS P
LEFT JOIN STG_SUPPLIERS S
    ON P.PREFERRED_SUPPLIER_ID = S.SUPPLIER_ID
WHERE S.SUPPLIER_ID IS NULL;


-- Check supplier references in purchase receipts
SELECT
    PR.PO_ID,
    PR.SUPPLIER_ID
FROM STG_PURCHASE_RECEIPTS PR
LEFT JOIN STG_SUPPLIERS S
    ON PR.SUPPLIER_ID = S.SUPPLIER_ID
WHERE S.SUPPLIER_ID IS NULL;


-- Check part references in demand
SELECT
    D.ORDER_ID,
    D.PART_ID
FROM STG_DEMAND D
LEFT JOIN STG_PARTS P
    ON D.PART_ID = P.PART_ID
WHERE P.PART_ID IS NULL;


-- Check warehouse references in demand
SELECT
    D.ORDER_ID,
    D.WAREHOUSE_ID
FROM STG_DEMAND D
LEFT JOIN STG_WAREHOUSES W
    ON D.WAREHOUSE_ID = W.WAREHOUSE_ID
WHERE W.WAREHOUSE_ID IS NULL;


-- Check part references in purchase receipts
SELECT
    PR.PO_ID,
    PR.PART_ID
FROM STG_PURCHASE_RECEIPTS PR
LEFT JOIN STG_PARTS P
    ON PR.PART_ID = P.PART_ID
WHERE P.PART_ID IS NULL;


-- Check warehouse references in purchase receipts
SELECT
    PR.PO_ID,
    PR.WAREHOUSE_ID
FROM STG_PURCHASE_RECEIPTS PR
LEFT JOIN STG_WAREHOUSES W
    ON PR.WAREHOUSE_ID = W.WAREHOUSE_ID
WHERE W.WAREHOUSE_ID IS NULL;


-- Check part references in inventory snapshots
SELECT
    I.PART_ID
FROM STG_INVENTORY_SNAPSHOT I
LEFT JOIN STG_PARTS P
    ON I.PART_ID = P.PART_ID
WHERE P.PART_ID IS NULL;


-- Check warehouse references in inventory snapshots
SELECT
    I.WAREHOUSE_ID
FROM STG_INVENTORY_SNAPSHOT I
LEFT JOIN STG_WAREHOUSES W
    ON I.WAREHOUSE_ID = W.WAREHOUSE_ID
WHERE W.WAREHOUSE_ID IS NULL;



-- =====================================================
-- 4. BUSINESS RULE VALIDATION
-- =====================================================

-- Check if shipped quantity exceeds ordered quantity
SELECT *
FROM STG_DEMAND
WHERE QTY_SHIPPED > QTY_ORDERED;


-- Check for negative or invalid demand quantities
SELECT *
FROM STG_DEMAND
WHERE QTY_ORDERED < 0
   OR QTY_SHIPPED < 0;


-- Check if received quantity exceeds ordered quantity
SELECT *
FROM STG_PURCHASE_RECEIPTS
WHERE QTY_RECEIVED > QTY_ORDERED;


-- Check for negative purchase quantities
SELECT *
FROM STG_PURCHASE_RECEIPTS
WHERE QTY_ORDERED < 0
   OR QTY_RECEIVED < 0;


-- Check promised dates earlier than order dates
SELECT *
FROM STG_PURCHASE_RECEIPTS
WHERE PROMISED_DATE < ORDER_DATE;


-- Check received dates earlier than order dates
SELECT *
FROM STG_PURCHASE_RECEIPTS
WHERE RECEIVED_DATE < ORDER_DATE;


-- Check for invalid part costs and planning values
SELECT *
FROM STG_PARTS
WHERE UNIT_COST <= 0
   OR LEAD_TIME_DAYS <= 0
   OR PACK_SIZE <= 0;


-- Check for negative inventory quantities
SELECT *
FROM STG_INVENTORY_SNAPSHOT
WHERE ON_HAND_QTY < 0;


