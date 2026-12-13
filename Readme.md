# Warehouse Stock Reservation and Overselling Prevention for Online Orders

## Phase VII — Documentation, Innovation and Final Presentation

> **Project status:** Draft presentation/documentation structure. Replace every item marked `TODO` with verified information from your own project before submission. Do not claim a feature works until you have run it successfully on your own Oracle PDB.

## 1. Project identity

| Field | Details |
|---|---|
| Project title | Warehouse Stock Reservation and Overselling Prevention for Online Orders |
| Student name | IRADUKUNDA Emmanuel |
| Student ID | 29597 |
| Group | TODO: enter your group |
| Course | INSY 8311 — Database Development with PL/SQL |
| PDB | `emmanuel_pdb` |
| Innovation | SmartStock Guardian — Smart Automation using Oracle `DBMS_SCHEDULER` |
| GitHub repository | TODO: insert your repository URL |
| Instructor | Eric Maniraguha |

## 2. Problem statement

Online orders can compete for the same warehouse stock. If the system does not reserve stock safely, multiple orders may be accepted for units that are no longer available. Expired reservations can also leave stock unavailable until someone manually checks and releases it. Warehouse staff need reliable stock availability and timely warnings when inventory is running low.

## 3. Proposed solution and objectives

The project aims to manage product stock and reservations through an Oracle database and PL/SQL business logic.

Specific objectives:
- Maintain product and customer order information.
- Record stock reservations with quantities, statuses and expiry times.
- Validate available stock before confirming a reservation.
- Release expired reservations without restoring the same quantity more than once.
- Monitor stock against a reorder threshold and record actionable alerts.
- Apply database security, rule enforcement and auditing.

**Important design rule:** the reservation procedure must protect concurrent stock updates. A scheduler is not a substitute for transaction-safe reservation logic. Use appropriate row locking and re-check available quantity inside the transaction.

## 4. Data and database design

### Existing tables visible in the supplied SQL Developer screenshot

- `COUNTRY`
- `CUSTOMER`
- `INVOICE`
- `INVOICE_LINE`
- `PRODUCT`

The screenshot shows these table names, but it does not reveal their columns, constraints or relationships. Document the actual schema from your database; do not assume column names.

### Tables required for the reservation innovation

Check your schema before creating these. Add only tables that do not already exist and adapt columns/foreign keys to your actual design.

| Suggested table | Purpose |
|---|---|
| `RESERVATIONS` | Reservation customer/product, quantity, expiry and status |
| `ALERTS` | Low-stock alerts and resolution status |
| `STOCK_MOVEMENTS` | Traceable stock additions, sales, reservations and releases |

Insert your final ERD image and data dictionary here:
- ERD: `docs/design/erd.png`
- Data dictionary: `docs/design/data_dictionary.md`

## 5. Business logic and rules

The project should keep business rules in PL/SQL procedures, functions, packages and triggers.

Suggested responsibilities (adapt names to the code you actually implement):

| Component | Responsibility |
|---|---|
| Reservation procedure | Validate stock and create a reservation safely |
| Reservation release procedure | Expire eligible reservations and restore stock once |
| Reorder monitoring procedure | Find products at or below their reorder threshold |
| Alert handling procedure | Avoid duplicate unresolved alerts and resolve alerts after replenishment |
| Triggers | Enforce the project's required database rules and record audit outcomes |

Do not describe these components as completed until they exist and have been tested.

## 6. Innovation — SmartStock Guardian

**Selected option:** Smart Automation using Oracle `DBMS_SCHEDULER`.

SmartStock Guardian is the proposed automated reservation-recovery and reorder-monitoring mechanism.

### Process A — Reservation recovery
1. A scheduled PL/SQL procedure searches for reservations whose expiry time has passed and whose status is still eligible for expiry.
2. It changes the reservation status and restores the corresponding reserved quantity in a single transaction.
3. The status condition ensures that a reservation is not released twice.
4. The procedure records or exposes its outcome for verification.

### Process B — Reorder monitoring
1. A scheduled procedure checks each product's available quantity against its configured reorder level.
2. When available quantity is at or below the threshold, it checks for an existing unresolved alert.
3. It creates an alert only when one does not already exist.
4. When replenishment raises stock above the threshold, the system can mark the related alert as resolved.

### Why this is useful
- Reduces manual checking of expired reservations.
- Returns expired reserved stock to availability.
- Gives earlier warning of low inventory.
- Avoids repeated unresolved alerts for the same product.
- Improves traceability when combined with stock-movement records and auditing.

### Scheduler jobs

| Suggested job | Calls | Schedule |
|---|---|---|
| `JOB_RESERVATION_RECOVERY` | Reservation recovery procedure | Hourly (or approved project interval) |
| `JOB_REORDER_MONITOR` | Reorder monitoring procedure | Hourly (or approved project interval) |

The scheduler jobs should call PL/SQL procedures. They should not contain a second copy of the business rules.

### Live evidence to capture
- Scheduler job definitions and enabled state.
- Job run history and execution status.
- Reservation row before and after expiry processing.
- Product stock before and after stock release.
- Alert row created for a low-stock product.
- Second monitoring run proving duplicate unresolved alerts are not added.
- Alert resolution after replenishment, if implemented.

