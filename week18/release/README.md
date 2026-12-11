# INFOMAN1 Week 18 — Database Release Inventory

## Release status

This folder contains the backup procedure, restore-verification SQL, configuration example, and sanitized privilege template prepared for Week 18.

**The actual schema DDL, seed-data SQL, and view-definition SQL were not present in the uploaded `week17.rar` archive.** That archive contained the WEBDEV2 application source, tests, and Week 17 application docs. Copy the authoritative SQL files from the existing INFOMAN1 repository into this folder before describing this release as complete.

## Required final files

| Required file | Purpose | Status |
|---|---|---|
| `01_schema.sql` | Complete schema, tables, keys, constraints, indexes, InnoDB | Add actual existing INFOMAN1 SQL |
| `02_seed.sql` | Fictional seed records in dependency order | Add actual existing INFOMAN1 SQL |
| `03_views.sql` | `vw_appointment_overview`, `vw_pet_vaccination_history`, and any other final views | Add actual existing INFOMAN1 SQL |
| `privilege_templates.sql` | Sanitized runtime/report grants and revoke/restore template | Template included; reconcile with actual scripts |
| `backup.ps1` | Deterministic backup-generation procedure | Included |
| `restore_verify.sql` | Read-only table/view verification | Included |
| `configuration.example.md` | Placeholder-only environment/configuration guidance | Included |
| `migrations/` | Migration scripts, if used | Inventory included |

## Execution order for a fresh disposable database

1. Review `01_schema.sql` and ensure target schema name is correct.
2. Execute `01_schema.sql` with an authorized schema-setup account.
3. Execute `02_seed.sql` using fictional test data.
4. Execute `03_views.sql`.
5. Verify tables, constraints, views, and row counts with `restore_verify.sql`.
6. Apply the reviewed privilege statements from `privilege_templates.sql` separately.
7. Connect the application using the restricted runtime account.
8. Execute the test matrix and record actual results.

Do not run these scripts against the only copy of the final database without a reviewed backup. Use a disposable schema for reconstruction, negative tests, and restore rehearsal.

## Known project table/view inventory

The application/database context identifies these tables:

- `owner`
- `veterinarian`
- `pet`
- `appointment`
- `vaccination_record`
- `vet_availability`
- `app_user`

The known report view names are:

- `vw_appointment_overview`
- `vw_pet_vaccination_history`

Confirm all names, columns, keys, constraints, procedures, triggers, and view definitions from the authoritative INFOMAN1 SQL before finalizing the release.

## Backup and restore

Run `backup.ps1` against the intended source schema. It prompts for the database password and writes a timestamped dump. Restore that dump to a different, disposable target schema and use `restore_verify.sql` to compare row counts and view results.

The existence of a backup file is not proof of a successful restore. Record actual restore output and source/target verification in `../test_matrix.md`.
