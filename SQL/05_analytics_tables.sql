
-- =====================================================
-- SUPPLY CHAIN ANALYTICS PROJECT
-- SCRIPT: 05_ANALYTICS_TABLES.SQL
-- PURPOSE: Create business-ready analytical tables
-- =====================================================

-- Select the dedicated project warehouse
USE WAREHOUSE DEV_INVENTORY_WH;

-- Select the project database
USE DATABASE DEV_INVENTORY_DB;

-- Select the ANALYTICS schema
USE SCHEMA DEV_INVENTORY_ANALYTICS;


-- =====================================================
-- 1. SUPPLIER PERFORMANCE ANALYSIS
-- =====================================================

-- Create a reporting cutoff date
-- Only purchase orders due on or before this date are evaluated

CREATE OR REPLACE TABLE ANALYTICS_SUPPLIER_PERFORMANCE AS

WITH SUPPLIER_ORDERS AS (

    -- Select purchase orders due by the reporting cutoff
    SELECT
        SUPPLIER_ID,
        PO_ID,
        ORDER_DATE,
        PROMISED_DATE,
        RECEIVED_DATE,
        QTY_ORDERED,
        QTY_RECEIVED,

        -- Identify whether the order was received by the cutoff
        CASE
            WHEN RECEIVED_DATE <= '2026-11-23'
            THEN 1
            ELSE 0
        END AS RECEIVED_BY_CUTOFF,

        -- Identify on-time deliveries
        CASE
            WHEN RECEIVED_DATE <= PROMISED_DATE
             AND RECEIVED_DATE <= '2026-11-23'
            THEN 1
            ELSE 0
        END AS ON_TIME_FLAG,

        -- Identify in-full deliveries
        CASE
            WHEN QTY_RECEIVED >= QTY_ORDERED
             AND RECEIVED_DATE <= '2026-11-23'
            THEN 1
            ELSE 0
        END AS IN_FULL_FLAG,

        -- Identify orders delivered both on time and in full
        CASE
            WHEN RECEIVED_DATE <= PROMISED_DATE
             AND QTY_RECEIVED >= QTY_ORDERED
             AND RECEIVED_DATE <= '2026-11-23'
            THEN 1
            ELSE 0
        END AS OTIF_FLAG

    FROM DEV_INVENTORY_STAGING.STG_PURCHASE_RECEIPTS

    -- Include only orders whose promised date has arrived
    WHERE PROMISED_DATE <= '2026-11-23'
)

-- Aggregate supplier performance metrics
SELECT
    S.SUPPLIER_ID,
    S.SUPPLIER_NAME,
    S.REGION,
    S.SUPPLIER_TIER,

    COUNT(O.PO_ID) AS TOTAL_DUE_ORDERS,

    SUM(O.RECEIVED_BY_CUTOFF) AS RECEIVED_ORDERS,

    SUM(O.ON_TIME_FLAG) AS ON_TIME_ORDERS,

    SUM(O.IN_FULL_FLAG) AS IN_FULL_ORDERS,

    SUM(O.OTIF_FLAG) AS OTIF_ORDERS,

    -- Calculate OTIF percentage
    ROUND(
        100.0 * SUM(O.OTIF_FLAG) / NULLIF(COUNT(O.PO_ID), 0),
        2
    ) AS OTIF_PERCENTAGE

FROM DEV_INVENTORY_STAGING.STG_SUPPLIERS S

LEFT JOIN SUPPLIER_ORDERS O
    ON S.SUPPLIER_ID = O.SUPPLIER_ID

GROUP BY
    S.SUPPLIER_ID,
    S.SUPPLIER_NAME,
    S.REGION,
    S.SUPPLIER_TIER;



    
-- Check supplier performance analytical results
SELECT *
FROM ANALYTICS_SUPPLIER_PERFORMANCE
ORDER BY OTIF_PERCENTAGE DESC;


-- Verify supplier OTIF percentages and overall due-order totals
SELECT
    SUM(TOTAL_DUE_ORDERS) AS TOTAL_DUE_ORDERS,
    SUM(RECEIVED_ORDERS) AS TOTAL_RECEIVED_ORDERS,
    SUM(OTIF_ORDERS) AS TOTAL_OTIF_ORDERS
