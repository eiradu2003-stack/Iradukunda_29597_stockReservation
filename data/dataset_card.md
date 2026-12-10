# Dataset Card: Online Retail II

**Project:** Warehouse Stock Reservation and Overselling Prevention for Online Orders
**Student:** Iradukunda Emmanuel (ID 29597)
**Course:** INSY 8311 – Database Development with PL/SQL

---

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
| Time period | 1 December 2009 to 9 December 2011 |
| Records | About 1,067,371 |
| Variables | 8 |
| Original file | `online_retail_II.xlsx` (about 43.5 MB) |

## 2. Description

The dataset contains the transactions of a UK-based, registered, non-store online retailer. The retailer mainly sells unique all-occasion gift-ware, and many of its customers are wholesalers.

## 3. Variables

| Variable | Meaning | Used in the project as |
|---|---|---|
| InvoiceNo | 6-digit invoice number. Starts with "C" for a cancellation. | ORDERS key; cancellation flag |
| StockCode | 5-digit product code | PRODUCTS key |
| Description | Product name | PRODUCTS.description |
| Quantity | Units on the line | ORDER_ITEMS.quantity |
| InvoiceDate | Date and time of the transaction | ORDERS.order_date |
| UnitPrice | Price per unit, in pounds sterling | PRODUCTS.unit_price |
| CustomerID | 5-digit customer number | CUSTOMERS key |
| Country | Customer's country | CUSTOMERS.country |

## 4. Requirements Check (Brief, Section 4)

| Requirement | Met? | How |
|---|---|---|
| Real data | Yes | Actual transactions from a real retailer |
| At least a few hundred records | Yes | About 1 million records |
| Licence allows educational use | Yes | CC BY 4.0, with attribution |
| No personal information identifying real people | Yes | CustomerID values are numeric codes only; no names or contact details are used |

## 5. Known Data Quality Issues

These must be confirmed when the data is loaded (Phase II). Update this section with the actual counts.

- **Missing values:** some rows have no CustomerID or Description.
- **Cancellations:** invoices starting with "C" are cancellations.
- **Negative or zero quantities:** may appear on cancellation or adjustment lines.
- **Duplicate rows:** may exist and must be checked.
- **Price issues:** some prices may be zero or invalid.

## 6. Data Not Present in the Source

The dataset records what was sold. It does not contain warehouse stock or reservations. The following are therefore **generated and labelled as simulations**:

| Simulated data | Table | Purpose |
|---|---|---|
| Starting stock for each product | WAREHOUSE_STOCK | Gives the database a realistic balance to protect |
| Restock records | RESTOCK_LOG | Makes stock levels change over time |
| Pending reservations | RESERVATIONS | Tests the expiry and release logic |

Simulated values are not presented as recorded warehouse data anywhere in the project.

## 7. Privacy and Ethics

- CustomerID values are numeric codes assigned by the source.
- No names, addresses or contact details are used.
- The project does not attempt to identify any customer.

## 8. Access and Storage

- **Download:** from the UCI link above, as `online_retail_II.xlsx`.
- **Repository:** the raw file is not uploaded unless the licence and file size allow it. The download link and steps are kept in this card instead.
- **Working copy:** cleaned data is stored in the `data/` folder and loaded into Oracle in Phase IV.

## 9. Preparation Steps

1. Download the file from the UCI link.
2. Export the spreadsheet to CSV, keeping the original column names.
3. Check for missing, duplicate and invalid values (see Section 5).
4. Mark cancelled invoices (those starting with "C").
5. Generate the simulated stock and restock data (see Section 6).
6. Record each step and its result in the project log.

## 10. Limitations

- The retailer is UK-based, and the period is 2009–2011. The data may not reflect current retail behaviour or conditions in Rwanda.
- Stock and reservation data are simulated, so the system's results depend on the simulation rules chosen.
- Only one retailer is represented, so patterns may not generalise to other sellers.

## 11. Citation

Chen, D. (2012). *Online Retail II* [Data set]. UCI Machine Learning Repository. https://doi.org/10.24432/C5CG6D
