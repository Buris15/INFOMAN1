-- =====================================================================
-- Task 6: Schema evolution
-- Run after Task 3 Safe Change Loop (V-TEMP has been deleted).
-- =====================================================================
USE eventhub_midterm;

ALTER TABLE venues
    ADD COLUMN venue_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
        AFTER venue_capacity,
    ADD CONSTRAINT chk_venues_status
        CHECK (venue_status IN ('ACTIVE', 'MAINTENANCE', 'INACTIVE'));

-- Target a specific venue by its primary key.
UPDATE venues
SET venue_status = 'MAINTENANCE'
WHERE venue_code = 'V-PARK';

SELECT venue_code, venue_name, venue_status
FROM venues
ORDER BY venue_code;