FROM ANALYTICS_SUPPLIER_PERFORMANCE;

-- Display suppliers ranked by OTIF percentage
SELECT
    SUPPLIER_ID,
    SUPPLIER_NAME,
    TOTAL_DUE_ORDERS,
    OTIF_ORDERS,
    OTIF_PERCENTAGE
FROM ANALYTICS_SUPPLIER_PERFORMANCE
ORDER BY OTIF_PERCENTAGE DESC;




-- =====================================================
-- TABLE 2: DEMAND FULFILMENT
-- PURPOSE: Create an order-level analytical table
-- GRAIN: One row per customer order
-- =====================================================

-- Select the project warehouse, database and schema
USE WAREHOUSE DEV_INVENTORY_WH;
USE DATABASE DEV_INVENTORY_DB;
USE SCHEMA DEV_INVENTORY_ANALYTICS;

-- Create the demand fulfilment table using staging data
CREATE OR REPLACE TABLE ANALYTICS_DEMAND_FULFILMENT AS
SELECT
    D.ORDER_ID,
    D.ORDER_DATE,

    -- Part details
    D.PART_ID,
    P.PART_NAME,
    P.CATEGORY,

    -- Warehouse details
    D.WAREHOUSE_ID,
    W.WAREHOUSE_NAME,
    W.CITY,

    -- Demand and shipment quantities
    D.QTY_ORDERED,
    D.QTY_SHIPPED,

    -- Calculate quantity not yet shipped
    (D.QTY_ORDERED - D.QTY_SHIPPED) AS QTY_UNFULFILLED,

    -- Calculate unit fill rate as a percentage
    ROUND(
        100.0 * D.QTY_SHIPPED / NULLIF(D.QTY_ORDERED, 0),
        2
    ) AS UNIT_FILL_RATE,

    -- Classify each order based on shipment completion
    CASE
        WHEN D.QTY_SHIPPED = D.QTY_ORDERED THEN 'Fully Fulfilled'
        WHEN D.QTY_SHIPPED = 0 THEN 'Not Shipped'
        ELSE 'Partially Fulfilled'
    END AS FULFILMENT_STATUS

FROM DEV_INVENTORY_STAGING.STG_DEMAND D

-- Join part information using PART_ID
LEFT JOIN DEV_INVENTORY_STAGING.STG_PARTS P
    ON D.PART_ID = P.PART_ID

-- Join warehouse information using WAREHOUSE_ID
LEFT JOIN DEV_INVENTORY_STAGING.STG_WAREHOUSES W
    ON D.WAREHOUSE_ID = W.WAREHOUSE_ID;



-- Check whether all 1,200 demand records are present
SELECT COUNT(*) AS TOTAL_ORDERS
FROM ANALYTICS_DEMAND_FULFILMENT;

-- Review order-level fulfilment information
SELECT *
FROM ANALYTICS_DEMAND_FULFILMENT
LIMIT 10;

-- Calculate overall demand fulfilment KPIs
SELECT
    SUM(QTY_ORDERED) AS TOTAL_QTY_ORDERED,
    SUM(QTY_SHIPPED) AS TOTAL_QTY_SHIPPED,
    SUM(QTY_UNFULFILLED) AS TOTAL_QTY_UNFULFILLED,

    ROUND(
        100.0 * SUM(QTY_SHIPPED) / NULLIF(SUM(QTY_ORDERED), 0),
        2
    ) AS UNIT_FILL_RATE,

    COUNT_IF(FULFILMENT_STATUS = 'Fully Fulfilled')
        AS FULLY_FULFILLED_ORDERS

FROM ANALYTICS_DEMAND_FULFILMENT;




-- =====================================================
-- TABLE 3: WAREHOUSE PERFORMANCE
-- PURPOSE: Compare demand fulfilment across warehouses
-- GRAIN: One row per warehouse
-- =====================================================



