# INFOMAN1 Week 18 — Installation, Run, Smoke Test, and Restore Guide

## 1. Release scope

This folder is the INFOMAN1 database release for the Pet Veterinary Clinic project. The related WEBDEV2 application is maintained separately in its repository root on branch `finals`.

The known local database environment from the project setup is MySQL Community Server 8.0.46 on `127.0.0.1:3307`, with the final application schema named `infoman1_vetclinic_finals`. Verify the actual server and schema before running scripts.

## 2. Required software

- MySQL Server 8.x with InnoDB.
- MySQL 8 command-line client (`mysql.exe`).
- MySQL dump utility (`mysqldump.exe`).
- MySQL Workbench (optional GUI).
- PowerShell for the included `release/backup.ps1`.
- Java 17 and the WEBDEV2 Maven Wrapper for the paired application.

Use the MySQL 8 client against MySQL 8. The XAMPP MariaDB client previously reported that it could not load `caching_sha2_password.dll`; use the MySQL 8 client instead.

Typical MySQL 8 utility paths on the supplied Windows environment:

```powershell
$mysql = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
$mysqldump = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqldump.exe"

& $mysql --version
& $mysqldump --version
```

Confirm that both paths exist on the actual machine.

## 3. SQL release execution order

The actual schema/seed/view SQL must be copied into `release/` from the existing INFOMAN1 project release. The supplied WEBDEV2 `week17.rar` does not contain these SQL files.

Use this execution order on a newly created disposable database or an approved clean release target:

1. `release/01_schema.sql` — complete database and table DDL, keys, constraints, indexes, storage engine.
2. `release/02_seed.sql` — fictional records in foreign-key dependency order.
3. `release/03_views.sql` — reporting views.
4. `release/privilege_templates.sql` — edit placeholders and review with the intended DBA/runtime/report identities before execution.
5. Run the release verification queries in `release/restore_verify.sql`.

Do not execute unreviewed schema or privilege scripts against the only copy of your final database. Do not use the application runtime identity for schema creation.

## 4. Confirm database identity

Connect using the MySQL 8 client. It will prompt for the password:

```powershell
& $mysql -h 127.0.0.1 -P 3307 -u capstone_app -p infoman1_vetclinic_finals
```

Then:

```sql
SELECT VERSION(), @@port, DATABASE(), CURRENT_USER();
SHOW TABLES;
```

The application account is for runtime use only. Use a separate authorized administrative account for schema and account administration.

## 5. Application environment and startup

The paired WEBDEV2 application reads `DB_URL`, `DB_USERNAME`, and `DB_PASSWORD`. For the known local setup:

```powershell
$env:DB_URL = "jdbc:mysql://127.0.0.1:3307/infoman1_vetclinic_finals?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC"
$env:DB_USERNAME = "capstone_app"
```

Set the password securely at the PowerShell prompt; do not place it in a command literal or commit it:

```powershell
$secure = Read-Host "MySQL capstone_app password" -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
try {
    $env:DB_PASSWORD = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
}
finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
}
```

In the WEBDEV2 repository root, run:

```powershell
.\mvnw.cmd clean verify
.\mvnw.cmd spring-boot:run
```

Open `http://localhost:8080/`. For the clean packaged release rehearsal, follow WEBDEV2 `docs/week18/setup.md` and start the packaged JAR using the same environment variables.

The password variable exists only in the current PowerShell process and its child processes. Set it again in a new terminal. Do not put real values in `.env.example`, Git, screenshots, or the video.

## 6. Database smoke tests

In MySQL Workbench, select `infoman1_vetclinic_finals` and run:

```sql
SELECT VERSION(), @@port, DATABASE(), CURRENT_USER();
SHOW TABLES;

SELECT COUNT(*) AS owner_rows FROM owner;
SELECT COUNT(*) AS veterinarian_rows FROM veterinarian;
SELECT COUNT(*) AS pet_rows FROM pet;
SELECT COUNT(*) AS appointment_rows FROM appointment;
SELECT COUNT(*) AS vaccination_rows FROM vaccination_record;
```

Then confirm the known report views exist and execute:

```sql
SHOW FULL TABLES WHERE Table_type = 'VIEW';
SELECT * FROM vw_appointment_overview;
SELECT * FROM vw_pet_vaccination_history;
```

These queries are read-only. Confirm the view definitions in `release/03_views.sql` match the application release.

## 7. Backup generation

Review `release/backup.ps1`. It prompts for the database password and writes a dump to a timestamped output file. It does not automatically restore or overwrite a database.

Run from PowerShell:

```powershell
.\release\backup.ps1 -Database infoman1_vetclinic_finals -HostName 127.0.0.1 -Port 3307 -UserName capstone_app
```

Check the actual utility versions, output file name, file size, and exit code. A backup file existing is not enough to claim that recovery is verified.

## 8. Safe restore rehearsal

Use a dedicated disposable restore target such as `infoman1_vetclinic_restore_check`. Do not overwrite the source/finals database.

Create the target using an authorized setup account:

```sql
CREATE DATABASE infoman1_vetclinic_restore_check
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
```

Restore the dump using the MySQL 8 client and an authorized account. For example, use PowerShell with the exact backup file path:

```powershell
& $mysql -h 127.0.0.1 -P 3307 -u [RESTORE_ADMIN_USER] -p infoman1_vetclinic_restore_check < [BACKUP_SQL_PATH]
```

PowerShell's `<` redirection differs between versions. If it is not accepted, use MySQL Workbench's Server > Data Import > Import from Self-Contained File, selecting the restore target schema, or use `cmd.exe /c` with the exact quoted MySQL command. Do not paste passwords into the command.

If the backup contains `CREATE DATABASE`/`USE` statements for the source schema, follow the dump's content and restore procedure carefully; use a sanitized dump targeting the restore schema or document exactly how the target schema is selected. Do not use a raw restore command that would overwrite the source.

After restoring, run `release/restore_verify.sql` with the actual source and target schema names. Compare all domain table row counts, important records, and view results. Record the actual result in `test_matrix.md`.

## 9. Privilege verification

Use a separate authorized administrator session to inspect the runtime/report grants. Connect as each account for its own allowed/denied tests. Do not run `GRANT`, `REVOKE`, or schema DDL as the restricted runtime/report account.

- Runtime account: record the exact final account name and host from `CURRENT_USER()`.
- Reporting account: record the exact final account name and host from `CURRENT_USER()`.
- Demonstrate the allowed report SELECT.
- Demonstrate that report writes and schema changes are denied.
- Execute revoke/restore only in a controlled disposable test and retain the actual output.

## 10. Rebuild/restore handoff

The release must be rebuildable without dependence on a developer's hidden local database. Include schema, fictional seed, views, privilege templates, configuration examples, and the deterministic backup procedure. Include exact execution order, tested server version, and known limitations in `submission.md` and `test_matrix.md`.
