-- =====================================================================
-- Task 3: Migrate the flat seed data into the normalized tables.
-- Prerequisites: eventhub_seed.sql and task2_schema_ddl.sql have run.
-- =====================================================================

USE eventhub_midterm;
START TRANSACTION;

-- 1. Migrate each organizer once.
INSERT INTO organizers (organizer_id, organizer_name, organizer_email)
SELECT DISTINCT organizer_id, organizer_name, organizer_email
FROM event_booking_flat;

-- 2. Migrate each venue once.
INSERT INTO venues (venue_code, venue_name, venue_city, venue_capacity)
SELECT DISTINCT venue_code, venue_name, venue_city, venue_capacity
FROM event_booking_flat;

-- 3. Migrate each event once. booking_id identifies the event.
INSERT INTO events (booking_id, booking_date, organizer_id, event_title, venue_code)
SELECT DISTINCT booking_id, booking_date, organizer_id, event_title, venue_code
FROM event_booking_flat;

-- 4. Migrate the session/ticket details. The composite key is retained.
INSERT INTO sessions
    (booking_id, session_code, ticket_category, ticket_price, tickets_booked)
SELECT
    booking_id, session_code, ticket_category, ticket_price, tickets_booked
FROM event_booking_flat;

-- 5. Split comma-separated speaker names into one atomic speaker per row.
-- JSON_TABLE converts values such as 'Dr. Perez, Engr. Cruz' into two rows.
-- The derived source excludes NULL/blank lists before JSON_TABLE evaluates them.
INSERT INTO speakers (speaker_name)
SELECT DISTINCT TRIM(jt.speaker_name)
FROM (
    SELECT booking_id, session_code, speaker_list
    FROM event_booking_flat
    WHERE speaker_list IS NOT NULL AND TRIM(speaker_list) <> ''
) AS f
CROSS JOIN JSON_TABLE(
    CONCAT('["', REPLACE(f.speaker_list, ', ', '","'), '"]'),
    '$[*]' COLUMNS (speaker_name VARCHAR(100) PATH '$')
) AS jt;

-- 6. Build the many-to-many junction table using the composite session key
-- and the unique speaker name.
INSERT INTO session_speakers (booking_id, session_code, speaker_id)
SELECT DISTINCT
    f.booking_id,
    f.session_code,
    sp.speaker_id
FROM (
    SELECT booking_id, session_code, speaker_list
    FROM event_booking_flat
    WHERE speaker_list IS NOT NULL AND TRIM(speaker_list) <> ''
) AS f
CROSS JOIN JSON_TABLE(
    CONCAT('["', REPLACE(f.speaker_list, ', ', '","'), '"]'),
    '$[*]' COLUMNS (speaker_name VARCHAR(100) PATH '$')
) AS jt
INNER JOIN speakers AS sp
    ON sp.speaker_name = TRIM(jt.speaker_name);

-- 7. Add independent venues for the unbooked-venue and deletion exercises.
INSERT INTO venues (venue_code, venue_name, venue_city, venue_capacity)
VALUES
    ('V-CAMPUS', 'Campus Events Center', 'San Fernando', 200),
    ('V-TEMP', 'Temporary Events Pavilion', 'Vigan', 100);

COMMIT;

-- Migration checks: expected 4 organizers, 5 venues, 6 events,
-- 7 sessions, 7 speakers, and 11 session-speaker links.
SELECT 'organizers' AS table_name, COUNT(*) AS row_count FROM organizers
UNION ALL SELECT 'venues', COUNT(*) FROM venues
UNION ALL SELECT 'events', COUNT(*) FROM events
UNION ALL SELECT 'sessions', COUNT(*) FROM sessions
UNION ALL SELECT 'speakers', COUNT(*) FROM speakers
UNION ALL SELECT 'session_speakers', COUNT(*) FROM session_speakers;

SELECT
    ss.booking_id,
    ss.session_code,
    GROUP_CONCAT(sp.speaker_name ORDER BY sp.speaker_name SEPARATOR ', ') AS speakers
FROM session_speakers AS ss
INNER JOIN speakers AS sp ON sp.speaker_id = ss.speaker_id
GROUP BY ss.booking_id, ss.session_code
ORDER BY ss.booking_id, ss.session_code;
