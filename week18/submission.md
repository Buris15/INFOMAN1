# INFOMAN1 Week 18 — Final Submission

## Submission identity

- Project: Pet Veterinary Clinic Management System
- Course: INFOMAN1 Week 18 Final Examination
- INFOMAN1 repository: **[ADD YOUR INFOMAN1 GITHUB REPOSITORY URL]**
- Submitted folder: `week18/`
- Week 18 folder URL: **[ADD THE URL TO YOUR WEEK18 FOLDER]**
- Final application repository: **[ADD YOUR WEBDEV2 GITHUB REPOSITORY URL]**
- Final application branch: `finals`
- Final application path: repository root (`pom.xml`, `mvnw.cmd`, `src/`)
- Final application commit: **[ADD THE ACTUAL WEBDEV2 FINALS COMMIT HASH]**
- Database used by the final application: `infoman1_vetclinic_finals`
- Unlisted YouTube walkthrough: **[ADD THE YOUTUBE UNLISTED VIDEO URL]**

## Contributors and ownership

- Submission type: **[INDIVIDUAL / APPROVED GROUP]**
- Student: **[ENTER NAME AS REGISTERED IN MOODLE]**
- Individual contribution: **[DESCRIBE ONLY THE WORK YOU PERSONALLY COMPLETED]**
- Other approved contributors, if applicable: **[LIST CONTRIBUTORS AND THEIR OWNERSHIP OR WRITE “NOT APPLICABLE”]**

## Application and database relationship

The application is maintained in the separate WEBDEV2 repository on branch `finals`, with the application at the repository root. This INFOMAN1 repository contains the Week 18 database release and its supporting documentation. The same project is used for both courses; the application source is not duplicated here.

Confirm that the schema/seed/view/privilege scripts in `release/` match the exact database version used by the WEBDEV2 `finals` commit. Record the exact SQL release commit here:

- INFOMAN1 release commit: **[ADD ACTUAL COMMIT HASH]**
- WEBDEV2 application commit: **[ADD ACTUAL COMMIT HASH]**
- Schema version or release tag: **[ADD IF USED]**

## Document and release index

| Path | Purpose |
|---|---|
| `week18/submission.md` | Repository, application branch, contributor, video, timestamps, known limitations |
| `week18/lecture.md` | Relational design, normalization, reports, ACID, privileges, integration, individual diagnosis |
| `week18/setup.md` | Installation, execution order, app setup, smoke test, safe restore |
| `week18/test_matrix.md` | Final executed positive/negative tests and restore results |
| `week18/readiness.md` | Separate administrative readiness audit |
| `week18/release/README.md` | Release inventory and SQL execution order |
| `week18/release/backup.ps1` | Deterministic backup-generation procedure |
| `week18/release/restore_verify.sql` | Read-only restore verification queries |
| `week18/release/privilege_templates.sql` | Sanitized privilege template; replace placeholders before execution |
| `week18/release/configuration.example.md` | Configuration names and safe placeholder examples |
| `week18/release/migrations/README.md` | Migration inventory and versioning policy |
| `week18/evidence/README.md` | Evidence filenames and capture rules |

## Final release SQL inventory

The final release must include the actual, reviewed SQL files from the existing INFOMAN1 project:

| Required artifact | Final filename | Status |
|---|---|---|
| Complete schema DDL | `release/01_schema.sql` | **ADD FROM EXISTING INFOMAN1 RELEASE** |
| Fictional seed data | `release/02_seed.sql` | **ADD FROM EXISTING INFOMAN1 RELEASE** |
| SQL views | `release/03_views.sql` | **ADD FROM EXISTING INFOMAN1 RELEASE** |
| Sanitized privilege templates | `release/privilege_templates.sql` | Template supplied; reconcile with actual grants |
| Migrations, if applicable | `release/migrations/` | Add actual migrations or document that full schema rebuild is used |
| Backup procedure | `release/backup.ps1` | Included |
| Restore verification | `release/restore_verify.sql` | Included |
| Configuration example | `release/configuration.example.md` | Included |
| Small sanitized backup or deterministic generation procedure | `release/backup.ps1` | Procedure included; execute and verify it before submission |

**Important source limitation:** The uploaded `week17.rar` contains the WEBDEV2 application source, tests, and Week 17 application documentation. It does not contain the INFOMAN1 SQL schema, seed, views, privilege release scripts, or restore bundle. The three required SQL artifacts above must be copied from the existing INFOMAN1 repository and checked against the database actually used by the `finals` branch. This submission package does not invent replacement table definitions or fictional records.

## Walkthrough timestamp index

Replace the placeholders with the actual start times in the uploaded unlisted video.

| Timestamp | Chapter |
|---|---|
| `MM:SS` | INFOMAN1 introduction and release identity |
| `MM:SS` | ERD, keys, relationships, and normalization |
| `MM:SS` | MySQL schema and table structure |
| `MM:SS` | Application persistence / SQL CRUD |
| `MM:SS` | JOIN reports and database views |
| `MM:SS` | Constraints and integrity checks |
| `MM:SS` | Application transaction success and rollback |
| `MM:SS` | SQL transaction and savepoint |
| `MM:SS` | Restricted runtime and read-only reporting privileges |
| `MM:SS` | Backup and separate-target restore verification |
| `MM:SS` | Individual technical defense and known limitations |

## Final repository checks

- [ ] `week18/` is committed and pushed to the INFOMAN1 repository.
- [ ] Actual schema DDL, seed data, and view definitions are in `release/`.
- [ ] The execution order is documented and can rebuild a fresh disposable database.
- [ ] SQL is consistent with the WEBDEV2 `finals` branch entities and application behavior.
- [ ] Privilege templates contain no real password and have been reviewed before use.
- [ ] Backup and restore were executed on a separate target, not guessed from a script.
- [ ] `test_matrix.md` reports actual results, including failures and skipped checks.
- [ ] `readiness.md` is completed as an administrative audit only.
- [ ] The unlisted video plays in a signed-out/private browser.
- [ ] Timestamp index contains actual timestamps.
- [ ] No secrets, production data, private account details, or password hashes are committed.
