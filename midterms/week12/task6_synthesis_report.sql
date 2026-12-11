-- =====================================================================
-- Task 6: Integrated cross-week synthesis report
-- Run after task6_schema_evolution.sql and the expected-failure test.
-- =====================================================================
USE eventhub_midterm;

SELECT
    v.venue_code,
    v.venue_name,
    v.venue_city,
    v.venue_status,
    COUNT(DISTINCT e.booking_id) AS event_count,
    COALESCE(SUM(s.tickets_booked), 0) AS total_tickets_booked,
    COALESCE(SUM(s.ticket_price * s.tickets_booked), 0.00) AS gross_ticket_value,
    COALESCE(
        GROUP_CONCAT(DISTINCT o.organizer_name ORDER BY o.organizer_name SEPARATOR ', '),
        'No organizer yet'
    ) AS organizers
FROM venues AS v
LEFT JOIN events AS e ON e.venue_code = v.venue_code
LEFT JOIN organizers AS o ON o.organizer_id = e.organizer_id
LEFT JOIN sessions AS s ON s.booking_id = e.booking_id
GROUP BY
    v.venue_code,
    v.venue_name,
    v.venue_city,
    v.venue_status
ORDER BY gross_ticket_value DESC, v.venue_code;
