-- =====================================================================
-- Task 5: Multi-table joins and outer-join diagnostics
-- Run before deleting V-TEMP in task3_safe_change_loop.sql.
-- =====================================================================
USE eventhub_midterm;

-- 1. Four-table INNER JOIN with grouped business report.
SELECT
    e.booking_id,
    e.event_title,
    o.organizer_name,
    v.venue_name,
    COUNT(s.session_code) AS session_count,
    SUM(s.tickets_booked) AS total_tickets,
    SUM(s.ticket_price * s.tickets_booked) AS gross_ticket_value
FROM events AS e
INNER JOIN organizers AS o ON o.organizer_id = e.organizer_id
INNER JOIN venues AS v ON v.venue_code = e.venue_code
INNER JOIN sessions AS s ON s.booking_id = e.booking_id
GROUP BY
    e.booking_id,
    e.event_title,
    o.organizer_name,
    v.venue_name
ORDER BY gross_ticket_value DESC, e.booking_id;

-- 2. Find venues with no related event. Use IS NULL, not = NULL.
SELECT
    v.venue_code,
    v.venue_name,
    v.venue_city
FROM venues AS v
LEFT JOIN events AS e ON e.venue_code = v.venue_code
WHERE e.booking_id IS NULL
ORDER BY v.venue_code;

-- 3A. Flawed: filtering the right-hand table in WHERE removes NULL-extended
-- rows and effectively changes this LEFT JOIN into an INNER JOIN.
SELECT v.venue_code, v.venue_name, e.booking_id, e.booking_date
FROM venues AS v
LEFT JOIN events AS e ON e.venue_code = v.venue_code
WHERE e.booking_date >= '2025-04-15'
ORDER BY v.venue_code, e.booking_id;

-- 3B. Correct preserve-then-filter pattern: put the event-date predicate
-- in ON so all venues remain, even when no event matches the date condition.
SELECT v.venue_code, v.venue_name, e.booking_id, e.booking_date
FROM venues AS v
LEFT JOIN events AS e
    ON e.venue_code = v.venue_code
   AND e.booking_date >= '2025-04-15'
ORDER BY v.venue_code, e.booking_id;
