Dataset Card: Online Retail II

Project: Warehouse Stock Reservation and Overselling Prevention for Online Orders
Student: Iradukunda Emmanuel (ID 29597)
Course: INSY 8311 – Database Development with PL/SQL

## 1. Dataset Overview

| Item | Detail |
|---|---|
| Dataset name | Online Retail II |
| Publisher | UCI Machine Learning Repository |
| Original author | Chen, D. (2012) |
| Source link | https://archive.ics.uci.edu/dataset/502/online+retail+ii |
| DOI | https://doi.org/10.24432/C5CG6D |
| Licence | Creative Commons Attribution 4.0 (CC BY 4.0) |
| Data type | Transactional sales records |
| Time period (full dataset) | 1 December 2009 to 9 December 2011 |
| Records (full dataset) | About 1,067,371 |
| Variables | 8 |
| Original file | online_retail_II.xlsx (about 43.5 MB) |
| **Sample used in this project** | `online_retail_II_sample.xlsx`: 1,000 records, 1 December 2010 08:26 to 12:43 (66 invoices) |
| Format of the sample | Microsoft Excel (.xlsx), one sheet named `Sheet1` |
| Date collected | [fill in the date you downloaded the file] |
| What one record represents | One product line on one customer invoice |

## 2. Description

The dataset contains the transactions of a UK-based, registered, non-store online retailer. The retailer mainly sells unique all-occasion gift-ware, and many of its customers are wholesalers.

## 3. Variables

The header names in the file differ from the UCI documentation in three places: `Invoice`, `Price` and `Customer ID`. The table uses the names in the file.

| Variable (UCI) | Name in file | Meaning | Used in the project as |
|---|---|---|---|
| InvoiceNo | Invoice | 6-digit invoice number. Starts with "C" for a cancellation. | INVOICE.invoice_no and INVOICE_LINE.invoice_no. The cancellation flag is not stored; it is derived from the "C" prefix. |
| StockCode | StockCode | 5-digit product code (plus a few non-product codes such as `POST` and `D`) | PRODUCT.stock_code and INVOICE_LINE.stock_code |
| Description | Description | Product name | PRODUCT.description |
| Quantity | Quantity | Units on the line | INVOICE_LINE.quantity |
| InvoiceDate | InvoiceDate | Date and time of the transaction | INVOICE.invoice_datetime |
| UnitPrice | Price | Price per unit, in pounds sterling | INVOICE_LINE.unit_price (not PRODUCT: 46 stock codes have more than one price in the sample) |
| CustomerID | Customer ID | Customer number | CUSTOMER.customer_id (pseudonymised as CUST_001 to CUST_048 in the processed copy) and INVOICE.customer_id |
| Country | Country | Customer's country | COUNTRY.country_name, through CUSTOMER.country_id |

## 4. Requirements Check (Brief, Section 4)

| Requirement | Met? | How |
|---|---|---|
| Real data | Yes | Actual transactions from a real retailer |
| At least a few hundred records | Yes | The working sample has 1,000 records. The full file has about 1 million. |
| Licence allows educational use | Yes | CC BY 4.0, with attribution |
| No personal information identifying real people | Yes | Customer IDs are numeric codes with no names or contact details. The processed copy replaces them with pseudonyms (CUST_001 to CUST_048), because the brief treats ID numbers as personal data. |

## 5. Data Quality Issues (counts for the sample)

These counts were measured on the 1,000-record sample. Nothing has been fixed yet; fixes are made in Phase IV.

| Check | Count |
|---|---|
| Records | 1,000 |
| Exact duplicate rows | 23 (977 distinct) |
| Missing Description | 1 (invoice 536414, StockCode 22139) |
| Missing Customer ID | 1 (same row as above) |
| Missing InvoiceDate | 0 |
| Negative Quantity (cancellation lines) | 10 |
| Zero Quantity | 0 |
| Price equal to 0 | 1 (same row as above: quantity 56, no customer) |
| Invoice numbers starting with "C" | 10 lines |
| Non-product StockCodes (`POST`, `D`) | 3 lines |
| Descriptions with leading or trailing spaces | 187 lines |
| StockCodes with two different descriptions | 1 (22632: "HAND WARMER RED POLKA DOT" and "HAND WARMER RED RETROSPOT") |
| StockCodes with more than one unit price | 46 |
| Spellings of the same country | 0 (4 distinct values: United Kingdom, France, Australia, Netherlands) |
| (Invoice, StockCode) pairs that are not unique after removing exact duplicates | 32 |
| Prices or dates stored as text | 0 |

## 6. Data Not Present in the Source

The dataset records what was sold. It does not contain warehouse stock or reservations. The following are therefore generated and labelled as simulations:

| Simulated data | Table | Purpose |
|---|---|---|
| Starting stock for each product | WAREHOUSE_STOCK | Gives the database a realistic balance to protect |
| Restock records | RESTOCK_LOG | Makes stock levels change over time |
| Pending reservations | RESERVATIONS | Tests the expiry and release logic |

Simulated values are not presented as recorded warehouse data anywhere in the project.

These simulated tables are not part of the Phase II design, which covers only the sales data. Decide whether they appear in the Phase III or IV design.

## 7. Privacy and Ethics

- Customer IDs are numeric codes assigned by the source. In the processed copy they are pseudonymised (CUST_001 to CUST_048). The mapping is not stored in the repository.
- No names, addresses or contact details are used.
- The project does not attempt to identify any customer.
- The raw file is kept unedited, as the brief requires, so it still contains the original customer numbers. Do not share it outside the project.

## 8. Access and Storage

- **Download:** from the UCI link above, as `online_retail_II.xlsx`. The full file is not uploaded to the repository.
- **Raw sample:** `data/raw/online_retail_II_sample.xlsx`, unedited. SHA-256: `88f4c58ee8393cac9a89fa1dd834a2ff3e5a5cacc94ae2e14158733d2b29cf6e`
- **Processed sample:** `data/processed/online_retail_II_anonymised.xlsx`, with pseudonymised customer IDs. This copy is used for all later phases.
- **Working copy:** cleaned data is stored in `data/` and loaded into Oracle in Phase IV.

## 9. Preparation Steps

1. Download the file from the UCI link. *(Done for the sample.)*
2. Extract a 1,000-record sample and keep the original column names in .xlsx format. *(Done.)*
3. Check for missing, duplicate and invalid values (see Section 5). *(Done: counts recorded.)*
4. Mark cancelled invoices (those starting with "C"). *(Done: 10 lines identified. Stored as a derived flag, not a column.)*
5. Anonymise customer IDs in the processed copy. *(Done.)*
6. Generate the simulated stock and restock data (see Section 6). *(Phase III or IV.)*
7. Record each step and its result in the project log.

## 10. Limitations

- The retailer is UK-based, and the period is 2009–2011. The data may not reflect current retail behaviour or conditions in Rwanda.
- The working sample covers one morning (1 December 2010). It cannot show seasonal or weekly patterns.
- Stock and reservation data are simulated, so the system's results depend on the simulation rules chosen.
- Only one retailer is represented, so patterns may not generalise to other sellers.

## 11. Citation

Chen, D. (2012). Online Retail II [Data set]. UCI Machine Learning Repository. https://doi.org/10.24432/C5CG6D
