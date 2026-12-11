# INFOMAN1 Week 18 — Individual Database Defense

> This document is a source-grounded draft. Confirm every relationship, key, deletion rule, functional dependency, and query against the actual INFOMAN1 ERD and SQL files before submission.

## 1. Project and relational design

The project is a Pet Veterinary Clinic Management System. The shared application/database model includes the following known tables:

- `owner`
- `veterinarian`
- `pet`
- `appointment`
- `vaccination_record`
- `vet_availability`
- `app_user`

The domain tables represent owners, veterinarians, pets, appointments, vaccination history, and veterinarian availability. `app_user` supports application sign-in; it is an account table and does not replace a domain table.

The actual schema DDL and ERD must be included/referenced from `release/01_schema.sql` and the corresponding ERD file. Use the ERD to explain the actual primary keys, foreign keys, cardinalities, nullability, uniqueness rules, and delete/update actions.

### Normalization and functional dependencies

Use the actual columns in the release DDL when presenting functional dependencies. The intended reasoning to verify against the schema is:

- An owner identifier determines the attributes belonging to that owner record.
- A veterinarian identifier determines the attributes belonging to that veterinarian record.
- A pet identifier determines the attributes belonging to that pet record, including its owner reference.
- An appointment identifier determines the attributes belonging to that appointment record, including its pet and veterinarian references.
- Vaccination and availability records use the actual primary/composite keys shown in the DDL; describe those exact keys rather than assuming an identifier.

The design separates owner, pet, veterinarian, appointment, vaccination, and availability facts instead of repeating all related descriptions in every row. This reduces repeated facts and helps avoid update, insertion, and deletion anomalies. Do not claim a particular normal form or composite key unless it is supported by the actual schema and dependency analysis.

### Deletion policy

Explain the actual `ON DELETE` rules from `SHOW CREATE TABLE` or `release/01_schema.sql`. The application source indicates that historical or related records can prevent some pet deletions; confirm which database foreign keys enforce that behavior. State whether each relationship uses RESTRICT/NO ACTION, CASCADE, or SET NULL based on the DDL, not assumption.

## 2. SQL implementation and fictional seed data

The release should rebuild the database in a documented order:

1. `01_schema.sql` creates the database/tables, keys, indexes, and constraints.
2. `02_seed.sql` inserts fictional assessment data in foreign-key-safe order.
3. `03_views.sql` creates the reporting views.
4. Privilege setup is applied separately using reviewed, sanitized templates.

The seed set should use fictional owners, pets, veterinarians, appointments, vaccination records, and availability. Never commit real personal or production data.

The known reporting view names used in the project are `vw_appointment_overview` and `vw_pet_vaccination_history`. Their exact SELECT/JOIN definitions must be shown from the release SQL and interpreted using actual returned rows.

## 3. Report interpretation

`vw_appointment_overview` is intended to present appointment information together with related clinic records. During the defense, identify the actual tables joined, the join keys, and what one result row means.

`vw_pet_vaccination_history` is intended to present each pet's vaccination history. Explain how the view represents pets with and without vaccination rows according to its actual join type. Do not call it an aggregate report unless the view actually uses aggregation.

Demonstrate that the view output corresponds to current base-table data. If a safe base-row change is used for the demonstration, restore the test database afterward.

## 4. ACID and business transaction

The appointment-booking workflow changes related appointment and veterinarian-availability data. It must be atomic so the appointment is not committed without the corresponding availability update, and availability is not consumed without a valid appointment.

- **Atomicity:** all related writes commit together or all are rolled back on failure.
- **Consistency:** foreign keys, uniqueness rules, validation, and availability rules keep data valid.
- **Isolation:** the availability row is locked during the booking operation to reduce conflicting bookings.
- **Durability:** once committed, the appointment and availability change remain stored in MySQL.