**Email note:** `UTL_MAIL` is optional and depends on SMTP configuration in the Oracle environment. Do not claim email delivery unless it has been configured and tested.

## 7. Security and auditing

Prepare live evidence from your own PDB for the following course requirements:
- A required weekday/holiday rule blocks a prohibited operation and returns a clear message.
- The denied attempt is recorded in the audit log with user, date, table, operation and result.
- A user without required privileges is denied access.
- An SQL-injection test fails because the code uses safe practices such as bind variables.
- The innovation connects with appropriate privileges and cannot bypass PL/SQL rules.

Add the actual trigger, privilege and audit object names from your implementation. Do not invent names or screenshots.

## 8. Data pipeline

Use this sequence in `docs/pipeline/data_pipeline.png`:

1. **Data source (Phases 0 and II):** identify the real dataset, source link, licence, size and raw file.
2. **Quality check and design (Phase II):** document data-quality issues, normalization from UNF to 3NF, ERD and data dictionary.
3. **Database (Phase III):** show the `emmanuel_pdb` PDB, database user and tablespaces used.
4. **Cleaning and loading (Phase IV):** show how raw values were cleaned and loaded into Oracle tables.
5. **Business logic (Phase V):** show actual procedures, functions, packages, cursors and analytical queries.
6. **Rules, security and auditing (Phase VI):** show triggers, allowed/denied actions and audit log.
7. **Innovation (Phase VII):** show `DBMS_SCHEDULER` jobs and the PL/SQL procedures they call.
8. **Final results (Phase VII):** show verified reservation updates, stock quantities and alerts.

## 9. Challenges and future work

Only include challenges you actually encountered. Possible topics to evaluate and document:
- Maintaining correct stock when two customers attempt to reserve at the same time.
- Preventing stock from being restored twice when a scheduler job is rerun.
- Avoiding duplicate low-stock alerts.
- Handling transaction failures and scheduler job errors.
- Configuring SMTP if email notification is added.

Possible future improvements:
- A warehouse dashboard or user interface connected securely to the PDB.
- Email notifications after SMTP is configured.
- Reorder recommendations based on sales history.
- Multi-warehouse stock allocation.
- More detailed monitoring and recovery reporting.

## 10. Final presentation — maximum 10 slides

### Slide 1 — Title
Project title, student name, ID, group, course, instructor, PDB and GitHub link.

### Slide 2 — Problem
Explain how competing online orders can lead to overselling and how expired reservations can make stock appear unavailable.

### Slide 3 — Proposed solution
Explain stock validation, reservation expiry, automatic stock recovery and reorder alerts.

### Slide 4 — Data and database design
Show the actual dataset/source, ERD, normalization and main tables. The currently visible SQL Developer table names include `COUNTRY`, `CUSTOMER`, `INVOICE`, `INVOICE_LINE` and `PRODUCT`.

### Slide 5 — Business process
Insert the Phase I swimlane diagram and explain the customer, online ordering and warehouse steps.

### Slide 6 — PL/SQL approach
Show the actual procedures, functions, package and their responsibilities. Explain how the reservation operation protects available stock.

### Slide 7 — Triggers, security and auditing
Demonstrate a blocked operation and its audit record. Explain access control and SQL-injection protection.

### Slide 8 — Innovation: SmartStock Guardian
Run the scheduler jobs live on `emmanuel_pdb`. Show job history and the resulting reservation, product and alert table changes.

### Slide 9 — Results and data pipeline
Insert `docs/pipeline/data_pipeline.png` and show verified final results.

### Slide 10 — Conclusion and future work
Summarize the achieved objectives, real challenges, solutions and realistic next improvements.

## 11. Live demonstration order

1. Open the GitHub repository and README.
2. Connect to Oracle and show the PDB name `emmanuel_pdb`.
3. Run one implemented procedure and one function; show their results.
4. Demonstrate a denied action and its audit record.
5. Run the innovation jobs and inspect the database changes.
6. Present the data pipeline and explain your code.

## 12. Repository checklist

Follow the Phase VII required structure and adapt it to your repository:

```text
project-root/
├── README.md
├── data/
│   ├── raw/
│   └── dataset_card.md
├── docs/
│   ├── research/
│   ├── proposal/
│   ├── business_process/
│   ├── design/
│   ├── pipeline/
│   │   └── data_pipeline.png
│   ├── presentation/
│   └── phase6_report.pdf
├── database/
│   └── setup/
├── plsql/
│   ├── procedures/
│   ├── functions/
│   ├── packages/
│   ├── analytics/
│   └── triggers/
├── queries/
├── tests/
├── trace/
│   └── TKPROF output file (generated from your own trace)
├── innovation/
│   ├── README.md
│   ├── procedures/
│   ├── scheduler/
│   └── screenshots/
└── screenshots/
```

## 13. References

Add the real dataset reference, Oracle documentation used, course materials and any other sources in APA format. Do not list sources you did not consult.

---
**Submission reminder:** replace all TODO fields, use actual screenshots and source code, verify every script on your own PDB, and ensure no passwords or connection secrets are committed to GitHub.
