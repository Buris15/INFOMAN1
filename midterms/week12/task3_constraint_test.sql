-- Expected-to-fail test: CHECK constraint rejects a negative ticket price.
-- Run this statement separately after Task 3 migration. booking_id 101 exists.
USE eventhub_midterm;

INSERT INTO sessions
    (booking_id, session_code, ticket_category, ticket_price, tickets_booked)
VALUES
    (101, 'SESS-NEG', 'Test', -50.00, 1);

-- Expected on a MySQL version that enforces CHECK constraints:
-- ERROR 3819 (HY000): Check constraint 'chk_sessions_ticket_price' is violated.
