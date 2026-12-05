# INFOMAN1 Week 17 Restore Report

## Environment

- Tester: Lacsamana, Adrian D.
- Test date: 2026-12-05
- MySQL Server version: 8.0.46
- MySQL client / mysqldump version: MySQL 8.0 client tools (8.0.46 installation)
- Host / port: 127.0.0.1:3307
- Source database: `infoman1_vetclinic_release_source`
- Restore target: `infoman1_vetclinic_restore_check`
- Backup file location: `C:\Users\adlac\Desktop\infoman1_vetclinic_release_backup.sql`

## Commands executed

- Source installation: Release schema, seed data, and reporting views prepared in `infoman1_vetclinic_release_source`.
- Backup command: MySQL `mysqldump` using `capstone_backup` with an interactive password prompt, single-transaction export, and trigger inclusion.
- Target creation: `infoman1_vetclinic_restore_check`.
- Import command: MySQL client import into the separate restore database using an authorized database maintainer account.
- View DEFINER review/fix: Restored reporting views included in the release verification; no separate DEFINER correction recorded.
- Runtime grants provisioned: `capstone_release_app` configured and successfully used against the release source database. Restore-specific runtime identity remains to be independently tested.

## Table counts

| Table | Fresh seed expected | Source actual | Restore actual | Match? |
|---|---:|---:|---:|---|
| owner | 3 | 3 | 3 | YES |
| veterinarian | 3 | 3 | 3 | YES |
| pet | 4 | 4 | 4 | YES |
| appointment | 4 | 4 | 4 | YES |
| vaccination_record | 4 | 4 | 4 | YES |
| vet_availability | 426 | 426 | 426 | YES |
| app_user | 2 | 2 | 2 | YES |

The expected baseline contains three owners, three veterinarians, four pets, four appointments, four vaccination records, and 426 veterinarian availability records. The two application accounts are `clinic_manager` and `clinic_reader`.

The appointment created during the WEBDEV2 booking test was subsequently cancelled, restoring the available slot.

## Report and constraint checks

- `vw_appointment_overview`: Source and restore report comparison — PASSED.
- `vw_pet_vaccination_history`: Source and restore report comparison — PASSED.
- `vw_week15_appointment_report`: Included in the release view verification.
- `pet` primary/unique/check/foreign-key constraints: Previously verified. Duplicate microchip, invalid owner reference, and negative age were rejected.
- `vet_availability` primary/foreign-key/check constraints: Defined in the release schema; separate negative-case verification not recorded here.
- View DEFINER is portable/valid on target: No separate DEFINER correction recorded.

## Application verification on restore target

- Runtime identity: `capstone_restore_app` — restore-specific login not independently verified.
- `CURRENT_USER()` / `DATABASE()`: Release-source connection configured with `capstone_release_app` and `infoman1_vetclinic_release_source`.
- Packaged WEBDEV2 application database read: Successful application read verified against the release source; packaged JAR read against the restore target not verified.
- Safe create/update/read test on restore: Not run.
- Role/security check on restore: Not run.
- Evidence file paths: `INFOMAN/week17/evidence/` and `WEBDEV2` Week 17 application test results.

## Outcome and issues

- Overall restore result: Database-level source/restore comparison recorded as successful; full application verification on the restore target remains incomplete.
- Errors encountered:
  1. Database authentication initially failed because Spring Boot used the wrong MySQL account configuration.
  2. Appointment booking returned SQL Error 1142 because the locking query attempted to lock the joined veterinarian table without sufficient privileges.
- Fixes applied and rerun:
  1. Changed the application runtime connection to use `capstone_release_app`.
  2. Removed `JOIN FETCH` from `lockByVetAndDate` while retaining `PESSIMISTIC_WRITE`.
  3. Maven tests and `mvnw.cmd clean verify` completed with BUILD SUCCESS.
  4. Appointment booking and cancellation worked successfully.
  5. Manager and Reader authentication tests both passed.
- Known limitations:
  1. The packaged application still needs independent verification against the restore target.
  2. The restore-specific runtime account needs a separate connection test.
  3. The restored database's write workflow and role permissions need final verification.

**Final assessment:** The release-source application is working, and the database restore comparison is recorded as successful. The remaining work is to verify the application against the restored database, not to repeat the already successful release-source application tests.