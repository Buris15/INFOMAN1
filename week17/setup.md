# Week 17 Setup Guide — INFOMAN1 Pet Veterinary Clinic

## Purpose

This guide explains how to reconstruct the cumulative F1–F5 database release and verify it without modifying the existing working database. Dual-course WEBDEV2/INFOMAN1 students use one Pet Veterinary Clinic application and one matching MySQL schema. This release folder contains the database-side handoff.

## Prerequisites

- MySQL Server 8.0.16 or later (CHECK constraints must be enforced), InnoDB, and MySQL client utilities.
- MySQL Workbench or command-line `mysql.exe`/`mysqldump.exe`.
- Local MySQL 8 instance on port 3307 as used by the WEBDEV2 project.
- Authorized local schema-maintainer credentials for installation, account provisioning, and restore.
- WEBDEV2 `week17` branch for the cross-course application verification.

## Clean installation order

Use the disposable `infoman1_vetclinic_release_source` database created by this release. Do not run these scripts against `infoman1_vetclinic_finals`; do not drop or overwrite a database that already contains work. See `release/EXECUTION_ORDER.md`.

1. Run `release/schema.sql` as the schema maintainer. It creates the seven tables: `owner`, `veterinarian`, `pet`, `appointment`, `vaccination_record`, `vet_availability`, and `app_user`.
2. Run `release/seed.sql`. It inserts fictional owners, veterinarians, pets, appointments, vaccinations, and dated availability fixtures.
3. Run `release/views.sql`. It installs `vw_appointment_overview`, `vw_pet_vaccination_history`, and the restricted `vw_week15_appointment_report`.
4. Make a private copy of `release/seed_app_users.template.sql` outside Git. Generate Manager and Reader BCrypt hashes with the WEBDEV2 `PasswordHashTool`, replace markers, and run the private copy as maintainer. It must create `clinic_manager` (`MANAGER`) and `clinic_reader` (`READER`). Do not grant the runtime account INSERT on `app_user`.
5. Make a private copy of `release/access_control.template.sql` outside Git. Replace password markers with strong local secrets and run it as maintainer. It provisions `capstone_release_app` and `capstone_release_report` with host entries for loopback and localhost. The application identity gets only the required table/view permissions; the report identity gets SELECT on the approved report view only.
6. Run `release/verify_release.sql` as maintainer. Save actual output.

### Existing user accounts

`CREATE USER IF NOT EXISTS` does not reset an existing account password. If the named user already exists, inspect both `localhost` and `127.0.0.1` entries and their grants, then use an administrator-approved `ALTER USER` only for the intended account. Do not delete accounts or grant global privileges to solve an authentication error.

## Environment configuration

Keep all values local. Example names (not real credentials):

```text
DB_URL=jdbc:mysql://127.0.0.1:3307/infoman1_vetclinic_release_source?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
DB_USERNAME=capstone_release_app
DB_PASSWORD=<local secret; never commit>
SESSION_COOKIE_SECURE=false  # local HTTP rehearsal only
```

For public HTTPS hosting, set secure cookies and configure HTTPS/proxy headers appropriately. Never expose MySQL directly to browser clients. The browser talks to the Spring Boot backend; only the backend connects to MySQL.

## Run and smoke-test the application

From the WEBDEV2 `week17` project root, configure the environment variables in the same PowerShell process, then run the packaged JAR named in that project's `target` directory. Example:

```powershell
Get-ChildItem .\target\*.jar
java -jar .\target\pet-veterinary-clinic-0.0.1-SNAPSHOT.jar
```

Open `http://localhost:8080`, sign in using the local `clinic_manager` application user, and verify a pet list read. The application login is separate from the MySQL runtime account.

## Backup and restore

Follow `release/backup_restore.md` to dump only the disposable release source to a local SQL file and restore it into a separate empty `infoman1_vetclinic_restore_check` database. Use an authorized maintainer for import and handle view DEFINER metadata deliberately. Provision a separate restricted `capstone_restore_app` from `release/restore_runtime_grants.template.sql` and test the WEBDEV2 packaged application against the restore target. Never point restore commands at the original source or an unknown target.

## Troubleshooting

- **Access denied (1045):** verify MySQL port, username, host entry, and password; check `USER()`/`CURRENT_USER()` and `SHOW GRANTS`. `CREATE USER IF NOT EXISTS` does not update passwords.
- **Unknown database:** run the schema installer on the intended new local database and confirm the `DB_URL` database name.
- **View/DEFINER import error:** inspect `SHOW CREATE VIEW`; recreate under an authorized definer. Do not give the app user `CREATE VIEW` or global privileges.
- **CHECK constraint not enforced:** confirm MySQL is 8.0.16+ and record the actual version.
- **Port conflict:** check whether MySQL80 3307 or XAMPP/MariaDB 3306 is the intended server.

## Security and repository hygiene

Commit only templates with placeholders. Do not commit passwords, private SQL copies, real hashes/credentials, `.env`, access tokens, session cookies, or personal/production data.