The application service layer defines the business transaction. The Week 17 WEBDEV2 source has a dedicated `VetAvailabilityRepository` locking method using a pessimistic write lock on the availability row. Demonstrate the successful application workflow and a controlled post-write failure with actual MySQL verification. Do not state the rollback test passed if it is skipped or has not been run.

A SQL savepoint is a separate database demonstration. Rolling back to a savepoint undoes statements after that savepoint but leaves earlier uncommitted changes in the transaction. A full `ROLLBACK` then cancels the remaining uncommitted transaction. Distinguish this from the application service transaction and its automatic rollback.

## 5. Privilege and integration rationale

MySQL database privileges and application roles are distinct:

- The runtime database identity limits what the Spring Boot process can do to MySQL.
- Application roles limit what a logged-in clinic user can do through the API.
- The reporting identity is read-only and should be unable to modify data.

The Week 17 WEBDEV2 configuration uses the `capstone_app` runtime username by default and expects its password through `DB_PASSWORD`. The actual INFOMAN1 release scripts may also define `capstone_release_app` and `capstone_release_report` for a release-source workflow. Keep these identities distinct and record the exact grants from the final SQL scripts.

During the defense, show `CURRENT_USER()` and `SHOW GRANTS`, an allowed operation, a safely denied operation, and the recorded revoke/restore result. Never display passwords or hashes.

## 6. Backup, restore, and recovery

A successful backup command alone does not prove recovery. The release must include a deterministic backup-generation procedure and a restore rehearsal into a different disposable database.

The rehearsal should:
1. Identify the source schema and database version.
2. Generate a consistent dump using the release procedure.
3. Restore to a distinct target schema.
4. Compare row counts and key records for all domain tables.
5. Confirm that the required views exist and execute.
6. Demonstrate that the application can connect to the intended final database.

Record the actual source and target database names, command versions, date, results, and evidence in `test_matrix.md`. Do not restore over the only source database.

## 7. Individual contribution and diagnosis

**Contributor statement — personalize:** I worked on **[describe the database design, SQL implementation, integration, testing, and documentation work actually completed by you]**. Identify any approved group members and their individual responsibilities, if applicable.

**Root-cause diagnosis:** During final application setup, the Week 17 startup log showed `Access denied for user 'capstone_app'@'localhost' (using password: NO)`. The Spring Boot configuration reads `spring.datasource.password=${DB_PASSWORD:}` and the PowerShell session did not have `DB_PASSWORD` set. A subsequent MySQL 8.0.46 client login to `127.0.0.1:3307` succeeded and `CURRENT_USER()` returned `capstone_app@127.0.0.1` for `infoman1_vetclinic_finals`. This supports the diagnosis that the application process lacked the environment variable at that time; it does not by itself prove a later Spring Boot startup or the final release passed. Add the timestamp and evidence from the successful final startup after setting the variable.

**Design tradeoff — personalize:** Explain why the clinic model separates owner/pet/appointment/veterinarian facts and how that affects reporting and deletion. Ground this in one actual key or constraint from the final DDL.

## 8. Known limitations to declare

Update this list to match the exact submitted INFOMAN1 release:

- The uploaded `week17.rar` supplied for this preparation contains the WEBDEV2 application source and Week 17 application documentation, but no INFOMAN1 schema/seed/view SQL files. The actual INFOMAN1 SQL files must be added from the existing INFOMAN1 repository before the release is complete.
- The archived WEBDEV2 Week 17 Surefire report showed two MySQL appointment transaction integration tests skipped. That does not prove database rollback; execute and record INFOMAN1/WEBDEV2 MySQL integration evidence for the final release.
- The source and restore database names, row counts, MySQL client/dump versions, and backup result must be filled with actual Week 18 results.
- Any remaining migration, restore, or privilege test that is not executed must be stated as not verified.

## 9. Video reference

Add the actual video timestamps after recording. Refer to those timestamp entries when discussing ERD, view output, transaction rollback, privileges, and restore evidence. Do not invent timestamps.
