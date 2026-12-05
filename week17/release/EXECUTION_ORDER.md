# Week 17 Release Bundle — Execution Order

This bundle reconstructs the Pet Veterinary Clinic database in a **separate local rehearsal schema** named `infoman1_vetclinic_release_source`. It must not be pointed at, or used to overwrite, the existing `infoman1_vetclinic_finals` database.

## Fresh source install

1. Confirm MySQL Server 8.0.16+ is running on your local development instance (the class project uses port 3307).
2. Inspect whether `infoman1_vetclinic_release_source` already exists. If it contains work, do not drop it; choose a new name and consistently edit the `CREATE DATABASE`/`USE` statements in the release SQL files.
3. As the schema maintainer, execute `schema.sql`.
4. Execute `seed.sql`. It inserts fictional owner, veterinarian, pet, appointment, vaccination, and veterinarian-capacity fixtures.
5. Execute `views.sql`. It creates the three reporting views.
6. Copy `seed_app_users.template.sql` outside Git, replace both markers with BCrypt hashes generated using WEBDEV2 `PasswordHashTool`, and execute the private copy as the maintainer.
7. Copy `access_control.template.sql` outside Git, replace password markers, and execute it as the maintainer. `CREATE USER IF NOT EXISTS` does not change a pre-existing password. If a local account already exists, inspect its host and grants and use a deliberate `ALTER USER` as the administrator.
8. Run `verify_release.sql` as the maintainer and save the actual output in the restore report/evidence.

## Backup and restore

1. Use only the disposable `infoman1_vetclinic_release_source` rehearsal database as the source. Do not export the original working database merely to create evidence.
2. Read `backup_restore.md` for the PowerShell backup/import commands. Create a *new empty* `infoman1_vetclinic_restore_check` target; never drop or reuse an unknown target.
3. Restore with an authorized maintainer so view DEFINER statements can be handled. If the dump contains a source-specific DEFINER, inspect and resolve it deliberately; do not embed root credentials in the repository.
4. Execute `restore_runtime_grants.template.sql` from a private local copy against the restored target.
5. Point a separate local application process at the restored database and verify a read plus a safe workflow. Record actual results.

## Secrets and source control

Never commit private SQL copies, passwords, BCrypt plaintext, `.env`, session cookies, or real user data. Only the templates with placeholders belong in Git.
