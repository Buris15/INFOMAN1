# INFOMAN1 Week 18 — Final Test Matrix and Restore Evidence

> Fill in the Actual Result and Evidence columns only after executing each test against the submitted release. A command being written in a file is not a test result.

## 1. Test environment

| Field | Actual value |
|---|---|
| Tester | **[ENTER NAME]** |
| Date/time | **[ENTER ACTUAL DATE/TIME]** |
| INFOMAN1 repository commit | **[ENTER ACTUAL COMMIT]** |
| WEBDEV2 application commit | **[ENTER ACTUAL FINALS COMMIT]** |
| MySQL Server version | **[RECHECK; Week 17 setup identified 8.0.46]** |
| MySQL client version | **[RUN mysql --version]** |
| mysqldump version | **[RUN mysqldump --version]** |
| Host / port | **[VERIFY ACTUAL HOST / PORT; previously 127.0.0.1:3307]** |
| Source schema | `infoman1_vetclinic_finals` — verify actual |
| Restore target | `infoman1_vetclinic_restore_check` — verify actual |
| Runtime identity | **[RECORD CURRENT_USER(), no password]** |
| Reporting identity | **[RECORD CURRENT_USER(), no password]** |

## 2. Database reconstruction and relational integrity

| ID | Test | Expected result | Actual result | Evidence |
|---|---|---|---|---|
| DB-01 | Execute schema DDL on fresh disposable schema | All expected domain/account tables and constraints are created | **PENDING** | `evidence/01_schema_rebuild.png` |
| DB-02 | Execute fictional seed data | Inserts succeed in FK-safe order and expected records exist | **PENDING** | `evidence/02_seed_results.png` |
| DB-03 | Inspect PK/FK definitions | Actual keys/cardinalities agree with ERD | **PENDING** | `evidence/03_keys_relationships.png` |
| DB-04 | Check duplicate microchip | Duplicate unique value is rejected or integrity check returns no duplicate rows | **PENDING** | `evidence/04_constraints.png` |
| DB-05 | Check invalid owner FK | Invalid relationship is rejected by database | **PENDING** | `evidence/04_constraints.png` |
| DB-06 | Check negative age | Invalid age is rejected by database/application rule as designed | **PENDING** | `evidence/04_constraints.png` |
| DB-07 | Check deletion policy | Referenced/history records follow actual FK delete behavior | **PENDING** | `evidence/05_delete_policy.png` |

## 3. CRUD and reporting

| ID | Test | Expected result | Actual result | Evidence |
|---|---|---|---|---|
| CRUD-01 | Create/read/update/delete a pet through application | CRUD operations work and changes persist in MySQL | **PENDING** | `evidence/06_pet_crud.png` |
| CRUD-02 | Create/read/update/delete/cancel appointment through application | Records and availability remain consistent | **PENDING** | `evidence/07_appointment_crud.png` |
| SQL-01 | Run joined pet-owner query | Returned owner details match pet's owner FK | **PENDING** | `evidence/08_join_reports.png` |
| VIEW-01 | Execute `vw_appointment_overview` | Output matches joined source rows | **PENDING** | `evidence/09_views.png` |
| VIEW-02 | Execute `vw_pet_vaccination_history` | Output matches vaccination rows and actual join behavior | **PENDING** | `evidence/09_views.png` |
| VIEW-03 | Change a disposable base row and re-query view | View reflects the base-table change | **PENDING** | `evidence/09_views.png` |

## 4. Transactions and savepoints

| ID | Test | Expected result | Actual result | Evidence |
|---|---|---|---|---|
| TX-01 | Successful application booking | Appointment insert and availability update commit together | **PENDING** | `evidence/10_transaction_success.png` |
| TX-02 | Force controlled post-write failure | No partial appointment or capacity update remains | **PENDING** | `evidence/11_transaction_rollback.png` |
| TX-03 | SQL savepoint and rollback-to-savepoint | Post-savepoint changes are undone; earlier transaction changes remain pending | **PENDING** | `evidence/12_savepoint.png` |
| TX-04 | Full SQL rollback | All remaining uncommitted changes are cancelled | **PENDING** | `evidence/12_savepoint.png` |

