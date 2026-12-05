# INFOMAN1 Week 17 — F5 Database Release and Handoff

This folder continues the same Pet Veterinary Clinic schema used by WEBDEV2. It does not create a new project. The Week 17 release scripts consolidate the earlier schema and migrations for a clean local rehearsal while preserving Weeks 13–16 unchanged.

## Start here

1. Read `setup.md`.
2. Read `release/EXECUTION_ORDER.md`.
3. Install to the dedicated disposable `infoman1_vetclinic_release_source`, **not** `infoman1_vetclinic_finals`.
4. Provision application users and least-privilege MySQL identities from private copies of the templates.
5. Follow `release/backup_restore.md` to restore into a separate new `infoman1_vetclinic_restore_check` database.
6. Record actual results in `restore_report.md` and `uat.md`.
7. Complete `lecture.md` and `checkpoint.md` with your actual findings.

## Deliverables

- `release/`: complete schema, seed data, views, sanitized account templates, verification, backup/restore instructions.
- `setup.md`: clean install, configuration, startup and troubleshooting.
- `restore_report.md`: actual backup/restore record (starts pending).
- `uat.md`: six acceptance scenarios (start pending).
- `lecture.md`: deployment/release and recovery reasoning.
- `checkpoint.md`: requirement/evidence map and Week 18 outline.
- `evidence/`: actual screenshots and query exports.

**Important:** This ZIP contains the prepared database release and documentation templates, not a backup generated from your MySQL server. No restore, UAT or MySQL execution has been performed by package creation. Do not mark pending results as passed before you run them locally.