-- Create warehouse-level performance table
CREATE OR REPLACE TABLE ANALYTICS_WAREHOUSE_PERFORMANCE AS
SELECT
    W.WAREHOUSE_ID,
    W.WAREHOUSE_NAME,
    W.CITY,

    -- Count the number of customer orders
    COUNT(D.ORDER_ID) AS TOTAL_ORDERS,

    -- Calculate total ordered and shipped quantities
    SUM(D.QTY_ORDERED) AS TOTAL_QTY_ORDERED,
    SUM(D.QTY_SHIPPED) AS TOTAL_QTY_SHIPPED,

    -- Calculate the quantity that remains unfulfilled
    SUM(D.QTY_UNFULFILLED) AS TOTAL_QTY_UNFULFILLED,

    -- Calculate overall unit fill rate for each warehouse
    ROUND(
        100.0 * SUM(D.QTY_SHIPPED)
        / NULLIF(SUM(D.QTY_ORDERED), 0),
        2
    ) AS UNIT_FILL_RATE

FROM DEV_INVENTORY_STAGING.STG_WAREHOUSES W

-- Join warehouse details with the demand fulfilment table
LEFT JOIN DEV_INVENTORY_ANALYTICS.ANALYTICS_DEMAND_FULFILMENT D
    ON W.WAREHOUSE_ID = D.WAREHOUSE_ID

-- Group results by warehouse
GROUP BY
    W.WAREHOUSE_ID,
    W.WAREHOUSE_NAME,
    W.CITY;



-- Display warehouse performance, ranked by unit fill rate
SELECT *
FROM ANALYTICS_WAREHOUSE_PERFORMANCE
ORDER BY UNIT_FILL_RATE DESC;

-- Verify that all four warehouses are included
SELECT
    COUNT(*) AS TOTAL_WAREHOUSES,
    SUM(TOTAL_ORDERS) AS TOTAL_ORDERS,
    SUM(TOTAL_QTY_ORDERED) AS TOTAL_QTY_ORDERED,
    SUM(TOTAL_QTY_SHIPPED) AS TOTAL_QTY_SHIPPED
FROM ANALYTICS_WAREHOUSE_PERFORMANCE;



-- =====================================================
-- TABLE 4: INVENTORY ANALYTICS
-- PURPOSE: Analyse inventory quantity and value
-- GRAIN: One row per part and warehouse
-- =====================================================


-- Create an inventory table using the latest snapshot
CREATE OR REPLACE TABLE ANALYTICS_INVENTORY AS

WITH LATEST_SNAPSHOT AS (

    -- Find the most recent inventory snapshot date
    SELECT MAX(SNAPSHOT_DATE) AS LATEST_DATE
    FROM DEV_INVENTORY_STAGING.STG_INVENTORY_SNAPSHOT

)

SELECT
    I.SNAPSHOT_DATE,

    -- Part information
    I.PART_ID,
    P.PART_NAME,
    P.CATEGORY,

    -- Warehouse information
    I.WAREHOUSE_ID,
    W.WAREHOUSE_NAME,
    W.CITY,

    -- Inventory quantity and cost
    I.ON_HAND_QTY,
    P.UNIT_COST,

    -- Calculate total inventory value
    ROUND(I.ON_HAND_QTY * P.UNIT_COST, 2) AS INVENTORY_VALUE

FROM DEV_INVENTORY_STAGING.STG_INVENTORY_SNAPSHOT I

-- Join part details
LEFT JOIN DEV_INVENTORY_STAGING.STG_PARTS P
    ON I.PART_ID = P.PART_ID

-- Join warehouse details
LEFT JOIN DEV_INVENTORY_STAGING.STG_WAREHOUSES W
    ON I.WAREHOUSE_ID = W.WAREHOUSE_ID

-- Keep only the latest inventory snapshot
INNER JOIN LATEST_SNAPSHOT L
    ON I.SNAPSHOT_DATE = L.LATEST_DATE;


    
-- Check the latest snapshot date and total inventory
SELECT
    MAX(SNAPSHOT_DATE) AS LATEST_SNAPSHOT_DATE,
    COUNT(*) AS TOTAL_RECORDS,
    SUM(ON_HAND_QTY) AS TOTAL_ON_HAND_QTY,
    ROUND(SUM(INVENTORY_VALUE), 2) AS TOTAL_INVENTORY_VALUE
FROM ANALYTICS_INVENTORY;

-- Review inventory by part and warehouse
SELECT *
FROM ANALYTICS_INVENTORY
LIMIT 10;



