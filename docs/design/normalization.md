# Task 4: Normalisation (UNF → 1NF → 2NF → 3NF)

Source: `data/processed/online_retail_II_anonymised.xlsx`. All rows below are real records from the file. Customer IDs are the anonymised codes (CUST_xxx).

---

## UNF: one invoice holds a repeating group of product lines

Invoice 536365 as one nested record (file rows 1 to 7):

| Invoice | InvoiceDate | Customer ID | Country | Lines (StockCode, Description, Quantity, Price) |
|---|---|---|---|---|
| 536365 | 2010-12-01 08:26 | CUST_040 | United Kingdom | (85123A, WHITE HANGING HEART T-LIGHT HOLDER, 6, 2.55); (71053, WHITE METAL LANTERN, 6, 3.39); (84406B, CREAM CUPID HEARTS COAT HANGER, 8, 2.75); (84029G, KNITTED UNION FLAG HOT WATER BOTTLE, 6, 3.39); (84029E, RED WOOLLY HOTTIE WHITE HEART., 6, 3.39); (22752, SET 7 BABUSHKA NESTING BOXES, 2, 7.65); (21730, GLASS STAR FROSTED T-LIGHT HOLDER, 6, 4.25) |

**Problem:** one invoice holds seven product lines in a single repeating group.

---

## 1NF: one row per line, every value atomic

**Key: (invoice_no, line_no).**

**Why a line number is needed:** the pair (invoice_no, StockCode) is not unique. The same product can appear twice on one invoice with different quantities. For example, invoice 536381 has PHOTO CLIP LINE on line 8 (quantity 1) and on line 20 (quantity 3). The source file has no line ID, so `line_no` is numbered in the order the lines appear within each invoice.

| invoice_no | line_no | StockCode | Description | Quantity | InvoiceDate | Price | Customer ID | Country |
|---|---|---|---|---|---|---|---|---|
| 536365 | 1 | 85123A | WHITE HANGING HEART T-LIGHT HOLDER | 6 | 2010-12-01 08:26 | 2.55 | CUST_040 | United Kingdom |
| 536365 | 2 | 71053 | WHITE METAL LANTERN | 6 | 2010-12-01 08:26 | 3.39 | CUST_040 | United Kingdom |
| 536381 | 8 | 71270 | PHOTO CLIP LINE | 1 | 2010-12-01 09:41 | 1.25 | CUST_023 | United Kingdom |
| 536381 | 20 | 71270 | PHOTO CLIP LINE | 3 | 2010-12-01 09:41 | 1.25 | CUST_023 | United Kingdom |

**Dependency removed:** the repeating group of lines. Each row now holds one line, and every cell holds one value.

---

## 2NF: remove partial dependencies

A partial dependency is an attribute that depends on only part of a composite key. The key here is (invoice_no, line_no), so each attribute falls into one of three groups:

1. **Depends only on `invoice_no`:** InvoiceDate, Customer ID, Country. These move to **INVOICE**.
2. **Depends only on `StockCode`:** Description. This moves to **PRODUCT**.
3. **Depends on the whole key:** Quantity and Price. These stay in **INVOICE_LINE**.

**Why Price stays in INVOICE_LINE:** price could be moved to PRODUCT, but then each product would have a single price. In this sample, 46 stock codes have more than one price, so the price depends on the sale, not on the product. This is a design decision, and it is recorded here so it can be checked.

### INVOICE

| invoice_no | invoice_datetime | customer_id | country |
|---|---|---|---|
| 536365 | 2010-12-01 08:26 | CUST_040 | United Kingdom |
| 536370 | 2010-12-01 08:45 | CUST_002 | France |
| 536381 | 2010-12-01 09:41 | CUST_023 | United Kingdom |

**Dependency removed:** InvoiceDate, Customer ID and Country depended only on invoice_no, so they moved out of the line table.

### PRODUCT

| StockCode | Description |
|---|---|
| 85123A | WHITE HANGING HEART T-LIGHT HOLDER |
| 71053 | WHITE METAL LANTERN |
| 71270 | PHOTO CLIP LINE |
| 22139 | RETROSPOT TEA SET CERAMIC 11 PC (source has a trailing space) |
| POST | POSTAGE |

**Dependency removed:** Description depended only on StockCode, so it moved to its own product table. `POST` is a non-product code, kept here for now (open decision).

### INVOICE_LINE

