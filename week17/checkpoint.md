# INFOMAN1 Week 17 Checkpoint — F5

## Release identification

- **Project:** Pet Veterinary Clinic
- **Course milestone:** INFOMAN1 Week 17 — F5 Reproducible Database Release and Handoff
- **INFOMAN repository folder:** `week17/`
- **Shared WEBDEV2 source:** Repository branch `week17`, application at repository root (actual Git branch verification pending)
- **WEBDEV2 repository URL:** https://github.com/Buris15/WEBDEV2
- **Database release schema:** Consolidated F1–F3 structures plus F4 verification artifacts
- **Release rehearsal source:** `infoman1_vetclinic_release_source`
- **Restore target:** `infoman1_vetclinic_restore_check`
- **MySQL version / port:** MySQL Server 8.0.46 / Port 3307

## Requirement → implementation → evidence

| Requirement | Implementation / file | Evidence | Status |
|---|---|---|---|
| Fresh schema reconstruction | `release/schema.sql` | `restore_report.md` | PENDING |
| Deterministic fictional seed | `release/seed.sql` | Source/restore count outputs | PENDING |
| Current reporting views | `release/views.sql` | Report view query outputs | PENDING |
| Restricted runtime/report identities | `release/access_control.template.sql` | Actual SHOW GRANTS output | PARTIAL |
| Secure application user provisioning | `release/seed_app_users.template.sql` | Successful Manager and Reader login tests | PARTIAL |
| Backup and separate restore | `release/backup_restore.md` | `restore_report.md` | PENDING |
| Restored schema/report/constraint verification | `release/verify_release.sql` and restore queries | `evidence/` | PENDING |
| Application connection to restored schema | WEBDEV2 `week17` branch | Smoke-test evidence | PENDING |
| Release UAT | `uat.md` | Successful booking, cancellation, and login tests | PARTIAL |

## Execution order

See `release/EXECUTION_ORDER.md` and `setup.md`.

Private password-bearing copies stay outside Git. The original `infoman1_vetclinic_finals` database is preserved. All reconstruction and restore experiments use separately named rehearsal schemas.

The WEBDEV2 application was successfully connected to `infoman1_vetclinic_release_source` using the restricted `capstone_release_app` database account.

## Known limitations

- External hosting is not required for INFOMAN1; this package documents a reproducible local release rehearsal.
- Backup and restore, row-count comparison, view validation, constraints, and actual account grant verification remain pending until their evidence is confirmed.
- The application has successfully connected to the release source database, but its connection to the separate restore target has not yet been verified.
- MySQL dump view DEFINER metadata may require authorized review or recreation on the restore target.
- The complete release UAT checklist still needs to be verified.

### Actual defect encountered and correction

During Week 17 testing, the application initially failed to connect because it was using the wrong database account configuration. I corrected the environment variables and configured Spring Boot to use `capstone_release_app`.

After that, appointment booking returned HTTP 500 because the locking query attempted to lock both `vet_availability` and `veterinarian`. The restricted database account did not have the required locking permission on the veterinarian table.

I inspected `VetAvailabilityRepository.java` and removed `JOIN FETCH` from the `lockByVetAndDate` query while keeping `PESSIMISTIC_WRITE`. This allowed the application to lock only the availability record.

I verified the correction by running Maven tests and `mvnw.cmd clean verify`, both of which completed with BUILD SUCCESS. I also tested appointment booking, cancellation, Manager login, and Reader login successfully.

## Week 18 walkthrough outline

1. Requirements, ERD and table relationships.
2. Fresh schema and seed reconstruction.
3. CRUD operations and delete-policy constraints.
4. Appointment report and vaccination history views.
5. Successful appointment transaction and forced rollback.
6. Least-privilege runtime and report identities.
7. Backup creation, separate restore, restored counts/views, and application connection.
8. Known limitations and handoff instructions.

## Change log

- Added a consolidated clean-install release bundle derived from Week 13 schema, seed, and views; Week 14 capacity migration; and Week 15 authentication and privilege design.
- Added backup/restore runbook and UAT/report templates.
- Corrected the WEBDEV2 database runtime configuration to use `capstone_release_app`.
- Corrected the appointment availability locking query to preserve least-privilege database access.
- Successfully tested appointment booking and cancellation.
- Successfully tested Manager and Reader authentication.
- Successfully completed Maven tests and clean verification.
- Remaining database restore, reporting, and release evidence will be recorded after actual local verification.