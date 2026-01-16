# Crime Data Warehouse Design (SQL Server)

## Project Overview
This project focuses on the **design and implementation of an advanced dimensional data warehouse** using SQL Server (SSMS), based on a large-scale, 
pre-cleaned crime dataset from the Los Angeles Open Data Portal (2020–2025).

The goal of the project is not visualization or BI reporting, but **data warehouse architecture and modeling**. Starting from a centralized import table, 
the schema evolves into a **production-style star schema**, enhanced with bridge tables to correctly handle complex many-to-many relationships.

The project emphasizes **correct dimensional modeling, scalability, and analytical flexibility**, following real-world data warehousing practices.

---

## Dataset
The dataset consists of **1,000,000+ crime records** and includes attributes related to:
- Crime classification and sub-classification
- Date and time of occurrence
- Geographic areas
- Victim demographics
- Weapon involvement
- Case status
- Modus Operandi (MO codes)

The dataset used in this project is already cleaned and standardized, originating from an earlier BI-focused project.

- **Dataset** [Google Drive – CSV](https://drive.google.com/file/d/1DE-UmFfxFSM_0ekZji1KiVsjLrIYcy_3/view?usp=sharing)

---

## Data Warehouse Design
The warehouse follows a **star schema architecture** with the following characteristics:

### Core Design
- Central **FactCrime** table capturing individual crime incidents
- Multiple **dimension tables** (date, time, location, victim, weapon, status, crime type)
- Enriched **Date and Time dimensions**, including:
  - Day, month, year attributes
  - Time buckets (e.g. morning, evening, night)

### Advanced Modeling
- **Separation of main vs secondary crime types**
- **Bridge tables** to model many-to-many relationships:
  - Crimes ↔ MO Codes
  - Crimes ↔ Secondary crime classifications
- Normalization of multi-valued attributes to preserve analytical correctness

This design avoids data duplication and supports flexible analytical queries across multiple dimensions.

---

## SQL Implementation
All logic is implemented exclusively in **SQL Server (SSMS)**.

The implementation covers:
- Schema creation for fact, dimension, and bridge tables
- Index creation to optimize joins and fact table loading
- Data loading logic using `INSERT INTO ... SELECT` patterns
- Explicit handling of N:N relationships via bridge tables

---


### Script Description
- **01_core_schema_creation.sql**  
  Creates the central import table, all dimension tables, and the fact table.

- **02_bridge_schema_creation.sql**  
  Creates bridge tables required for many-to-many relationships.

- **03_indexes.sql**  
  Defines indexes on dimension keys and foreign keys to improve performance.

- **04_table_data_import.sql**  
  Loads data from the central import table into dimensions and the fact table.

- **05_bridge_data_import.sql**  
  Populates bridge tables, including parsing and explosion logic for multi-valued fields.

---

## How to Use
1. Create an empty SQL Server database
2. Execute the scripts in numerical order (`01` → `05`)
3. Review the resulting schema and relationships in SSMS

The project is designed to be self-contained at the schema and modeling level.

---

## Key Learning Outcomes
- Practical dimensional modeling beyond basic star schemas
- Correct handling of many-to-many relationships using bridge tables
- Separation of analytical concerns through normalized design
- Performance-aware indexing strategies
- End-to-end warehouse construction using SQL only

---

## Author
Stergios Separdanis  
MSc Information Systems (Data Analytics & Data Warehousing)