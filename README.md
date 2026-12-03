# Inventory and Supplier Performance Analytics

An end-to-end supply chain analytics project that transforms raw operational data into meaningful supplier, demand and inventory KPIs using **Python, Snowflake, SQL and Power BI**.

> **Note:** All datasets in this project are simulated for learning and portfolio purposes. No real or confidential company data is used.

---

## Table of Contents

1. [Business Problem](#business-problem)
2. [Key Results](#key-results)
3. [Project Architecture](#project-architecture)
4. [Dataset Overview](#dataset-overview)
5. [Methodology](#methodology)
6. [Key Business Insights](#key-business-insights)
7. [Power BI Dashboard](#power-bi-dashboard)
8. [Repository Structure](#repository-structure)
9. [Assumptions and Limitations](#assumptions-and-limitations)
10. [Future Enhancements](#future-enhancements)
11. [Author](#author)

---

## Business Problem

A manufacturing supply chain team needs visibility into three important areas:

1. **Supplier Performance:** Which suppliers deliver purchase orders on time and in full?
2. **Demand Fulfilment:** How much customer demand is being fulfilled, and where are the gaps?
3. **Inventory Management:** How much inventory value is held, and how is it distributed across warehouses and categories?

This project addresses these questions by building a layered data pipeline and an interactive Power BI dashboard to support data-driven supply chain analysis and decision-making.

## Key Results

| KPI | Result |
|---|---:|
| Total Demand Orders | 1,200 |
| Total Quantity Ordered | 116,794 |
| Total Quantity Shipped | 105,130 |
| Unfulfilled Quantity | 11,664 |
| Unit Fill Rate | 90.01% |
| Fully Fulfilled Orders | 701 |
| Order Fill Rate | 58.42% |
| Supplier OTIF | 39.31% |
| Inventory Value (Latest Snapshot) | ₹29.27 Cr |

### KPI Definitions

| KPI | Definition |
|---|---|
| Unit Fill Rate | Total quantity shipped / total quantity ordered |
| Order Fill Rate | Fully fulfilled orders / total demand orders |
| Supplier OTIF | Purchase orders delivered on or before the promised date and in the full ordered quantity / total purchase orders due by the reporting cutoff |
| Inventory Value | Sum of (on-hand quantity × unit cost) at the latest inventory snapshot date |

## Project Architecture

The project follows a layered data processing approach:

```text
                 Raw CSV Datasets
                        |
                        v
           Python - Data Cleaning & Validation
                        |
                        v
              Snowflake RAW Layer
           (Internal Stage and COPY INTO)
                        |
                        v
             Snowflake STAGING Layer
            (Structured and Typed Tables)
                        |
                        v
            Snowflake ANALYTICS Layer
       (Supplier, Demand, Warehouse and Inventory)
                        |
                        v
                  Power BI
         (Data Model, DAX and Dashboard)
```

## Dataset Overview

The project uses seven simulated CSV datasets containing **5,157 records**.

| Dataset | Records | Description |
|---|---:|---|
| Suppliers | 20 | Supplier details and supplier tiers |
| Parts | 100 | Part details, categories and unit costs |
| Warehouses | 4 | Warehouse information |
| Demand | 1,200 | Customer demand and shipped quantities |
| Purchase Receipts | 600 | Purchase orders, promised dates and receipt details |
| Inventory Snapshot | 3,200 | Weekly on-hand inventory by part and warehouse |
| Data Dictionary | 33 | Dataset and column definitions |
| **Total** | **5,157** | |

## Methodology

### 1. Python – Data Validation and Exploratory Analysis

Used Python and Pandas to prepare and analyze the source datasets.

- Loaded and profiled seven CSV datasets.
- Checked missing values and duplicate records.
- Validated primary keys and foreign key relationships.
- Tested business rules, including shipped quantity not exceeding ordered quantity.
- Explored supplier performance, demand fulfilment and inventory trends.
- Generated seven processed analytical datasets for further analysis.

### 2. Snowflake – Data Warehousing and SQL Analytics

Implemented a three-layer data structure in Snowflake.

| Layer | Purpose |
|---|---|
| RAW | Loaded original CSV files using internal stages and `COPY INTO` |
| STAGING | Created structured and typed tables for transformation and validation |
| ANALYTICS | Created analytical tables for supplier performance, demand fulfilment, warehouse performance and inventory |

SQL was used for:

- Data validation and quality checks.
- Joins and aggregations.
- Supplier and warehouse performance analysis.
- Demand fulfilment calculations.
- Inventory valuation and category analysis.
- OTIF KPI calculations.

### 3. Power BI – Data Modelling and Dashboard Development

Developed an interactive Executive Overview dashboard using Power BI.

The dashboard includes:

- Supply chain KPI cards.
- Order versus shipment trend analysis.
- Supplier OTIF performance by tier.
- Inventory value by category.
- Demand fulfilment analysis.
- Top categories by quantity ordered.
- Interactive slicers for order date, supplier tier, category and warehouse.

The dashboard uses data modelling and DAX measures to support interactive KPI analysis.

## Key Business Insights

### 1. Demand Fulfilment

The unit fill rate is 90.01%, but the order fill rate is only 58.42%. This indicates that although most of the ordered quantity was shipped, a significant proportion of orders were not fulfilled completely.

### 2. Supplier Delivery Performance

Supplier OTIF stands at 39.31%. Since OTIF requires both on-time delivery and full quantity, further analysis of late deliveries and quantity shortfalls can help identify the main performance gaps.

### 3. Inventory Analysis

The latest inventory snapshot, dated 23 November 2026, shows an inventory value of approximately ₹29.27 crore. Category-level and warehouse-level analysis provides visibility into inventory distribution and supports further investigation of fulfilment differences.

## Power BI Dashboard

### Executive Overview

The current dashboard provides a consolidated view of supply chain performance through KPI cards, trend analysis and interactive visuals.

**Dashboard screenshot:**

*Additional dashboard screenshots will be added as the remaining pages are completed.*

**Power BI report file:** `Power BI/Supply_Chain_Analytics_Cummins.pbix`

## Repository Structure

```text
Inventory-Supplier-Performance-Analytics/
│
├── Data/
│   ├── raw/
│   │   ├── suppliers.csv
│   │   ├── parts.csv
│   │   ├── warehouses.csv
│   │   ├── demand.csv
│   │   ├── purchase_receipts.csv
│   │   ├── inventory_snapshot.csv
│   │   └── data_dictionary.csv
│   │
│   └── processed/
│       ├── supplier_performance.csv
│       ├── warehouse_demand.csv
│       ├── part_demand.csv
│       ├── category_demand.csv
│       ├── part_inventory.csv
│       ├── category_inventory.csv
│       └── inventory_trend.csv
│
├── Notebooks/
│   └── Supply_Chain_Project.ipynb
│
├── SQL/
│   ├── 01_setup.sql
│   ├── 02_load_raw_data.sql
│   ├── 03_staging_tables.sql
│   ├── 04_data_validation.sql
│   └── 05_analytics_tables.sql
│
├── Power BI/
│   └── Supply_Chain_Analytics_Cummins.pbix
│
├── images/
│   └── executive_overview.png
│
└── README.md
```

## Assumptions and Limitations

- All datasets are simulated and do not represent actual company operations.
- Inventory analysis uses periodic weekly snapshots, not a continuous inventory movement ledger.
- Supplier performance is evaluated using a reporting cutoff of **23 November 2026**. Purchase orders not yet due by this date are excluded from the OTIF denominator.
- Supplier performance thresholds, where used, are project-defined assumptions rather than industry standards.
- The dashboard currently contains the Executive Overview page only.
- Inventory value represents on-hand quantity multiplied by the associated part unit cost; it is not a measure of actual financial savings or inventory carrying cost.

## Future Enhancements

- Develop a dedicated Supplier Performance dashboard with delivery delay and quantity shortfall analysis.
- Add Inventory Analysis and Warehouse Performance dashboard pages.
- Explore reorder point and safety stock analysis with exception reporting.
- Implement ABC classification of parts by consumption value.
- Add further business recommendations and dashboard screenshots.

## Author

**Devendra Changra**

B.Sc. Information Technology | Supply Chain Analytics

**Technical Skills:** SQL | Python | Snowflake | Power BI | Excel

- **GitHub:** https://github.com/deven-byte
- **LinkedIn:** https://linkedin.com/in/devendra-changra

