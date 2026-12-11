# Data dictionary

Logical design, matching `erd.png`, `normalization.md` and `field_mapping.md`. Data types and sizes are left out; they are added in Phase IV.

**Column key:**
- **Required:** the column must have a value (not NULL).
- **Unique:** no two rows may have the same value.

## COUNTRY

Lookup table of the countries customers are in.

| Column | Meaning | Required | Unique | Key | Source field |
|---|---|---|---|---|---|
| country_id | Identifier for the country (generated) | Yes | Yes | Primary key | Generated |
| country_name | Country name, e.g. "United Kingdom" | Yes | Yes | None | Country |

## CUSTOMER

One customer account. A customer belongs to one country.

| Column | Meaning | Required | Unique | Key | Source field |
|---|---|---|---|---|---|
| customer_id | Pseudonymised customer code (CUST_001 to CUST_048) | Yes | Yes | Primary key | Customer ID |
| country_id | The customer's country | Yes | No | Foreign key to COUNTRY | Country (through the lookup) |

## INVOICE

One sale event: an invoice raised on a date, for at most one customer.

| Column | Meaning | Required | Unique | Key | Source field |
|---|---|---|---|---|---|
| invoice_no | Invoice number. Cancellations start with `C`. | Yes | Yes | Primary key | Invoice |
| invoice_datetime | Date and time the invoice was raised | Yes | No | None | InvoiceDate |
| customer_id | The customer on the invoice. Empty when no customer is recorded. | No | No | Foreign key to CUSTOMER | Customer ID |

## PRODUCT

One product, identified by its stock code.

| Column | Meaning | Required | Unique | Key | Source field |
|---|---|---|---|---|---|
| stock_code | Product code. Includes non-product codes `POST` and `D` until the open decision is settled. | Yes | Yes | Primary key | StockCode |
| description | Product name | Yes | No | None | Description |

## INVOICE_LINE

One product on one invoice, with its quantity and unit price. This table links INVOICE and PRODUCT.

| Column | Meaning | Required | Unique | Key | Source field |
|---|---|---|---|---|---|
| invoice_no | The invoice this line belongs to | Yes | No | Primary key (part 1), foreign key to INVOICE | Invoice |
| line_no | Position of the line within its invoice (generated) | Yes | No | Primary key (part 2) | Generated |
| stock_code | The product on this line | Yes | No | Foreign key to PRODUCT | StockCode |
| quantity | Units on this line. Negative on cancellations. | Yes | No | None | Quantity |
| unit_price | Price per unit on this invoice | Yes | No | None | Price |

**Composite primary key:** (invoice_no, line_no). Each row is unique by this pair, which is why `line_no` is needed. `(invoice_no, stock_code)` is not unique.

## Constraints to add in Phase IV

These come from the rules above. Phase IV will check them.

| Table | Rule |
|---|---|
| CUSTOMER.country_id | Must exist in COUNTRY |
| INVOICE.customer_id | If present, must exist in CUSTOMER |
| INVOICE_LINE.invoice_no | Must exist in INVOICE |
| INVOICE_LINE.stock_code | Must exist in PRODUCT |
| INVOICE_LINE.unit_price | Should be zero or more. One row has 0 (see `field_mapping.md`, item 7). |
