/*
  INFOMAN1 Week 18 — READ-ONLY RESTORE VERIFICATION

  Change the schema identifiers below to the actual source and restore schema.
  This file uses known project table/view names. Confirm each object exists in
  the installed release before running. Run after restore to a separate target.
*/

-- 1. Confirm MySQL/server/schema/account identity.
SELECT VERSION() AS mysql_version,
       @@port AS mysql_port,
       DATABASE() AS current_database,
       CURRENT_USER() AS current_account;

-- 2. Confirm actual tables in the current schema.
SHOW FULL TABLES;

-- 3. Confirm expected project tables.
SELECT
  TABLE_NAME,
  TABLE_TYPE
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE()
ORDER BY TABLE_NAME;

-- 4. Inspect primary/foreign-key metadata in the current schema.
SELECT
  TABLE_NAME,
  COLUMN_NAME,
  CONSTRAINT_NAME,
  REFERENCED_TABLE_NAME,
  REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = DATABASE()
ORDER BY TABLE_NAME, CONSTRAINT_NAME, ORDINAL_POSITION;

-- 5. Current-schema row counts.
SELECT 'owner' AS table_name, COUNT(*) AS total_rows FROM owner
UNION ALL
SELECT 'veterinarian', COUNT(*) FROM veterinarian
UNION ALL
SELECT 'pet', COUNT(*) FROM pet
UNION ALL
SELECT 'appointment', COUNT(*) FROM appointment
UNION ALL
SELECT 'vaccination_record', COUNT(*) FROM vaccination_record
UNION ALL
SELECT 'vet_availability', COUNT(*) FROM vet_availability
UNION ALL
SELECT 'app_user', COUNT(*) FROM app_user;

-- 6. Verify the known report views are present.
SHOW FULL TABLES WHERE Table_type = 'VIEW';

-- 7. Execute the views to verify they are usable.
SELECT * FROM vw_appointment_overview;
SELECT * FROM vw_pet_vaccination_history;

-- 8. Check foreign-key references from the current schema for orphan rows.
-- This is metadata inspection; compare the output with the DDL and expected FK rules.
SELECT
  TABLE_NAME,
  COLUMN_NAME,
  REFERENCED_TABLE_NAME,
  REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = DATABASE()
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;

/*
  Cross-schema comparison:
  For a source schema named `infoman1_vetclinic_release_source` and target
  `infoman1_vetclinic_restore_check`, run the following only if both schemas
  actually exist and contain these exact table names.

  SELECT 'owner' AS table_name,
         (SELECT COUNT(*) FROM infoman1_vetclinic_release_source.owner) AS source_rows,
         (SELECT COUNT(*) FROM infoman1_vetclinic_restore_check.owner) AS restored_rows
  UNION ALL
  SELECT 'veterinarian',
         (SELECT COUNT(*) FROM infoman1_vetclinic_release_source.veterinarian),
         (SELECT COUNT(*) FROM infoman1_vetclinic_restore_check.veterinarian)
  UNION ALL
  SELECT 'pet',
         (SELECT COUNT(*) FROM infoman1_vetclinic_release_source.pet),
         (SELECT COUNT(*) FROM infoman1_vetclinic_restore_check.pet)
  UNION ALL
  SELECT 'appointment',
         (SELECT COUNT(*) FROM infoman1_vetclinic_release_source.appointment),
         (SELECT COUNT(*) FROM infoman1_vetclinic_restore_check.appointment)
  UNION ALL
  SELECT 'vaccination_record',
         (SELECT COUNT(*) FROM infoman1_vetclinic_release_source.vaccination_record),
         (SELECT COUNT(*) FROM infoman1_vetclinic_restore_check.vaccination_record)
  UNION ALL
  SELECT 'vet_availability',
         (SELECT COUNT(*) FROM infoman1_vetclinic_release_source.vet_availability),
         (SELECT COUNT(*) FROM infoman1_vetclinic_restore_check.vet_availability)
  UNION ALL
  SELECT 'app_user',
         (SELECT COUNT(*) FROM infoman1_vetclinic_release_source.app_user),
         (SELECT COUNT(*) FROM infoman1_vetclinic_restore_check.app_user);
*/