-- =====================================================
-- TABLE 5: CATEGORY PERFORMANCE
-- PURPOSE: Compare demand and inventory by category
-- GRAIN: One row per product category
-- =====================================================

-- Aggregate demand metrics by category
CREATE OR REPLACE TABLE ANALYTICS_CATEGORY_PERFORMANCE AS

WITH CATEGORY_DEMAND AS (

    SELECT
        CATEGORY,
        COUNT(ORDER_ID) AS TOTAL_ORDERS,
        SUM(QTY_ORDERED) AS TOTAL_QTY_ORDERED,
        SUM(QTY_SHIPPED) AS TOTAL_QTY_SHIPPED,
        SUM(QTY_UNFULFILLED) AS TOTAL_QTY_UNFULFILLED,

        -- Calculate unit fill rate
        ROUND(
            100.0 * SUM(QTY_SHIPPED)
            / NULLIF(SUM(QTY_ORDERED), 0),
            2
        ) AS UNIT_FILL_RATE

    FROM ANALYTICS_DEMAND_FULFILMENT
    GROUP BY CATEGORY
),

-- Aggregate latest inventory metrics by category
CATEGORY_INVENTORY AS (

    SELECT
        CATEGORY,
        SUM(ON_HAND_QTY) AS TOTAL_ON_HAND_QTY,
        ROUND(SUM(INVENTORY_VALUE), 2) AS TOTAL_INVENTORY_VALUE

    FROM ANALYTICS_INVENTORY
    GROUP BY CATEGORY
)

-- Combine demand and inventory metrics
SELECT
    D.CATEGORY,
    D.TOTAL_ORDERS,
    D.TOTAL_QTY_ORDERED,
    D.TOTAL_QTY_SHIPPED,
    D.TOTAL_QTY_UNFULFILLED,
    D.UNIT_FILL_RATE,
    I.TOTAL_ON_HAND_QTY,
    I.TOTAL_INVENTORY_VALUE

FROM CATEGORY_DEMAND D

-- Join category-level demand and inventory
LEFT JOIN CATEGORY_INVENTORY I
    ON D.CATEGORY = I.CATEGORY;



-- Display category performance
SELECT *
FROM ANALYTICS_CATEGORY_PERFORMANCE
ORDER BY TOTAL_QTY_UNFULFILLED DESC;

-- Verify category totals against the underlying analytical tables
SELECT
    SUM(TOTAL_QTY_ORDERED) AS TOTAL_QTY_ORDERED,
    SUM(TOTAL_QTY_SHIPPED) AS TOTAL_QTY_SHIPPED,
    SUM(TOTAL_QTY_UNFULFILLED) AS TOTAL_QTY_UNFULFILLED,
    SUM(TOTAL_ON_HAND_QTY) AS TOTAL_ON_HAND_QTY,
    ROUND(SUM(TOTAL_INVENTORY_VALUE), 2) AS TOTAL_INVENTORY_VALUE
FROM ANALYTICS_CATEGORY_PERFORMANCE;







-- =====================================================
-- FINAL PROJECT CHECK
-- PURPOSE: Verify all five analytical tables
-- =====================================================


-- Verify row counts across all analytical tables
SELECT 'SUPPLIER PERFORMANCE' AS TABLE_NAME,
       COUNT(*) AS TOTAL_RECORDS
FROM ANALYTICS_SUPPLIER_PERFORMANCE

UNION ALL

SELECT 'DEMAND FULFILMENT',
       COUNT(*)
FROM ANALYTICS_DEMAND_FULFILMENT

UNION ALL

SELECT 'WAREHOUSE PERFORMANCE',
       COUNT(*)
FROM ANALYTICS_WAREHOUSE_PERFORMANCE

UNION ALL

SELECT 'INVENTORY',
       COUNT(*)
FROM ANALYTICS_INVENTORY

UNION ALL

SELECT 'CATEGORY PERFORMANCE',
       COUNT(*)
FROM ANALYTICS_CATEGORY_PERFORMANCE;




CREATE OR REPLACE TABLE
    DEV_INVENTORY_DB.DEV_INVENTORY_ANALYTICS.ANALYTICS_SUPPLIER_WAREHOUSE
