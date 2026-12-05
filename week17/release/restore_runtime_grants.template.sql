-- Run as authorized maintainer AFTER restoring the dump into infoman1_vetclinic_restore_check.
-- Replace both password markers with one new, strong local runtime password.
CREATE USER IF NOT EXISTS 'capstone_restore_app'@'127.0.0.1'
  IDENTIFIED BY 'REPLACE_WITH_STRONG_RESTORE_APP_PASSWORD';
CREATE USER IF NOT EXISTS 'capstone_restore_app'@'localhost'
  IDENTIFIED BY 'REPLACE_WITH_STRONG_RESTORE_APP_PASSWORD';

GRANT SELECT ON infoman1_vetclinic_restore_check.owner TO 'capstone_restore_app'@'127.0.0.1';
GRANT SELECT ON infoman1_vetclinic_restore_check.owner TO 'capstone_restore_app'@'localhost';
GRANT SELECT ON infoman1_vetclinic_restore_check.veterinarian TO 'capstone_restore_app'@'127.0.0.1';
GRANT SELECT ON infoman1_vetclinic_restore_check.veterinarian TO 'capstone_restore_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON infoman1_vetclinic_restore_check.pet TO 'capstone_restore_app'@'127.0.0.1';
GRANT SELECT, INSERT, UPDATE, DELETE ON infoman1_vetclinic_restore_check.pet TO 'capstone_restore_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON infoman1_vetclinic_restore_check.appointment TO 'capstone_restore_app'@'127.0.0.1';
GRANT SELECT, INSERT, UPDATE, DELETE ON infoman1_vetclinic_restore_check.appointment TO 'capstone_restore_app'@'localhost';
GRANT SELECT ON infoman1_vetclinic_restore_check.vaccination_record TO 'capstone_restore_app'@'127.0.0.1';
GRANT SELECT ON infoman1_vetclinic_restore_check.vaccination_record TO 'capstone_restore_app'@'localhost';
GRANT SELECT, UPDATE ON infoman1_vetclinic_restore_check.vet_availability TO 'capstone_restore_app'@'127.0.0.1';
GRANT SELECT, UPDATE ON infoman1_vetclinic_restore_check.vet_availability TO 'capstone_restore_app'@'localhost';
GRANT SELECT ON infoman1_vetclinic_restore_check.app_user TO 'capstone_restore_app'@'127.0.0.1';
GRANT SELECT ON infoman1_vetclinic_restore_check.app_user TO 'capstone_restore_app'@'localhost';
GRANT SELECT ON infoman1_vetclinic_restore_check.vw_appointment_overview TO 'capstone_restore_app'@'127.0.0.1';
GRANT SELECT ON infoman1_vetclinic_restore_check.vw_appointment_overview TO 'capstone_restore_app'@'localhost';
GRANT SELECT ON infoman1_vetclinic_restore_check.vw_pet_vaccination_history TO 'capstone_restore_app'@'127.0.0.1';
GRANT SELECT ON infoman1_vetclinic_restore_check.vw_pet_vaccination_history TO 'capstone_restore_app'@'localhost';
SHOW GRANTS FOR 'capstone_restore_app'@'127.0.0.1';
SHOW GRANTS FOR 'capstone_restore_app'@'localhost';
