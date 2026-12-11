-- =====================================================================
-- Task 2: EventHub normalized 3NF schema
-- MySQL 8.0.16+ (CHECK constraints enforced)
-- Run eventhub_seed.sql first.
-- =====================================================================

USE eventhub_midterm;

-- Drop only the normalized target tables, preserving event_booking_flat.
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS session_speakers;
DROP TABLE IF EXISTS speakers;
DROP TABLE IF EXISTS sessions;
DROP TABLE IF EXISTS events;
DROP TABLE IF EXISTS venues;
DROP TABLE IF EXISTS organizers;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE organizers (
    organizer_id INT NOT NULL,
    organizer_name VARCHAR(100) NOT NULL,
    organizer_email VARCHAR(100) NOT NULL,
    PRIMARY KEY (organizer_id),
    CONSTRAINT uq_organizers_email UNIQUE (organizer_email)
) ENGINE=InnoDB;

CREATE TABLE venues (
    venue_code VARCHAR(20) NOT NULL,
    venue_name VARCHAR(100) NOT NULL,
    venue_city VARCHAR(50) NOT NULL,
    venue_capacity INT NOT NULL,
    PRIMARY KEY (venue_code),
    CONSTRAINT uq_venues_name UNIQUE (venue_name),
    CONSTRAINT chk_venues_capacity CHECK (venue_capacity > 0)
) ENGINE=InnoDB;

CREATE TABLE events (
    booking_id INT NOT NULL,
    booking_date DATE NOT NULL,
    organizer_id INT NOT NULL,
    event_title VARCHAR(150) NOT NULL,
    venue_code VARCHAR(20) NOT NULL,
    PRIMARY KEY (booking_id),
    CONSTRAINT fk_events_organizer
        FOREIGN KEY (organizer_id) REFERENCES organizers (organizer_id),
    CONSTRAINT fk_events_venue
        FOREIGN KEY (venue_code) REFERENCES venues (venue_code)
) ENGINE=InnoDB;

CREATE TABLE sessions (
    booking_id INT NOT NULL,
    session_code VARCHAR(20) NOT NULL,
    ticket_category VARCHAR(50) NOT NULL,
    ticket_price DECIMAL(8,2) NOT NULL,
    tickets_booked INT NOT NULL DEFAULT 0,
    PRIMARY KEY (booking_id, session_code),
    CONSTRAINT fk_sessions_event
        FOREIGN KEY (booking_id) REFERENCES events (booking_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_sessions_ticket_price CHECK (ticket_price >= 0),
    CONSTRAINT chk_sessions_tickets_booked CHECK (tickets_booked >= 0)
) ENGINE=InnoDB;

CREATE TABLE speakers (
    speaker_id INT NOT NULL AUTO_INCREMENT,
    speaker_name VARCHAR(100) NOT NULL,
    PRIMARY KEY (speaker_id),
    CONSTRAINT uq_speakers_name UNIQUE (speaker_name)
) ENGINE=InnoDB;

CREATE TABLE session_speakers (
    booking_id INT NOT NULL,
    session_code VARCHAR(20) NOT NULL,
    speaker_id INT NOT NULL,
    PRIMARY KEY (booking_id, session_code, speaker_id),
    CONSTRAINT fk_session_speakers_session
        FOREIGN KEY (booking_id, session_code)
        REFERENCES sessions (booking_id, session_code)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_session_speakers_speaker
        FOREIGN KEY (speaker_id) REFERENCES speakers (speaker_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;
