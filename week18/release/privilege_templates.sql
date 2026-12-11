/*
  INFOMAN1 Week 18 — SANITIZED PRIVILEGE TEMPLATE

  NOT READY TO EXECUTE AS-IS.
  Replace every <...> placeholder and review the actual application SQL first.
  Use a disposable database for revoke/restore tests.
  Never commit real passwords or private credentials.

  The WEBDEV2 local finals setup has used:
    schema: infoman1_vetclinic_finals
    runtime username: capstone_app

  The Week 17 INFOMAN1 release notes also referenced a release-source workflow
  using infoman1_vetclinic_release_source, capstone_release_app, and
  capstone_release_report. These are distinct environment identities. Confirm
  the exact account names and hosts in the current INFOMAN1 source scripts.
*/

-- 1. Inspect the connected account and existing grants.
SELECT CURRENT_USER(), DATABASE();
SHOW GRANTS;

-- 2. Inspect one account's grants (replace host exactly as created).
-- SHOW GRANTS FOR '<RUNTIME_USER>'@'<RUNTIME_HOST>';
-- SHOW GRANTS FOR '<REPORT_USER>'@'<REPORT_HOST>';

-- 3. Template only: create accounts interactively through an approved
--    administrator workflow. Replace password placeholder before execution.
-- CREATE USER '<RUNTIME_USER>'@'<RUNTIME_HOST>' IDENTIFIED BY '<SET_SECRET_OUTSIDE_GIT>';
-- CREATE USER '<REPORT_USER>'@'<REPORT_HOST>' IDENTIFIED BY '<SET_SECRET_OUTSIDE_GIT>';

-- 4. Example least-privilege shape for an application runtime account.
-- Review which statements/procedures the final service code actually needs.
-- Do not grant schema administration privileges to the application account.
-- GRANT SELECT, INSERT, UPDATE, DELETE
-- ON `<FINAL_SCHEMA>`.* TO '<RUNTIME_USER>'@'<RUNTIME_HOST>';

-- 5. Reporting permission template.
-- Prefer grants on approved views only when the view SECURITY DEFINER/INVOKER
-- behavior and dependency permissions have been verified.
-- GRANT SELECT ON `<FINAL_SCHEMA>`.`<APPROVED_REPORT_VIEW>`
-- TO '<REPORT_USER>'@'<REPORT_HOST>';

-- 6. Negative test template — connect as the reporting account, then attempt
--    a harmless write in a disposable schema. It must be denied.
-- UPDATE `<DISPOSABLE_SCHEMA>`.`<TEST_TABLE>`
-- SET `<TEST_COLUMN>` = `<TEST_COLUMN>`
-- WHERE 1 = 0;

-- 7. REVOKE/restore evidence template. Execute only in a controlled test
--    environment and preserve the exact before/after SHOW GRANTS output.
-- REVOKE SELECT ON `<FINAL_SCHEMA>`.`<APPROVED_REPORT_VIEW>`
-- FROM '<REPORT_USER>'@'<REPORT_HOST>';
-- SHOW GRANTS FOR '<REPORT_USER>'@'<REPORT_HOST>';
-- GRANT SELECT ON `<FINAL_SCHEMA>`.`<APPROVED_REPORT_VIEW>`
-- TO '<REPORT_USER>'@'<REPORT_HOST>';
-- SHOW GRANTS FOR '<REPORT_USER>'@'<REPORT_HOST>';

-- 8. Final verification from each account:
-- SELECT CURRENT_USER(), DATABASE();
-- SHOW GRANTS;