| invoice_no | line_no | StockCode | Quantity | Price |
|---|---|---|---|---|
| 536365 | 1 | 85123A | 6 | 2.55 |
| 536365 | 2 | 71053 | 6 | 3.39 |
| 536381 | 8 | 71270 | 1 | 1.25 |
| 536381 | 20 | 71270 | 3 | 1.25 |

**Dependency removed:** none further. Quantity and Price depend on the whole key, so they stay here.

---

## 3NF: remove transitive dependencies

A transitive dependency is one that goes through another attribute: `invoice_no → customer_id → country`. Country depends on the customer, not on the invoice, so it moves out of INVOICE.

### COUNTRY

| country_id | country_name |
|---|---|
| 1 | United Kingdom |
| 2 | France |
| 3 | Australia |
| 4 | Netherlands |

**Why a table:** the country name is a repeated value (it appears on about 1,000 rows), so the spec's rule applies. It also stops the same country being spelled two ways.

### CUSTOMER

| customer_id | country_id |
|---|---|
| CUST_040 | 1 |
| CUST_023 | 1 |
| CUST_002 | 2 |
| CUST_003 | 4 |

**Dependency removed:** Country depended on the customer, not on the invoice. It now sits in COUNTRY, linked through a foreign key.

**Assumption:** a customer's country never changes. In the sample, no customer appears with two countries.

### INVOICE (final)

| invoice_no | invoice_datetime | customer_id |
|---|---|---|
| 536365 | 2010-12-01 08:26 | CUST_040 |
| 536370 | 2010-12-01 08:45 | CUST_002 |
| 536381 | 2010-12-01 09:41 | CUST_023 |

**Dependency removed:** the transitive dependency on country. `customer_id` is optional, because invoice 536414 has no customer.

---

## Final tables after 3NF

| Table | Primary key | Foreign keys |
|---|---|---|
| COUNTRY | country_id | none |
| CUSTOMER | customer_id | country_id → COUNTRY |
| INVOICE | invoice_no | customer_id → CUSTOMER (optional) |
| PRODUCT | StockCode | none |
| INVOICE_LINE | (invoice_no, line_no) | invoice_no → INVOICE; StockCode → PRODUCT |

These match the entity design in `entities.md`.

## Open decisions for Phase IV
1. Keep or drop the non-product codes `POST` and `D`.
2. Stock code 22632 has two descriptions. Choose one.
3. The 23 exact duplicate rows: real repeat sales, or duplicate records?


---

# Task 3: Entities and relationships

Source: `data/processed/online_retail_II_anonymised.xlsx` (1,000 rows). Counts below are after removing 23 exact duplicate rows (977 rows).

## Rules applied
- A **repeated value** becomes its own table (for example, the country name).
- A **repeated group** (the products on an invoice) becomes a child table.
- Every **many-to-many** relationship is resolved with a junction table.

## Entities

| Table | Why it is a separate entity | Evidence in the data |
|---|---|---|
| **COUNTRY** | Country name is a repeated value. | 4 distinct countries, repeated across 1,000 rows. |
| **CUSTOMER** | Customer is a separate thing with its own identity. Each customer belongs to one country. | 48 customers. The United Kingdom has 45 of them. No customer has two countries. |
| **INVOICE** | One customer places many invoices. An invoice is a sale event with a date. | 66 invoices. One customer has up to 10 invoices. Each invoice has one date. |
| **PRODUCT** | A product is repeated on many invoices, so its description is stored once. | 590 stock codes. Each code has one description, except 22632 (see quality report). |
| **INVOICE_LINE** | Junction between INVOICE and PRODUCT. It holds the quantity and price for one product on one invoice. | Each invoice has up to 74 products. Each product appears on up to 11 invoices. |

That is 5 related tables, as the spec requires.

## Relationships

| Relationship | Cardinality | Optionality |
|---|---|---|
| COUNTRY → CUSTOMER | 1 to many | Each customer has one country (mandatory on the customer side). |
| CUSTOMER → INVOICE | 1 to many | An invoice may have no customer (1 invoice in the sample, 536414). So optional on the invoice side. |
| INVOICE → INVOICE_LINE | 1 to many | Each line belongs to exactly one invoice (mandatory). |
| PRODUCT → INVOICE_LINE | 1 to many | Each line refers to exactly one product (mandatory). |

**Many-to-many:** PRODUCT and INVOICE are many-to-many (a product appears on many invoices, and an invoice holds many products). `INVOICE_LINE` resolves it.

