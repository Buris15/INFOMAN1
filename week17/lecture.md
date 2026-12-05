# Week 17 Lecture — Reproducible Database Release and Handoff

## 1. Release architecture and data flow

The Pet Veterinary Clinic is a three-layer system. The vanilla HTML/CSS/JavaScript client sends same-origin HTTP requests to the Spring Boot REST API. Controllers validate/route requests to services; services coordinate repository operations and transaction boundaries; Spring Data JPA persists records through JDBC to MySQL. The browser never receives a MySQL username or password. In a local rehearsal, the frontend and API use `http://localhost:8080`, and the backend connects to the local MySQL 8 instance on port 3307. If the application is hosted publicly, HTTPS, secure cookies, CSRF handling, allowed origins, and forwarded-header behavior must be configured and tested in that deployment environment.

## 2. Configuration and schema ownership

Secrets are supplied through environment variables or a deployment secret store. The submitted files contain placeholders only. The schema maintainer installs tables, migrations, views, and seed records before the application starts. The runtime account is not a schema owner: it receives only the table/view permissions required for normal application operations and no CREATE, ALTER, DROP, or GRANT privileges. The report identity has SELECT on the approved reporting view rather than direct access to base tables. Application roles (`MANAGER`, `READER`) are separate from MySQL identities; application authorization protects HTTP operations while MySQL grants limit what the server can do.

The cumulative schema contains the Week 13 domain tables (`owner`, `veterinarian`, `pet`, `appointment`, `vaccination_record`), the Week 14 `vet_availability` capacity table for atomic bookings, and the Week 15 `app_user` authentication table. The release bundle consolidates those structures for a clean installation while retaining week-specific migration history in the earlier folders. `release/EXECUTION_ORDER.md` identifies the installation order.

## 3. Backup consistency and restore strategy

The release rehearsal uses a disposable synthetic source database and a distinct empty restore target. The dump uses `mysqldump` with `--single-transaction` so InnoDB data can be captured from a consistent transactional snapshot without a long table lock. This does not make concurrent DDL safe; schema changes should be frozen during the rehearsal. The backup contains application objects and data, not MySQL system databases or account grants. User accounts and grants must be provisioned separately from sanitized templates.

The import is run by an authorized maintainer because a view dump can contain source-specific DEFINER metadata. The maintainer checks or recreates views with an intentional definer on the target. Verification compares source and target row counts, selected business rows, view output, table constraints, and an actual backend connection. A successful dump alone is not proof of recoverability; the separate restore and application smoke test provide that evidence.

## 4. Portability and least-privilege decisions

Database names, account host entries, SQL view definers, and connection variables are environment-specific. The release scripts use a separate rehearsal database so they do not overwrite the existing course database. Runtime and report users are provisioned with narrow schema/table/view grants. Backup access is read-only to the source objects; restore/import is performed by a maintainer because DDL and view definer handling require additional authority. Passwords and BCrypt user hashes are created privately and never committed in plaintext.

## 5. UAT finding and release analysis

Complete this section after executing the Week 17 UAT.

Scenario: Test whether a new pet can be registered in the veterinary clinic database and retrieved successfully.

Actual result: PENDING — Record the actual INSERT and SELECT results. Evidence: uat01_create_read.png.

Expected result: A new pet record is successfully inserted into the pet table and can be retrieved with its correct information.

Defect or gap found: PENDING — Identify any database errors or missing information observed during testing.

Fix and regression rerun: PENDING — Document the correction, rerun the INSERT and SELECT tests, and capture the new evidence.

## 6. Recovery limitations

The local rehearsal does not prove an external production deployment, high availability, off-site backup retention, or disaster recovery from a separate machine. It verifies the submitted schema/data bundle and one local restore path. Record the MySQL and client versions, the source/target database identifiers, the actual restore results, and any remaining limitations.
