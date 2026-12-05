-- OPTIONAL: copy outside Git and replace placeholders with unique strong passwords.
-- Run as an administrator on the local MySQL server. These are not application identities.
CREATE USER IF NOT EXISTS 'capstone_backup'@'127.0.0.1'
  IDENTIFIED BY 'backup';
CREATE USER IF NOT EXISTS 'capstone_backup'@'localhost'
  IDENTIFIED BY 'backup';
GRANT SELECT, SHOW VIEW, TRIGGER ON infoman1_vetclinic_release_source.*
  TO 'capstone_backup'@'127.0.0.1';
GRANT SELECT, SHOW VIEW, TRIGGER ON infoman1_vetclinic_release_source.*
  TO 'capstone_backup'@'localhost';
SHOW GRANTS FOR 'capstone_backup'@'127.0.0.1';
SHOW GRANTS FOR 'capstone_backup'@'localhost';
-- Restore/import is performed by an authorized maintainer into a new empty target,
-- because view DEFINER handling may require administrative rights.
