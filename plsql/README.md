# Phase V: PL/SQL development

**Name:** Iradukunda Emmanuel
**Student ID:** 29597
**Group:** wed
**Project:** Warehouse Stock Reservation (stock)
**PDB:** wed_29597_emmanuel_stock_db

---

## 1. What this phase does, in plain words

The database already holds the sales data from Phase IV. This phase adds the rules and actions that change that data, written inside the database itself. For example, "a sale must have a real product and a quantity that isn't zero" is a rule the database enforces, not something each screen has to remember.

Phase IV holds sales only: countries, products, customers, invoices and invoice lines. The stock and reservation tables from the project idea were not part of Phase IV, so this phase works on the sales tables.

### Words used in this document

- **Function:** code that calculates or checks something and gives back one answer. It doesn't change data.
- **Procedure:** code that does an action, such as adding or deleting rows. It may send results back through its parameters.
- **Package:** a container that groups related procedures and functions together. Parts can be hidden from other users.
- **IN, OUT, IN OUT:** the direction of a parameter. IN is a value passed in. OUT is a value sent back. IN OUT is a value passed in, changed, and sent back.
- **Savepoint:** a marker inside a transaction. If something fails after it, we can undo only the work done since the marker.
- **Cascade:** when deleting a parent row also deletes its child rows automatically. Here, deleting an invoice deletes its lines.
- **Window function:** an analysis that looks at other rows near the current one, such as the row before it, or the rows for the same country. It returns a result for each row without collapsing the rows into one.

---

## 2. Objects and the order to run them

Run the folders in this order: **functions first, then procedures, then packages**. A procedure can only use a function that already exists.

| Folder | File | Kind | What it does |
|---|---|---|---|
| functions/ | 01_fn_validate_line | Function | Checks a quantity and price. Returns "OK" or a message. |
| functions/ | 02_fn_line_total | Function | Calculates the value of one line, rounded to 2 decimals. |
| functions/ | 03_fn_customer_spend | Function | Returns how much one customer has spent. Refuses unknown customers. |
| procedures/ | 01_pr_record_sale | Procedure (IN, OUT) | Records one line of a sale. Creates the invoice if it is new. |
| procedures/ | 02_pr_cancel_invoice | Procedure (IN, IN OUT) | Cancels an invoice and its lines. |
| procedures/ | 03_pr_purge_dormant_customers | Procedure (OUT, bulk) | Deletes customers who have no invoices, in batches. |
| packages/ | 01_pkg_customer | Package | Registers new customers. The helper rules inside are hidden. |
| analytics/ | 01 to 04 | Queries | Four window-function analyses. |

---

## 3. Design questions

### Question 1: Which business problem does each subprogram solve, and why should the logic live in the database?

Each piece of code solves one problem:

- **`fn_validate_line`** answers: "Is this line allowed?" It stops a zero quantity, a negative price, or a price with too many decimals from being saved.
- **`fn_line_total`** answers: "What is this line worth?" Every report uses the same rounding rule.
- **`fn_customer_spend`** answers: "How much has this customer spent?" It refuses an unknown customer, so a typo is not shown as "zero spend".
- **`pr_record_sale`** answers: "Record this sale line." It checks the product, the customer and the invoice before saving anything.
- **`pr_cancel_invoice`** answers: "Cancel this invoice." It removes the whole sale, not just part of it.
- **`pr_purge_dormant_customers`** answers: "Clean up customers who never bought anything." It works through many rows at once.
- **`pkg_customer.pr_register_customer`** answers: "Add a new customer." It checks the customer code and the country.

**Why the database and not the application?** The same rules are needed by every screen, report and import. If the rules live in the database, every program that writes sales gets the same checks, and a new application cannot skip them. The database also runs close to the data, so bulk work is faster there.

### Question 2: How will the code keep working if a column's type or size changes?

- Variables take their type from the column with `%TYPE`, for example `invoice.customer_id%TYPE`. If the column becomes longer, the variable follows it automatically.
- Procedure and function parameters have no fixed length, so they don't need changing.
- The one place where sizes are written by hand is in `fn_validate_line`: the largest quantity (999999) and the largest price (below 100000000). These match the column definitions NUMBER(6) and NUMBER(10,2). If a column changes, update these two named values, and nothing else needs to change.

### Question 3: Which values might change, and how do we keep them out of the code?

- **Limits:** kept as named constants (`c_max_quantity`, `c_max_price`). A reader sees what the number means, and only one line changes.
- **Batch size:** kept as a named constant (`c_batch_size`) in the purge procedure.
- **Error codes:** -20001 to -20009. Each one is listed in the header of the script that uses it, so they are easy to find.
- **Customer code rule:** the "CUST" prefix and 10-character limit are written once, in the package, and used everywhere through that package.

### Question 4: Which Oracle errors can each subprogram raise, and what does the user see?

We check for the likely problems before saving anything, so the user gets a clear message. Any error that still gets through is passed on after the work is undone.

| Subprogram | Error code | What the user sees |
|---|---|---|
| pr_record_sale | -20001 | The validation message, for example "Quantity cannot be zero." |
| pr_record_sale | -20003 | "Product code does not exist: [code]" |
| pr_record_sale | -20004 | "Customer does not exist: [code]" |
| pr_record_sale | -20007 | "Invoice [no] belongs to a different customer." |
| pr_cancel_invoice | -20006 | "Invoice not found: [no]" |
| pkg_customer.pr_register_customer | -20008 | "Customer code must start with CUST and be 10 characters or fewer." |
| pkg_customer.pr_register_customer | -20005 | "Country not found: [name]" |
| pkg_customer.pr_register_customer | -20009 | "Customer already exists: [code]" (a duplicate key error, shown in plain words) |
| fn_customer_spend | -20004 | "Customer does not exist: [code]" |
| pr_purge_dormant_customers | Any | The original error, after the cursor is closed and the work is undone |

