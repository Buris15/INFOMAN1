-- INFOMAN1 Week 17 F5 — sanitized least-privilege account template.
-- COPY outside Git and replace all password markers with different strong secrets.
-- Run as the authorized MySQL schema maintainer AFTER schema.sql, seed.sql, views.sql.
-- CREATE USER IF NOT EXISTS does not reset a pre-existing user's password.
USE infoman1_vetclinic_release_source;

CREATE USER IF NOT EXISTS 'capstone_release_app'@'127.0.0.1'
  IDENTIFIED BY 'REPLACE_WITH_STRONG_RELEASE_APP_PASSWORD';
CREATE USER IF NOT EXISTS 'capstone_release_app'@'localhost'
  IDENTIFIED BY 'REPLACE_WITH_STRONG_RELEASE_APP_PASSWORD';

CREATE USER IF NOT EXISTS 'capstone_release_report'@'127.0.0.1'
  IDENTIFIED BY 'REPLACE_WITH_DIFFERENT_STRONG_REPORT_PASSWORD';
CREATE USER IF NOT EXISTS 'capstone_release_report'@'localhost'
  IDENTIFIED BY 'REPLACE_WITH_DIFFERENT_STRONG_REPORT_PASSWORD';

-- Runtime identity: no CREATE, ALTER, DROP, GRANT or INSERT on app_user.
GRANT SELECT ON infoman1_vetclinic_release_source.owner TO 'capstone_release_app'@'127.0.0.1';
GRANT SELECT ON infoman1_vetclinic_release_source.owner TO 'capstone_release_app'@'localhost';
GRANT SELECT ON infoman1_vetclinic_release_source.veterinarian TO 'capstone_release_app'@'127.0.0.1';
GRANT SELECT ON infoman1_vetclinic_release_source.veterinarian TO 'capstone_release_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON infoman1_vetclinic_release_source.pet TO 'capstone_release_app'@'127.0.0.1';
GRANT SELECT, INSERT, UPDATE, DELETE ON infoman1_vetclinic_release_source.pet TO 'capstone_release_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON infoman1_vetclinic_release_source.appointment TO 'capstone_release_app'@'127.0.0.1';
GRANT SELECT, INSERT, UPDATE, DELETE ON infoman1_vetclinic_release_source.appointment TO 'capstone_release_app'@'localhost';
GRANT SELECT ON infoman1_vetclinic_release_source.vaccination_record TO 'capstone_release_app'@'127.0.0.1';
GRANT SELECT ON infoman1_vetclinic_release_source.vaccination_record TO 'capstone_release_app'@'localhost';
GRANT SELECT, UPDATE ON infoman1_vetclinic_release_source.vet_availability TO 'capstone_release_app'@'127.0.0.1';
GRANT SELECT, UPDATE ON infoman1_vetclinic_release_source.vet_availability TO 'capstone_release_app'@'localhost';
GRANT SELECT ON infoman1_vetclinic_release_source.app_user TO 'capstone_release_app'@'127.0.0.1';
GRANT SELECT ON infoman1_vetclinic_release_source.app_user TO 'capstone_release_app'@'localhost';
GRANT SELECT ON infoman1_vetclinic_release_source.vw_appointment_overview TO 'capstone_release_app'@'127.0.0.1';
GRANT SELECT ON infoman1_vetclinic_release_source.vw_appointment_overview TO 'capstone_release_app'@'localhost';
GRANT SELECT ON infoman1_vetclinic_release_source.vw_pet_vaccination_history TO 'capstone_release_app'@'127.0.0.1';
GRANT SELECT ON infoman1_vetclinic_release_source.vw_pet_vaccination_history TO 'capstone_release_app'@'localhost';

-- Reporting identity is restricted to the approved report view.
GRANT SELECT ON infoman1_vetclinic_release_source.vw_week15_appointment_report TO 'capstone_release_report'@'127.0.0.1';
GRANT SELECT ON infoman1_vetclinic_release_source.vw_week15_appointment_report TO 'capstone_release_report'@'localhost';

SHOW GRANTS FOR 'capstone_release_app'@'127.0.0.1';
SHOW GRANTS FOR 'capstone_release_app'@'localhost';
SHOW GRANTS FOR 'capstone_release_report'@'127.0.0.1';
SHOW GRANTS FOR 'capstone_release_report'@'localhost';
