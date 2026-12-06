# DMERS PostgreSQL implementation package

This package is the first implementation draft aligned to the revised DMERS Logical Database Design (Chapter 4, v2). It uses a dedicated PostgreSQL schema named `dmers`.

## Files and execution order

1. **`dmers_postgresql_schema.sql`** — creates the 37 tables, primary/alternate keys, foreign keys, checks, indexes, derived-value views, audit triggers, workflow functions, and maintenance/validation triggers.
2. **`dmers_postgresql_sample_data.sql`** — inserts synthetic demonstration data for one disaster, a shelter, a rescue team and mission, a volunteer, inventory batches and transactions, a relief distribution, a victim, medical assistance, and a notification.
3. **`dmers_postgresql_tests.sql`** — executes smoke/integrity checks for table count, stock reconciliation, distribution reconciliation, shelter occupancy, derived values, uniqueness, expiry restrictions, append-only records, deployment uniqueness, and terminal-state behavior.

Use a **new/empty database** for the first run. The schema script deliberately does not drop or overwrite existing DMERS tables.

### Option A — pgAdmin

Create an empty database, for example `dmers_project`. Open that database's **Query Tool**, load `dmers_postgresql_schema.sql`, and execute the complete script. After it completes successfully, execute `dmers_postgresql_sample_data.sql`, followed by `dmers_postgresql_tests.sql`. Execute `dmers_postgresql_demo_queries.sql` after that when you want query result screenshots.

The test script prints `NOTICE` messages for each passed check and then returns summary queries. A failure raises an exception with the test ID and reason. An optional **`dmers_postgresql_demo_queries.sql`** file provides nine report-friendly SELECT queries for screenshots/results.

### Option B — psql

From the folder containing the files, run the following commands (replace the username/database if yours differ):

```bash
createdb -U postgres dmers_project
psql -v ON_ERROR_STOP=1 -U postgres -d dmers_project -f dmers_postgresql_schema.sql
psql -v ON_ERROR_STOP=1 -U postgres -d dmers_project -f dmers_postgresql_sample_data.sql
psql -v ON_ERROR_STOP=1 -U postgres -d dmers_project -f dmers_postgresql_tests.sql
psql -v ON_ERROR_STOP=1 -U postgres -d dmers_project -f dmers_postgresql_demo_queries.sql
```

If the database already exists, omit `createdb` and verify that it is empty before running the schema script.

## What the implementation enforces

- The revised table count: 33 entity tables plus 4 associative tables, giving 37 relational tables.
- Required primary/foreign keys, configured alternate keys, same-disaster references for shelter assignments and distribution recipients, affected-district references, controlled status/category values, and basic date/quantity checks.
- Disaster lifecycle transitions and closure blockers; no new disaster-scoped records or newly linked records are accepted for a closed disaster through the covered triggers.
- Shelter occupancy is maintained from victim allocation, transfer, and release through `dmers_set_victim_shelter(...)`. Direct occupancy edits and direct victim shelter changes are rejected. A Closed shelter cannot be reopened in this implementation.
- One active deployment per rescue team and per volunteer, deployment release rules, mission status maintained from append-only progress updates, and tie-breaking by `update_time DESC, update_id DESC`.
- `Stock Batch` records supplier/batch/expiry metadata. Stock movements are signed, append-only ledger rows against a batch. Batch balances are derived from those rows; `resource_inventory.quantity_available` is maintained by a trigger. Batches cannot be reassigned to another resource, balances cannot go negative, and expired stock cannot be used for a distribution.
- A distribution can consume multiple batches. Completion requires its signed movements to total `-quantity_distributed`. Cancellation after completion requires compensating ledger movements so the distribution's net movements become zero.
- Medical-staff category restrictions and camp/date/disaster checks for medical assistance; notification single-subject and recipient-permission checks; and database-side auditing of successful inserts/updates on covered core tables.

## Important implementation boundaries

Some operational conventions are implementation choices, not separate entities or fields in the conceptual model:

- `stock_transaction.transaction_type` uses `Receipt`, `Issue`, `Distribution`, `Adjustment`, and `Reversal`. A movement linked to a relief distribution must be a `Distribution` movement or a `Reversal`.
- The role permission used for notification routing is the permission code `notification.receive`. The sample inserts a demonstration System Administrator role and grants this permission to that role; other roles/permissions must be configured for the intended application.
- `supplier_name` is stored on `stock_batch`; there is no separate Supplier master table. `supplier_batch_code` is optional.
- `medicines_prescribed` remains free text (`TEXT`) as agreed in the model.
- The sample user's password hash is a **placeholder**, not a usable login credential. All people, phone numbers, addresses, incidents, and records in the sample data are synthetic.
- The audit trigger records successful insert/update operations. A failed statement rolls back and cannot be reliably retained by this trigger; capturing failed attempts requires application/server logging. The `dmers.app_user_id` session setting shown in comments is a demo context mechanism, not a tamper-proof authentication mechanism by itself.
- Rules that depend on how the UI authenticates a user, how app roles are assigned, or on a multi-step administrative workflow still need application-side authorization and validation. This schema is not a substitute for permission hardening in a production deployment.

## Verification status

Static checks were performed on the generated SQL: 37 table definitions were found; all parsed foreign-key source/target table and column names resolve; and every trigger target table and invoked trigger function is defined. **The scripts have not been executed against a live PostgreSQL server in this environment**, so they should be run in pgAdmin or `psql` before describing the implementation as runtime-tested. If any command fails, keep the first error message and the PostgreSQL version to debug it accurately.

## Report correction to make before final report assembly

In Chapter 4, Section 4.3.21, the relational signature correctly identifies `relief_distribution.distribution_id` as its primary key, but the first row of the attribute table labels it as a foreign key back to `relief_distribution.distribution_id`. Correct that row to **PK** in the report. The SQL implementation follows the primary-key definition, consistent with the conceptual model.
