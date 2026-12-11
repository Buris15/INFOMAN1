-- =====================================================================
-- Task 3: Four-step Safe Change Loop
-- Run after collecting Task 4 and Task 5 outputs.
-- =====================================================================
USE eventhub_midterm;

-- SAFE UPDATE: increase every session ticket price by 10%.
-- Step 1: Preview the exact target rows.
SELECT booking_id, session_code, ticket_category, ticket_price
FROM sessions
ORDER BY booking_id, session_code;

-- Step 2: Confirm the target count. Expected: 7 rows.
SELECT COUNT(*) AS target_count
FROM sessions;

-- Step 3: Execute the update in a transaction.
START TRANSACTION;
UPDATE sessions
SET ticket_price = ROUND(ticket_price * 1.10, 2);
SELECT ROW_COUNT() AS rows_updated;
COMMIT;

-- Step 4: Verify the new prices.
SELECT booking_id, session_code, ticket_category, ticket_price
FROM sessions
ORDER BY booking_id, session_code;

-- SAFE DELETE: remove only V-TEMP.
-- Step 1: Preview the exact primary-key row.
SELECT venue_code, venue_name, venue_city, venue_capacity
FROM venues
WHERE venue_code = 'V-TEMP';

-- Step 2: Confirm the target count. Expected: 1 row.
SELECT COUNT(*) AS target_count
FROM venues
WHERE venue_code = 'V-TEMP';

-- Step 3: Delete by the primary key inside a transaction.
START TRANSACTION;
DELETE FROM venues
WHERE venue_code = 'V-TEMP';
SELECT ROW_COUNT() AS rows_deleted;
COMMIT;

-- Step 4: Verify that V-TEMP no longer exists.
SELECT venue_code, venue_name
FROM venues
WHERE venue_code = 'V-TEMP';