## 5. Privilege checks

| ID | Test | Expected result | Actual result | Evidence |
|---|---|---|---|---|
| ACL-01 | Runtime identity check | `CURRENT_USER()` reports expected restricted account/host | **PENDING** | `evidence/13_runtime_grants.png` |
| ACL-02 | Runtime allowed application query/write | Required application action succeeds | **PENDING** | `evidence/13_runtime_grants.png` |
| ACL-03 | Restricted runtime schema operation | Unneeded schema DDL is denied in a disposable test | **PENDING** | `evidence/13_runtime_grants.png` |
| ACL-04 | Reporting account SELECT | Approved report query works | **PENDING** | `evidence/14_report_account.png` |
| ACL-05 | Reporting account write | INSERT/UPDATE/DELETE is denied | **PENDING** | `evidence/14_report_account.png` |
| ACL-06 | REVOKE and restore | Permissions are revoked and restored as documented in a controlled test | **PENDING** | `evidence/15_revoke_restore.png` |

## 6. Backup and restore

| ID | Test | Expected result | Actual result | Evidence |
|---|---|---|---|---|
| REC-01 | Generate backup with `release/backup.ps1` | Dump exists, is non-empty, and command exits successfully | **PENDING** | `evidence/16_backup_file.png` |
| REC-02 | Restore into separate target schema | Restore completes without overwriting source | **PENDING** | `evidence/17_restore_output.png` |
| REC-03 | Compare table row counts | Source and restored counts match for each required table | **PENDING** | `evidence/18_restore_counts.png` |
| REC-04 | Verify views in restored schema | Required views exist and execute correctly | **PENDING** | `evidence/19_restore_views.png` |
| REC-05 | Connect application to final database | Application starts and reads data using restricted account | **PENDING** | `evidence/20_application_connection.png` |

## 7. Actual restore comparison

Fill the values from actual SQL output:

| Table | Source rows | Restored rows | Match? |
|---|---:|---:|---|
| `owner` | **PENDING** | **PENDING** | **PENDING** |
| `veterinarian` | **PENDING** | **PENDING** | **PENDING** |
| `pet` | **PENDING** | **PENDING** | **PENDING** |
| `appointment` | **PENDING** | **PENDING** | **PENDING** |
| `vaccination_record` | **PENDING** | **PENDING** | **PENDING** |
| `vet_availability` | **PENDING** | **PENDING** | **PENDING** |
| `app_user` | **PENDING** | **PENDING** | **PENDING** |

## 8. Known limitations and skipped tests

Record tests that were not executed, skipped, or failed. The archived WEBDEV2 Week 17 Maven report showed two MySQL appointment transaction integration tests skipped; this historical fact does not establish the INFOMAN1 Week 18 transaction/restore tests passed.

| Item | Status | Explanation / next action |
|---|---|---|
| Actual INFOMAN1 schema/seed/view scripts added | **PENDING** | Copy from existing INFOMAN1 repository |
| Fresh-database reconstruction | **PENDING** | Execute all release SQL in order |
| MySQL transaction rollback proof | **PENDING** | Run matching integration test and verify rows |
| Restricted runtime/report tests | **PENDING** | Execute with exact final identities |
| Separate-target restore | **PENDING** | Run backup/restore and compare data |
| Remaining defect/limitation | **[COMPLETE]** | State honestly |

## 9. Tester sign-off

- Tester: **[ENTER NAME]**
- Final result: **[PASS / PASS WITH LIMITATIONS / NOT READY]**
- Tested commit: **[ENTER COMMIT]**
- Date: **[ENTER DATE]**
- Summary: **[WRITE A SHORT SUMMARY BASED ON ACTUAL RESULTS]**
