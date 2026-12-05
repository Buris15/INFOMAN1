# Backup and Restore Rehearsal (Week 17)

The rehearsal uses the synthetic `infoman1_vetclinic_release_source` schema as the source and a newly created `infoman1_vetclinic_restore_check` schema as the target. This avoids overwriting `infoman1_vetclinic_finals` or other working data. Use MySQL Server 8 on port 3307, consistent with the course project setup.

## 1. Preflight

In MySQL Workbench connected to the 3307 instance, run:

```sql
SELECT VERSION(), @@port, USER(), CURRENT_USER();
SHOW DATABASES LIKE 'infoman1_vetclinic_release_source';
SHOW DATABASES LIKE 'infoman1_vetclinic_restore_check';
```

If the target already exists, inspect it and choose another fresh target name rather than dropping it.

## 2. Provision a limited backup identity

Copy `backup_account.template.sql` outside the Git repository, replace its password marker, and run it as an administrator. It grants read/view/trigger access only to the source schema. The account is not the application's runtime identity.

## 3. Create the dump (PowerShell)

```powershell
$dump = "$env:USERPROFILE\Desktop\infoman1_vetclinic_release_backup.sql"
& "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqldump.exe" `
  -h 127.0.0.1 -P 3307 -u capstone_backup -p `
  --single-transaction --no-tablespaces --skip-lock-tables --triggers `
  infoman1_vetclinic_release_source --result-file=$dump
```

Enter the backup account password at the prompt. Do not place it in the command or commit the dump until it has been inspected and sanitized. The seed records are fictional, but inspect view DEFINER clauses and file contents. Keep the local dump outside Git unless you intentionally create a small sanitized sample.

## 4. Create a new empty restore target

As an authorized local maintainer, run:

```sql
CREATE DATABASE infoman1_vetclinic_restore_check
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
```

Run this only after verifying the target does not already exist. Do not add `DROP DATABASE`.

## 5. Import into the separate target (PowerShell)

```powershell
$dump = "$env:USERPROFILE\Desktop\infoman1_vetclinic_release_backup.sql"
$mysql = "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
cmd.exe /c "`"$mysql`" -h 127.0.0.1 -P 3307 -u root -p -D infoman1_vetclinic_restore_check < `"$dump`""
```

Use the authorized maintainer password. Import as a maintainer rather than the restricted application identity because a dump may contain view DEFINER metadata. If import reports a missing or invalid DEFINER, inspect `SHOW CREATE VIEW` on the source and recreate that view on the target under an authorized, deliberate definer.

## 6. Verify restored rows and views

Connect to the target and run:

```sql
USE infoman1_vetclinic_restore_check;
SHOW FULL TABLES;
SELECT 'owner' AS table_name, COUNT(*) AS row_count FROM owner
UNION ALL SELECT 'veterinarian', COUNT(*) FROM veterinarian
UNION ALL SELECT 'pet', COUNT(*) FROM pet
UNION ALL SELECT 'appointment', COUNT(*) FROM appointment
UNION ALL SELECT 'vaccination_record', COUNT(*) FROM vaccination_record
UNION ALL SELECT 'vet_availability', COUNT(*) FROM vet_availability
UNION ALL SELECT 'app_user', COUNT(*) FROM app_user;
SELECT * FROM vw_appointment_overview ORDER BY appointment_id;
SELECT * FROM vw_pet_vaccination_history ORDER BY pet_id, vaccination_date;
SELECT * FROM vw_week15_appointment_report ORDER BY appointment_id;
SHOW CREATE TABLE pet;
SHOW CREATE TABLE vet_availability;
```

For a freshly seeded source before any extra UAT inserts, expected fixture counts are: owner 3, veterinarian 3, pet 4, appointment 4, vaccination_record 4, vet_availability 426. `app_user` contains two rows only after the private Manager/Reader seed script has been executed. If your rehearsal has since been used for UAT, record the actual counts and explain the intentional changes.

## 7. Provision the restricted runtime identity for the restored target

Copy `restore_runtime_grants.template.sql` outside Git, replace the password marker, and execute it as the maintainer. This identity receives only the data permissions required by the application. It does not receive schema-changing privileges.

To test the packaged WEBDEV2 app against the restored database, use a separate PowerShell process with `DB_URL` pointing at `jdbc:mysql://127.0.0.1:3307/infoman1_vetclinic_restore_check?...`, `DB_USERNAME=capstone_restore_app`, and a password entered via a secure prompt. Verify at least one read. Do not overwrite the usual `.env` or commit secrets.

## 8. Record the rehearsal

Fill `restore_report.md` with actual source/target names, MySQL/client versions, command outcomes (without secrets), row counts, view checks, constraints, runtime account, and application read/write result. Do not mark a check as passed until it has actually run.