AS

-- Step 1: Identify purchase orders due by the reporting cutoff
WITH DUE_ORDERS AS (

    SELECT
        PR.PO_ID,
        PR.SUPPLIER_ID,
        S.SUPPLIER_NAME,
        S.SUPPLIER_TIER,
        PR.WAREHOUSE_ID,
        W.WAREHOUSE_NAME,
        W.CITY,

        PR.PROMISED_DATE,
        PR.RECEIVED_DATE,
        PR.QTY_ORDERED,
        PR.QTY_RECEIVED,

        -- Check whether the purchase order was received by the cutoff
        CASE
            WHEN PR.RECEIVED_DATE IS NOT NULL
                 AND PR.RECEIVED_DATE <= '2026-11-23'
            THEN 1
            ELSE 0
        END AS RECEIVED_FLAG,

        -- Check whether the purchase order was received on time
        CASE
            WHEN PR.RECEIVED_DATE IS NOT NULL
                 AND PR.RECEIVED_DATE <= PR.PROMISED_DATE
                 AND PR.RECEIVED_DATE <= '2026-11-23'
            THEN 1
            ELSE 0
        END AS ON_TIME_FLAG,

        -- Check whether the full ordered quantity was received by cutoff
        CASE
            WHEN PR.RECEIVED_DATE IS NOT NULL
                 AND PR.RECEIVED_DATE <= '2026-11-23'
                 AND PR.QTY_RECEIVED >= PR.QTY_ORDERED
            THEN 1
            ELSE 0
        END AS IN_FULL_FLAG,

        -- OTIF requires both on-time delivery and full quantity
        CASE
            WHEN PR.RECEIVED_DATE IS NOT NULL
                 AND PR.RECEIVED_DATE <= PR.PROMISED_DATE
                 AND PR.RECEIVED_DATE <= '2026-11-23'
                 AND PR.QTY_RECEIVED >= PR.QTY_ORDERED
            THEN 1
            ELSE 0
        END AS OTIF_FLAG

    FROM DEV_INVENTORY_DB.DEV_INVENTORY_STAGING.STG_PURCHASE_RECEIPTS PR

    -- Add supplier details
    LEFT JOIN DEV_INVENTORY_DB.DEV_INVENTORY_STAGING.STG_SUPPLIERS S
        ON PR.SUPPLIER_ID = S.SUPPLIER_ID

    -- Add warehouse details
    LEFT JOIN DEV_INVENTORY_DB.DEV_INVENTORY_STAGING.STG_WAREHOUSES W
        ON PR.WAREHOUSE_ID = W.WAREHOUSE_ID

    -- Include only purchase orders due by the reporting cutoff
    WHERE PR.PROMISED_DATE <= '2026-11-23'
)

-- Step 2: Aggregate performance at supplier and warehouse level
SELECT
    O.SUPPLIER_ID,
    O.SUPPLIER_NAME,
    O.SUPPLIER_TIER,
    O.WAREHOUSE_ID,
    O.WAREHOUSE_NAME,
    O.CITY,

    -- Total purchase orders due by cutoff
    COUNT(O.PO_ID) AS TOTAL_DUE_ORDERS,

    -- Number of orders received by cutoff
    SUM(O.RECEIVED_FLAG) AS RECEIVED_ORDERS,

    -- Number of orders delivered on time
    SUM(O.ON_TIME_FLAG) AS ON_TIME_ORDERS,

    -- Number of orders received in full
    SUM(O.IN_FULL_FLAG) AS IN_FULL_ORDERS,

    -- Number of orders delivered on time and in full
    SUM(O.OTIF_FLAG) AS OTIF_ORDERS,

    -- Calculate OTIF percentage
    ROUND(
        100.0 * SUM(O.OTIF_FLAG)
        / NULLIF(COUNT(O.PO_ID), 0),
        2
    ) AS OTIF_PERCENTAGE

FROM DUE_ORDERS O

-- One row per supplier and warehouse combination
GROUP BY
    O.SUPPLIER_ID,
    O.SUPPLIER_NAME,
    O.SUPPLIER_TIER,
    O.WAREHOUSE_ID,
    O.WAREHOUSE_NAME,
    O.CITY;