### Question 5: Where should each COMMIT happen, and why?

**COMMIT happens in the calling program, never inside these subprograms.**

A sale is an invoice plus one or more lines. Suppose the first line saves and the second line fails. If each procedure committed by itself, the first line would stay in the database with no matching sale. Instead, each procedure places a savepoint when it starts. If it fails, it undoes only its own work. The caller decides when everything is final, so several sales can succeed or fail together. The tests show this (test R1).

### Question 6: What does each window-function result tell us, and what decision could someone make from it?

- **Analytics 1, top products per country (DENSE_RANK):** Ranks products by revenue inside each country. A manager could keep more stock of the top products in that country.
- **Analytics 2, running total and change from the previous day (SUM OVER, LAG):** Shows whether daily sales are rising or falling. A manager could move a restock earlier when sales jump.
- **Analytics 3, days between a customer's orders (LAG per customer):** Shows how often each customer buys. Short gaps mark regular buyers who may need stock held for them. Long gaps mark customers who may have stopped buying.
- **Analytics 4, top customers and their share of country spend (ROW_NUMBER, RATIO_TO_REPORT):** Shows how much each country relies on its best customers. If a few customers account for most of the spend, a reservation rule for them matters most.

Interpretations and numbers go in `screenshots/` after you run the queries.

### Question 7: How will you prove every object compiled without errors?

`tests/00_compile_check.sql` does two checks:

1. Lists the seven objects and shows their status. Each must say **VALID**.
2. Lists any compilation errors. This must return **no rows**.

The script uses the `DBA_` views, because you run it as SYSDBA, and the `USER_` views would show SYS's objects instead of yours.

### Question 8: What naming convention will you use, and why does it matter?

| Thing | Prefix | Example |
|---|---|---|
| Function | `fn_` | `fn_line_total` |
| Procedure | `pr_` | `pr_record_sale` |
| Package | `pkg_` | `pkg_customer` |
| Cursor | `cur_` | `cur_dormant` |
| Type | `t_` | `t_customer_ids` |
| Constant | `c_` | `c_batch_size` |
| Parameter | `p_` | `p_invoice_no` |
| Variable | `v_` | `v_count` |
| Savepoint | `sp_` | `sp_record_sale` |
| Error | numbered, -20001 upward | `-20003` |

**Why it matters:** the prefix tells a reader what kind of thing a name is, before they look at the code. When you read `p_quantity` you know it is a parameter. When you read `v_count` you know it is a local variable. Exceptions are not given names here, because errors are raised with `RAISE_APPLICATION_ERROR` and a number, which every user of the code can read.

---

## 4. Testing

The test script `tests/01_tests_phase5.sql` runs every subprogram with normal, edge and invalid inputs. Each line of output shows the expected result, the actual result, and PASS or FAIL.

### Test 1: Normal inputs that should succeed

- F1: a normal line (quantity 2, price 1.25) passes validation.
- P1: the first line of a new sale is saved, with line number 1.
- P2: a second line on the same invoice is saved, with line number 2.
- P8: a cancelled invoice removes its 2 lines.
- K1: a new customer is registered.
- U1: the purge runs without error.

### Test 2: Edge cases on the business rules

- F2: a quantity of zero is rejected.
- F4: a price of zero is allowed. Those lines are flagged for review in the cleaning step.
- F5: a negative price is rejected.
- F6: a price with three decimal places is rejected.
- K5: a customer with no invoices has spend of zero.
- P2: a second line on the same invoice gets the next line number.

### Test 3: Invalid inputs, and the error each one raises

- P3: quantity zero, error -20001.
- P4: product code that does not exist, error -20003.
- P5: customer that does not exist, error -20004.
- P6: invoice belonging to a different customer, error -20007.
- P7: invoice number longer than 10 characters, error -20007.
- P9: cancelling an invoice that does not exist, error -20006.
- K2: registering a customer who already exists, error -20009.
- K3: customer code without the CUST prefix, error -20008.
- K4: unknown country, error -20005.
- F3 and F8: a non-whole quantity, and a spend lookup for an unknown customer.

### Test 4: How results are recorded

- The script prints one line per test: ID, description, expected, actual, and PASS or FAIL.
- Copy the output into `tests/results.txt`.
- Take screenshots of the same output, with your PDB name visible, and save them in `screenshots/`.

### Test 5: Proof that a failure part-way leaves data unchanged

- R1 is the proof. The test makes one successful sale, then a sale that fails, and rolls back to the savepoint set before them. The number of lines before and after is compared, and they match.
- At the end, the script rolls back all test changes, so no test rows remain in the database.

---

## 5. Known limits

- **Speed:** the analytics read the whole table, about 1 million lines. Run each query once, and record how long it takes.
- **Cancellations are permanent:** cancelling an invoice deletes its lines. There is no audit table, so a cancelled sale cannot be recovered from this database.
- **Purge is a maintenance job:** it deletes customers with no invoices. Run it on purpose, not from the application.
- **Stock tables:** the reservation logic from the project idea is not covered here, because those tables were not part of Phase IV.
