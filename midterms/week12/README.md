# INFOMAN1 Midterm Practical Assessment — EventHub

This project is based on the instructor-provided `eventhub_seed.sql` and `midterm_lab_answers.md`.

## Requirements

- MySQL Community Server 8.0.16 or newer (the scripts use `CHECK` constraints; the speaker migration uses `JSON_TABLE`, available in MySQL 8.0).
- MySQL Workbench or the MySQL command-line client.

## Important

- Use the fresh database `eventhub_midterm` only.
- Run the scripts in the order below.
- Do not run `task2_schema_ddl.sql` after migrating data unless you intend to recreate the normalized tables; it drops and rebuilds the normalized tables.
- Run Tasks 4 and 5 before `task3_safe_change_loop.sql` so their output shows the original ticket prices and both unbooked test venues (`V-CAMPUS` and `V-TEMP`).
- Run the invalid statements separately. They are expected to fail; do not include them in a script that you expect to finish without errors.
- The answer document contains expected results calculated from the supplied seven seed rows. Replace or supplement them with your own MySQL Workbench output/screenshots after executing the scripts. Do not claim a query was executed until you run it locally.

## Execution order

1. Open and run `eventhub_seed.sql`.
2. Run `task2_schema_ddl.sql`.
3. Run `task3_dml_operations.sql`.
4. Run `task2_verify_schema.sql`.
5. Run `task4_analytics_queries.sql` and save screenshots of each result.
6. Run `task5_join_diagnostics.sql` and save screenshots of each result.
7. Run `task3_safe_change_loop.sql` and capture the preview, target counts, updates, and verification outputs.
8. Run `task3_constraint_test.sql` separately to demonstrate the negative-price CHECK constraint rejection.
9. Run `task6_schema_evolution.sql`.
10. Run the invalid-status statement in `task6_invalid_status_test.sql` separately and capture the error.
11. Run `task6_synthesis_report.sql` and capture its output.
12. Complete the student information and attach your actual screenshots/output in `midterm_lab_answers.md`.

## Files

- `eventhub_seed.sql` — original flat-table source from Moodle.
- `task2_schema_ddl.sql` — normalized 3NF schema.
- `task2_verify_schema.sql` — `SHOW TABLES` and `DESCRIBE` checks.
- `task3_dml_operations.sql` — migration from the flat table plus the requested `V-CAMPUS` and `V-TEMP` test venues.
- `task3_safe_change_loop.sql` — four-step 10% price update and `V-TEMP` delete.
- `task3_constraint_test.sql` — expected-to-fail negative ticket price test.
- `task4_analytics_queries.sql` — filtering, functions, LIKE, GROUP BY and HAVING.
- `task5_join_diagnostics.sql` — four-table report, unbooked venues, and outer-join trap comparison.
- `task6_schema_evolution.sql` — add `venue_status`, CHECK constraint, and targeted update.
- `task6_invalid_status_test.sql` — expected-to-fail invalid status test.
- `task6_synthesis_report.sql` — final integrated report.
- `midterm_lab_answers.md` — filled draft based on the seed and expected query results; personalize and add real evidence.
- `midterm_lab_answers_template.md` — untouched copy of the instructor's template.

## Run a script in the MySQL command-line client

From the folder containing the files, use a command similar to:

```bash
mysql -u root -p < eventhub_seed.sql
mysql -u root -p < task2_schema_ddl.sql
```

For XAMPP with an empty root password, omit `-p`:

```bash
mysql -u root < eventhub_seed.sql
```

You can also open each `.sql` file in MySQL Workbench and execute it there.
