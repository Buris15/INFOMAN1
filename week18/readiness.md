# INFOMAN1 Week 18 — Separate Release-Readiness Audit

> This document records administrative readiness for the sixth ongoing-assessment entry. It is not a second copy of the final-exam technical answers and must not be used to duplicate final-exam rubric points.

## 1. Repository and source location audit

| Criterion | Status | Verification |
|---|---|---|
| INFOMAN1 repository URL recorded in `submission.md` | **PENDING** | Open the repository URL |
| `week18/` folder exists on submitted branch | **PENDING** | Check GitHub folder |
| Required Markdown files are committed | **PENDING** | Check all document paths |
| `release/` contains the complete schema DDL | **PENDING** | Verify `01_schema.sql` |
| `release/` contains fictional seed data | **PENDING** | Verify `02_seed.sql` |
| `release/` contains views | **PENDING** | Verify `03_views.sql` |
| Sanitized privilege templates are present | **PENDING** | Verify no passwords or production identities/secrets |
| Backup-generation procedure is present | **PENDING** | Verify `backup.ps1` |
| Restore verification queries are present | **PENDING** | Verify `restore_verify.sql` |
| Migration inventory is documented | **PENDING** | Check `release/migrations/README.md` |
| Assessor can access repository | **PENDING** | Test signed-out/assessor access |

## 2. Required file index

| Required path | Present | Reviewed |
|---|---|---|
| `week18/submission.md` | **PENDING** | **PENDING** |
| `week18/lecture.md` | **PENDING** | **PENDING** |
| `week18/setup.md` | **PENDING** | **PENDING** |
| `week18/test_matrix.md` | **PENDING** | **PENDING** |
| `week18/readiness.md` | **PENDING** | **PENDING** |
| `week18/release/` | **PENDING** | **PENDING** |
| `week18/evidence/` | **PENDING** | **PENDING** |

## 3. Final release and evidence audit

| Criterion | Status | Verification |
|---|---|---|
| SQL execution order is documented | **PENDING** | Review `release/README.md` |
| Schema/seed/views match WEBDEV2 `finals` branch | **PENDING** | Compare entity mappings and final DB |
| Fictional data only; no private data | **PENDING** | Review seed and backup |
| Setup instructions followed on a clean/disposable schema | **PENDING** | Record actual result |
| Test matrix records actual executed results | **PENDING** | Check skipped/failing tests are disclosed |
| Restore evidence is from a separate target | **PENDING** | Compare actual source/target schema names |
| Runtime/report privileges verified | **PENDING** | Check `CURRENT_USER()` and `SHOW GRANTS` |
| Environment/configuration examples contain placeholders only | **PENDING** | Review all release files |
| No secrets, credentials, hashes, cookies, or tokens committed | **PENDING** | Review staged and committed files |

## 4. Video audit

| Criterion | Status | Verification |
|---|---|---|
| Unlisted video URL is recorded in `submission.md` | **PENDING** | Check YouTube setting |
| Video opens while signed out/private | **PENDING** | Test in private browser |
| Narration is audible and understandable | **PENDING** | Play exported video |
| SQL, ERD, and database outputs are readable | **PENDING** | Check actual video |
| INFOMAN1 chapters have real timestamps | **PENDING** | Compare video to index |
| Video matches the submitted database release | **PENDING** | Compare commit and SQL files |
| No passwords or private details visible | **PENDING** | Review entire export |

## 5. Individual ownership and known limitations

- Student name: **[ENTER NAME]**
- Individual database work: **[DESCRIBE ACTUAL WORK]**
- Group contributors, if approved: **[LIST OR WRITE NOT APPLICABLE]**
- Known limitations are recorded in `lecture.md` and `test_matrix.md`: **PENDING**
- No unverified or skipped operation is claimed as successful: **PENDING**

## 6. Administrative sign-off

- Audit completed by: **[ENTER NAME]**
- Date: **[ENTER DATE]**
- INFOMAN1 repository URL: **[ENTER URL]**
- `week18/` folder URL: **[ENTER URL]**
- WEBDEV2 `finals` URL: **[ENTER URL]**
- Unlisted video URL: **[ENTER URL]**
- Overall readiness: **NOT VERIFIED — complete the checks above before submission**
