-- Run as a schema maintainer against the restored database.
USE infoman1_vetclinic_release_source;

SHOW FULL TABLES;
SELECT 'owner' AS table_name, COUNT(*) AS row_count FROM owner
UNION ALL SELECT 'veterinarian', COUNT(*) FROM veterinarian
UNION ALL SELECT 'pet', COUNT(*) FROM pet
UNION ALL SELECT 'appointment', COUNT(*) FROM appointment
UNION ALL SELECT 'vaccination_record', COUNT(*) FROM vaccination_record
UNION ALL SELECT 'vet_availability', COUNT(*) FROM vet_availability
UNION ALL SELECT 'app_user', COUNT(*) FROM app_user;

SELECT * FROM vw_appointment_overview ORDER BY appointment_id;
SELECT * FROM vw_pet_vaccination_history ORDER BY pet_id, vaccination_date;
SELECT * FROM vw_week15_appointment_report ORDER BY appointment_id;

SHOW CREATE TABLE pet;
SHOW CREATE TABLE vet_availability;
SHOW CREATE TABLE app_user;
SHOW CREATE VIEW vw_week15_appointment_report;