## Notes
- `COUNTRY` is justified by repetition, not by data volume. Four rows is small, but the spec's rule applies.
- The `POST` and `D` codes are kept as products for now. This is an open decision (see `normalization.md`).
- `INVOICE_LINE` needs its own key `(invoice_no, line_no)`, because `(invoice_no, stock_code)` is not unique (see `normalization.md`, 1NF).


---

# Task 5: Field mapping and cleaning checklist

Source: `data/processed/online_retail_II_anonymised.xlsx` (1,000 rows, 8 columns). Target design: `normalization.md` and `entities.md`.

No raw field is dropped. Every column maps to a target column, and two target columns are generated (`line_no` and `country_id`).

## Field mapping

| Raw field | Target table.column | Type in the file | Target type for Phase IV | Notes |
|---|---|---|---|---|
| Invoice | INVOICE.invoice_no; INVOICE_LINE.invoice_no | text | VARCHAR2 | Must be text, not a number: 10 values start with `C` (cancellations). |
| StockCode | PRODUCT.stock_code; INVOICE_LINE.stock_code | text | VARCHAR2 | Mixes digits and letters (`84406B`) and non-product codes (`POST`, `D`). |
| Description | PRODUCT.description | text | VARCHAR2 | Stored once per StockCode, not per line. |
| Quantity | INVOICE_LINE.quantity | integer | NUMBER (integer) | Negative on cancellation lines. Keep the sign. |
| InvoiceDate | INVOICE.invoice_datetime | datetime | DATE or TIMESTAMP | Keep the time: all lines on one invoice share the same value. |
| Price | INVOICE_LINE.unit_price | decimal | NUMBER(10,2) | Stored on the line, not on PRODUCT (46 codes have more than one price). |
| Customer ID | CUSTOMER.customer_id; INVOICE.customer_id | float (raw) / pseudonym text (processed) | VARCHAR2 for the pseudonym; NUMBER if the raw numbers are used | The processed file holds `CUST_001` to `CUST_048`. Optional: one invoice has no customer. |
| Country | COUNTRY.country_name (via CUSTOMER.country_id) | text | VARCHAR2 | Lookup table. Stored once per country, not per row. |

### Generated columns (not in the raw file)

| Target column | How it is produced | Why |
|---|---|---|
| INVOICE_LINE.line_no | Numbered 1, 2, 3, ... within each invoice, in file order | The raw file has no line ID, and `(invoice_no, StockCode)` is not unique. |
| COUNTRY.country_id | Surrogate key: 1 to 4 | Stable key for the lookup table. |

### Derived information not stored

- **Cancellation flag:** not stored as a column. It can be derived as `invoice_no` starts with `C`, or `quantity < 0`. Storing it separately would duplicate information already in the data.

## Phase IV cleaning checklist

Each item says what to fix and how many rows it affects, based on the quality report.

| # | Field | Problem | Rows affected | Rule to apply in Phase IV |
|---|---|---|---|---|
| 1 | Description | Leading or trailing spaces | 187 | Trim. |
| 2 | Description | Missing | 1 (invoice 536414, StockCode 22139) | Fill from PRODUCT (StockCode 22139 has a description on other rows). |
| 3 | StockCode 22632 | Two different descriptions | 1 code | Choose one description and record the choice. |
| 4 | StockCode | Non-product codes `POST` and `D` | 3 lines | Decide whether they belong in PRODUCT (see open decisions). |
| 5 | Duplicates | Exact duplicate rows | 23 | Decide whether they are real repeat sales or duplicate records, then remove the duplicates you decide on. |
| 6 | Customer ID | Missing | 1 (invoice 536414) | Leave `customer_id` NULL on INVOICE. Do not invent a customer. |
| 7 | Price | Equal to 0 | 1 (invoice 536414, quantity 56) | Investigate. Decide whether the row is valid or should be excluded. Do not force a constraint that fails on this row. |
| 8 | Quantity | Negative (cancellations) | 10 | Keep the sign. Check that each cancellation matches a sale. |
| 9 | Invoice | Starts with `C` | 10 | Store as text. Do not convert to a number. |
| 10 | Country | Spelling variants | 0 | No action needed, but keep the lookup-table rule. |
| 11 | Price, InvoiceDate | Stored as text | 0 | No conversion needed in this file. Check again if the data changes. |

## Open decisions (carried from Task 4)
1. Keep or drop the non-product codes `POST` and `D`.
2. Stock code 22632: which description to keep.
3. The 23 exact duplicate rows: real repeat sales, or duplicate records?
4. Customer ID: confirm with Mr. Maniraguha that the pseudonyms are acceptable (see the dataset card).
