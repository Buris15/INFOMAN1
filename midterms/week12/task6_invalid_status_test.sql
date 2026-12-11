-- Expected-to-fail test: 'CLOSED' is not an allowed venue_status value.
-- Run separately after task6_schema_evolution.sql.
USE eventhub_midterm;

UPDATE venues
SET venue_status = 'CLOSED'
WHERE venue_code = 'V-PARK';

-- Expected on a MySQL version that enforces CHECK constraints:
-- ERROR 3819 (HY000): Check constraint 'chk_venues_status' is violated.
