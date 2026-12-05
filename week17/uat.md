# Week 17 Database Release UAT

Use fictional test records in the disposable release rehearsal/restore target, not the original working database. Record the tester, actual date, database name, query/operation, expected result, actual result, evidence path, and any defect/fix. All scenarios start as PENDING.

## UAT-01 — Create and read a pet

- Setup: signed in as `clinic_manager` in the packaged WEBDEV2 application connected to the release/restore schema; choose a real seeded owner.
- Action: create one uniquely named fictional pet, then read it by list/detail.
- Expected: create succeeds; the row and owner relationship can be read from MySQL; the row remains after refresh/restart.
- Actual: **PENDING**
- Evidence: **PENDING**

## UAT-02 — Update a pet

- Setup: use the test pet from UAT-01.
- Action: change its name/breed and save.
- Expected: updated values appear in the interface and in a direct read from the restore database.
- Actual: **PENDING**
- Evidence: **PENDING**

## UAT-03 — Deliberate delete-policy behavior

- Setup: select a seeded pet with appointment and/or vaccination history.
- Action: attempt delete through the supported application workflow or database constraint test.
- Expected: deletion is rejected and the pet plus history remain unchanged (the FK uses ON DELETE RESTRICT).
- Actual: **PENDING**
- Evidence: **PENDING**

## UAT-04 — Reporting view

- Setup: use the restored report view.
- Action: query `vw_appointment_overview`, `vw_pet_vaccination_history`, and `vw_week15_appointment_report`.
- Expected: joined pet, owner, veterinarian, appointment, and vaccination details are consistent with base-table records; the report-only identity can read only its approved view.
- Actual: **PENDING**
- Evidence: **PENDING**

## UAT-05 — Atomic appointment booking commit

- Setup: choose a disposable schedule row with available capacity.
- Action: book an appointment through the service/application transaction.
- Expected: the appointment row is inserted and `available_slots` decreases by exactly one in the same committed workflow.
- Actual: **PENDING**
- Evidence: **PENDING**

## UAT-06 — Forced transaction rollback

- Setup: use a separate disposable schedule row with one available slot and a controlled invalid-reference failure after the capacity update.
- Action: execute the documented rollback scenario on the disposable restore/test schema.
- Expected: appointment insert fails; the transaction rolls back; slot count returns to its original value; no partial appointment remains.
- Actual: **PENDING**
- Evidence: **PENDING**

## Final UAT summary

| Scenario | Actual result | Evidence | Status |
|---|---|---|---|
| UAT-01 Create/read | PENDING | PENDING | PENDING |
| UAT-02 Update | PENDING | PENDING | PENDING |
| UAT-03 Delete policy | PENDING | PENDING | PENDING |
| UAT-04 Report | PENDING | PENDING | PENDING |
| UAT-05 Atomic commit | PENDING | PENDING | PENDING |
| UAT-06 Rollback | PENDING | PENDING | PENDING |
