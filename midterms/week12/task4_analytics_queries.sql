-- =====================================================================
-- Task 4: Filtering, functions, LIKE, GROUP BY and HAVING
-- Run before task3_safe_change_loop.sql so ticket prices remain original.
-- =====================================================================
USE eventhub_midterm;

-- Query 1: Compound logical filtering with explicit AND/OR precedence.
-- Select qualifying Standard tickets priced >= 500 OR VIP tickets >= 1200.
SELECT
    s.booking_id,
    s.session_code,
    e.event_title,
    s.ticket_category,
    s.ticket_price
FROM sessions AS s
INNER JOIN events AS e ON e.booking_id = s.booking_id
WHERE (s.ticket_category = 'Standard' AND s.ticket_price >= 500.00)
   OR (s.ticket_category = 'VIP' AND s.ticket_price >= 1200.00)
ORDER BY s.booking_id, s.session_code;

-- Query 2: Scalar string and date functions.
SELECT
    e.booking_id,
    UPPER(e.event_title) AS event_title_upper,
    CONCAT(o.organizer_name, ' - ', v.venue_city) AS organizer_and_city,
    DATE_FORMAT(e.booking_date, '%d-%b-%Y') AS formatted_date,
    YEAR(e.booking_date) AS event_year
FROM events AS e
INNER JOIN organizers AS o ON o.organizer_id = e.organizer_id
INNER JOIN venues AS v ON v.venue_code = e.venue_code
ORDER BY e.booking_id;

-- Query 3: Pattern matching with LIKE. Find speakers whose names start with Dr.
SELECT speaker_id, speaker_name
FROM speakers
WHERE speaker_name LIKE 'Dr.%'
ORDER BY speaker_name;

-- Query 4: Multi-row aggregate, GROUP BY and HAVING.
-- HAVING filters the grouped aggregate total, not individual source rows.
SELECT
    ticket_category,
    COUNT(*) AS session_count,
    SUM(tickets_booked) AS total_tickets_booked,
    SUM(ticket_price * tickets_booked) AS gross_ticket_value
FROM sessions
GROUP BY ticket_category
HAVING SUM(tickets_booked) >= 5
ORDER BY total_tickets_booked DESC;

-- Week 7 pagination example on a stable ordered list.
SELECT booking_id, session_code, ticket_category, ticket_price
FROM sessions
ORDER BY booking_id, session_code
LIMIT 3 OFFSET 0;
