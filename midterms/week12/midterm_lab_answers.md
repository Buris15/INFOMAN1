# INFOMAN1 — Midterm Practical Assessment: Answer Document

**Name:** _________________________________________________  
**Student ID:** ____________________________________________  
**Repository URL:** ________________________________________  
**Date Submitted:** ________________________________________

> **Evidence note:** The result sets below are expected outputs calculated from the supplied seven-row seed data and the included SQL. Run the scripts in your own MySQL 8.0 environment and replace/add screenshots or captured output where your instructor requires actual execution evidence. The expected MySQL CHECK-constraint errors can vary slightly by version; capture the message shown by your own server.

---

## Task 1: Normalization Audit & 3NF Decomposition

### Approach

I inspected the columns and composite primary key in `event_booking_flat`. The key is `(booking_id, session_code)`, but `speaker_list` contains multiple names in one field. I identified attributes that depend only on `booking_id`, attributes that depend on organizer or venue identifiers, and attributes that depend on the complete event/session key. I separated multi-valued speakers first, removed partial dependencies to reach 2NF, and then removed transitive dependencies to reach 3NF.

### 1. Data Anomalies in `event_booking_flat`

- **Update Anomaly:** The organizer `Tech Forward PH` and its email `info@techforward.ph` appear in both rows for booking `101` (`SESS-A1` and `SESS-A2`). If the email changes and only one row is updated, the same organizer will have inconsistent contact information. Venue details such as `Metro Tech Auditorium`, `Quezon City`, and capacity `300` are also repeated for bookings `101` and `103`.
- **Insertion Anomaly:** A new venue such as `V-CAMPUS` cannot be stored independently in the flat table without inventing a booking ID, session code, organizer, event title, ticket category, and ticket values. Venue details are forced to depend on the existence of a booking/session row.
- **Deletion Anomaly:** Booking `103` (`SESS-A1`) is the only supplied row for organizer `Innovate Campus Lab`. Deleting that booking row also removes the only stored copy of the organizer name and email `lead@innovatecampus.edu`, even though organizer information should be maintained independently of event bookings.

### 2. Functional Dependencies

- `booking_id -> booking_date, organizer_id, event_title, venue_code`
- `organizer_id -> organizer_name, organizer_email`
- `venue_code -> venue_name, venue_city, venue_capacity`
- `(booking_id, session_code) -> ticket_category, ticket_price, tickets_booked, speaker_list`
- `speaker_id -> speaker_name` in the normalized speaker table.
- `(booking_id, session_code, speaker_id)` identifies one speaker assignment in the junction table.

The first three dependencies also show transitive dependencies from `booking_id` through `organizer_id` and `venue_code` to their descriptive attributes.

### 3. Normalization Progression

- **First Normal Form (1NF):** Every stored field must be atomic. The comma-separated `speaker_list` values are split so that one speaker name is stored per row in a speaker relationship. The final implementation uses `speakers` and `session_speakers`, with one junction row for each speaker assigned to a session.
- **Second Normal Form (2NF):** The original key is composite: `(booking_id, session_code)`. Event-level attributes such as `booking_date`, `organizer_id`, `event_title`, and `venue_code` depend on `booking_id` alone, which is only part of the composite key. They are moved into `events`. Session ticket details remain in `sessions`, where they depend on the full composite key.
- **Third Normal Form (3NF):** Organizer names/emails depend on `organizer_id`, and venue name/city/capacity depend on `venue_code`. These are moved into `organizers` and `venues`. The `events` table stores only the corresponding foreign keys and event-specific attributes.

### 4. Final Relational Schema Notation

```text
Organizers(organizer_id PK, organizer_name, organizer_email UNIQUE)
Venues(venue_code PK, venue_name UNIQUE, venue_city, venue_capacity)
Events(booking_id PK, booking_date, organizer_id FK, event_title, venue_code FK)
Sessions(booking_id PK/FK, session_code PK, ticket_category, ticket_price, tickets_booked)
Speakers(speaker_id PK, speaker_name UNIQUE)
Session_Speakers(booking_id PK/FK, session_code PK/FK, speaker_id PK/FK)
```

The primary key of `Sessions` is the composite `(booking_id, session_code)`. `Session_Speakers` has a three-column composite primary key so the same speaker cannot be linked more than once to the same session.

### Evidence

Examples from the supplied seed data:

- Rows `(101, 'SESS-A1')` and `(101, 'SESS-A2')` repeat Tech Forward PH and the same venue information.
- Rows `(102, 'SESS-B1')` and `(104, 'SESS-C1')` repeat Green Earth Initiative and Bayview Convention Hall details.
- Row `(103, 'SESS-A1')` is the only row containing Innovate Campus Lab and its email.
- `speaker_list` contains multiple names in rows `(101, 'SESS-A1')`, `(103, 'SESS-A1')`, `(104, 'SESS-C1')`, and `(106, 'SESS-D2')`.

### Reflection

A session can have several speakers, and one speaker can appear in several sessions. A single speaker column cannot represent that many-to-many relationship without storing comma-separated values or adding repeating columns. A junction table stores one speaker-to-session link per row, keeps both sides normalized, and allows foreign keys to validate the relationship.

---

## Task 2: DDL Implementation with Constraints

### Approach

I used `INT` for numeric identifiers and counts, `VARCHAR` for names/codes, `DATE` for booking dates, and `DECIMAL(8,2)` for ticket prices to avoid floating-point rounding issues. Every table has a primary key. Foreign keys connect events to organizers and venues, sessions to events, and session-speaker links to sessions and speakers. `NOT NULL` protects required attributes, `UNIQUE` prevents duplicate organizer emails, venue names, and speaker names, `DEFAULT 0` supplies a starting ticket count, and `CHECK` constraints reject non-positive venue capacity, negative ticket prices, and negative ticket quantities.

### Code / Query Used

The complete executable DDL is in `task2_schema_ddl.sql`. Main structure:

```sql
CREATE TABLE sessions (
    booking_id INT NOT NULL,
    session_code VARCHAR(20) NOT NULL,
    ticket_category VARCHAR(50) NOT NULL,
    ticket_price DECIMAL(8,2) NOT NULL,
    tickets_booked INT NOT NULL DEFAULT 0,
    PRIMARY KEY (booking_id, session_code),
    FOREIGN KEY (booking_id) REFERENCES events (booking_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_sessions_ticket_price CHECK (ticket_price >= 0),
    CONSTRAINT chk_sessions_tickets_booked CHECK (tickets_booked >= 0)
);
```

### Evidence: Table Verification (SHOW TABLES / DESCRIBE)

Run `task2_verify_schema.sql`. Expected normalized tables:

```text
organizers
venues
events
sessions
speakers
session_speakers
```

The original `event_booking_flat` table remains available as the migration source. Capture your own `SHOW TABLES;` and `DESCRIBE` output after running the verification script.

### Reflection

The `sessions` table needs the composite primary key `(booking_id, session_code)` because a session code such as `SESS-A1` appears under more than one booking (`101` and `103`). `session_code` alone is not unique in the source data. The `session_speakers` junction table also uses a composite key containing the session key and `speaker_id` to identify each unique assignment.

---

## Task 3: Data Migration & Safe DML Operations

### Approach

I migrated data in dependency order: organizers and venues first, then events, sessions, speakers, and finally session-speaker junction rows. `SELECT DISTINCT` prevents repeated organizer, venue, and event details from creating duplicate entity records. MySQL `JSON_TABLE` turns each comma-separated speaker list into atomic speaker-name rows, which are matched to `speakers` to populate the junction table. I also inserted `V-CAMPUS` and `V-TEMP` as independent venue records for the later outer-join and delete exercises.

### Code / Query Used

The full migration is in `task3_dml_operations.sql`. The speaker split uses:

```sql
INSERT INTO speakers (speaker_name)
SELECT DISTINCT TRIM(jt.speaker_name)
FROM event_booking_flat AS f
CROSS JOIN JSON_TABLE(
    CONCAT('["', REPLACE(f.speaker_list, ', ', '","'), '"]'),
    '$[*]' COLUMNS (speaker_name VARCHAR(100) PATH '$')
) AS jt
WHERE f.speaker_list IS NOT NULL
  AND TRIM(f.speaker_list) <> '';
```

The V-CAMPUS and V-TEMP test venue rows are inserted by the same migration script.

Expected migration row counts:

```text
organizers       4
venues           5
events             6
sessions         7
speakers         7
session_speakers 11
```

### Safe Change Loop: 10% Ticket Price Increase

- **Step 1 (Preview Rows):**
  ```sql
  SELECT booking_id, session_code, ticket_category, ticket_price
  FROM sessions
  ORDER BY booking_id, session_code;
  ```
- **Step 2 (Confirm Target Count):**
  ```sql
  SELECT COUNT(*) AS target_count FROM sessions;
  ```
  Expected target count: **7 sessions**.
- **Step 3 (Execute UPDATE):**
  ```sql
  START TRANSACTION;
  UPDATE sessions
  SET ticket_price = ROUND(ticket_price * 1.10, 2);
  COMMIT;
  ```
- **Step 4 (Verify Changes):**
  ```sql
  SELECT booking_id, session_code, ticket_category, ticket_price
  FROM sessions
  ORDER BY booking_id, session_code;
  ```
  Expected ticket prices after the 10% increase:

  | Booking | Session | New price |
  |---:|---|---:|
  | 101 | SESS-A1 | 550.00 |
  | 101 | SESS-A2 | 1320.00 |
  | 102 | SESS-B1 | 385.00 |
  | 103 | SESS-A1 | 275.00 |
  | 104 | SESS-C1 | 385.00 |
  | 105 | SESS-D1 | 1650.00 |
  | 106 | SESS-D2 | 660.00 |

### Safe Change Loop: DELETE of `V-TEMP`

- **Step 1 (Preview Rows):**
  ```sql
  SELECT venue_code, venue_name, venue_city, venue_capacity
  FROM venues
  WHERE venue_code = 'V-TEMP';
  ```
- **Step 2 (Confirm Target Count):**
  ```sql
  SELECT COUNT(*) AS target_count
  FROM venues
  WHERE venue_code = 'V-TEMP';
  ```
  Expected target count: **1 venue**.
- **Step 3 (Execute DELETE):**
  ```sql
  START TRANSACTION;
  DELETE FROM venues WHERE venue_code = 'V-TEMP';
  COMMIT;
  ```
- **Step 4 (Verify Changes):**
  ```sql
  SELECT venue_code, venue_name
  FROM venues
  WHERE venue_code = 'V-TEMP';
  ```
  Expected result: **0 rows**.

### Evidence: Constraint Protection Verification

- **Invalid SQL Statement:**
  ```sql
  INSERT INTO sessions
      (booking_id, session_code, ticket_category, ticket_price, tickets_booked)
  VALUES
      (101, 'SESS-NEG', 'Test', -50.00, 1);
  ```
- **MySQL Error Message Received:**
  ```text
  Expected MySQL 8.0 CHECK-constraint error:
  ERROR 3819 (HY000): Check constraint 'chk_sessions_ticket_price' is violated.
  ```
  Run `task3_constraint_test.sql` separately and paste the exact message returned by your MySQL server here.

### Reflection

The DELETE is targeted by the primary key `venue_code` because it uniquely identifies one venue. Deleting by a non-unique venue name could affect multiple rows or remove the wrong record if names are duplicated or changed. A primary-key condition makes the intended target precise and easy to verify with a row count before deletion.

---

## Task 4: Filtering, Functions & Aggregate Analytics

### Approach

I used parentheses to make the `AND`/`OR` conditions explicit, string functions to standardize event names and combine organizer and city information, and date functions to format and extract the booking year. `LIKE` finds speaker names by their prefix. The aggregate query groups sessions by ticket category and uses `HAVING` to filter the grouped ticket totals.

### Query 1: Compound Logical Filtering with Precedence

**SQL Query:**
```sql
SELECT s.booking_id, s.session_code, e.event_title,
       s.ticket_category, s.ticket_price
FROM sessions AS s
INNER JOIN events AS e ON e.booking_id = s.booking_id
WHERE (s.ticket_category = 'Standard' AND s.ticket_price >= 500.00)
   OR (s.ticket_category = 'VIP' AND s.ticket_price >= 1200.00)
ORDER BY s.booking_id, s.session_code;
```

**Expected Output:**

| booking_id | session_code | ticket_category | ticket_price |
|---:|---|---|---:|
| 101 | SESS-A1 | Standard | 500.00 |
| 101 | SESS-A2 | VIP | 1200.00 |
| 105 | SESS-D1 | VIP | 1500.00 |
| 106 | SESS-D2 | Standard | 600.00 |

### Query 2: Scalar String & Date Functions

**SQL Query:**
```sql
SELECT e.booking_id,
       UPPER(e.event_title) AS event_title_upper,
       CONCAT(o.organizer_name, ' - ', v.venue_city) AS organizer_and_city,
       DATE_FORMAT(e.booking_date, '%d-%b-%Y') AS formatted_date,
       YEAR(e.booking_date) AS event_year
FROM events AS e
INNER JOIN organizers AS o ON o.organizer_id = e.organizer_id
INNER JOIN venues AS v ON v.venue_code = e.venue_code
ORDER BY e.booking_id;
```

**Expected Output (abbreviated columns):**

| booking_id | event_title_upper | organizer_and_city | formatted_date | event_year |
|---:|---|---|---|---:|
| 101 | MODERN WEB & DB SUMMIT | Tech Forward PH - Quezon City | 10-Apr-2025 | 2025 |
| 102 | URBAN ECOLOGY SEMINAR | Green Earth Initiative - Manila | 12-Apr-2025 | 2025 |
| 103 | AI & CLOUD INFRASTRUCTURE | Innovate Campus Lab - Quezon City | 15-Apr-2025 | 2025 |
| 104 | COMMUNITY CLIMATE ACTION | Green Earth Initiative - Manila | 18-Apr-2025 | 2025 |
| 105 | HEALTH INFORMATICS 2025 | Digital Health Alliance - Pasig | 20-Apr-2025 | 2025 |
| 106 | TELEMEDICINE IMPLEMENTATION | Digital Health Alliance - Pasig | 22-Apr-2025 | 2025 |

### Query 3: Pattern Matching with LIKE Wildcards

**SQL Query:**
```sql
SELECT speaker_id, speaker_name
FROM speakers
WHERE speaker_name LIKE 'Dr.%'
ORDER BY speaker_name;
```

**Expected Output:**

| speaker_name |
|---|
| Dr. Aquino |
| Dr. Perez |
| Dr. Reyes |

### Query 4: GROUP BY and HAVING Summary

**SQL Query:**
```sql
SELECT ticket_category,
       COUNT(*) AS session_count,
       SUM(tickets_booked) AS total_tickets_booked,
       SUM(ticket_price * tickets_booked) AS gross_ticket_value
FROM sessions
GROUP BY ticket_category
HAVING SUM(tickets_booked) >= 5
ORDER BY total_tickets_booked DESC;
```

**Expected Output (run before the 10% update):**

| ticket_category | session_count | total_tickets_booked | gross_ticket_value |
|---|---:|---:|---:|
| Student | 1 | 10 | 2500.00 |
| Standard | 4 | 18 | 8400.00 |

### Reflection

`WHERE` filters individual rows before grouping, so it cannot directly filter the result of `SUM(tickets_booked)`. `HAVING` runs after `GROUP BY` and filters aggregate groups, which is why it is used for the condition `SUM(tickets_booked) >= 5`.

---

## Task 5: Multi-Table Joins & Outer Join Diagnostics

### Approach

The report joins `events` to `organizers`, `venues`, and `sessions` using their primary-key/foreign-key relationships. The join returns event-level business information and aggregates the sessions under each event. To find unbooked venues, I start with all rows in `venues` and use a `LEFT JOIN` to events, then test for a missing event key. The silent-inner-join comparison moves the event-date predicate between `WHERE` and `ON` to show how it affects preserved venue rows.

### 1. Multi-Table INNER JOIN

**SQL Query:**
```sql
SELECT e.booking_id, e.event_title, o.organizer_name, v.venue_name,
       COUNT(s.session_code) AS session_count,
       SUM(s.tickets_booked) AS total_tickets,
       SUM(s.ticket_price * s.tickets_booked) AS gross_ticket_value
FROM events AS e
INNER JOIN organizers AS o ON o.organizer_id = e.organizer_id
INNER JOIN venues AS v ON v.venue_code = e.venue_code
INNER JOIN sessions AS s ON s.booking_id = e.booking_id
GROUP BY e.booking_id, e.event_title, o.organizer_name, v.venue_name
ORDER BY gross_ticket_value DESC, e.booking_id;
```

**Expected Output (before the 10% price increase):**

| booking_id | event_title | organizer_name | session_count | total_tickets | gross_ticket_value |
|---:|---|---|---:|---:|---:|
| 101 | Modern Web & DB Summit | Tech Forward PH | 2 | 6 | 4400.00 |
| 106 | Telemedicine Implementation | Digital Health Alliance | 1 | 6 | 3600.00 |
| 103 | AI & Cloud Infrastructure | Innovate Campus Lab | 1 | 10 | 2500.00 |
| 102 | Urban Ecology Seminar | Green Earth Initiative | 1 | 5 | 1750.00 |
| 105 | Health Informatics 2025 | Digital Health Alliance | 1 | 1 | 1500.00 |
| 104 | Community Climate Action | Green Earth Initiative | 1 | 3 | 1050.00 |

### 2. Finding Unbooked Venues (LEFT JOIN ... IS NULL)

**SQL Query:**
```sql
SELECT v.venue_code, v.venue_name, v.venue_city
FROM venues AS v
LEFT JOIN events AS e ON e.venue_code = v.venue_code
WHERE e.booking_id IS NULL
ORDER BY v.venue_code;
```

**Expected Output (before deleting V-TEMP):**

| venue_code | venue_name | venue_city |
|---|---|---|
| V-CAMPUS | Campus Events Center | San Fernando |
| V-TEMP | Temporary Events Pavilion | Vigan |

### 3. The "Silent Inner Join" Trap Comparison

- **Version A (Flawed WHERE filter):**
  ```sql
  SELECT v.venue_code, v.venue_name, e.booking_id, e.booking_date
  FROM venues AS v
  LEFT JOIN events AS e ON e.venue_code = v.venue_code
  WHERE e.booking_date >= '2025-04-15'
  ORDER BY v.venue_code, e.booking_id;
  ```
  *Result / Behavior:* Returns only event rows dated on or after 15-Apr-2025. The unbooked venues have `NULL` event columns, so they fail the WHERE condition and disappear. It returns four matching event rows across three venues.

- **Version B (Correct ON condition):**
  ```sql
  SELECT v.venue_code, v.venue_name, e.booking_id, e.booking_date
  FROM venues AS v
  LEFT JOIN events AS e
      ON e.venue_code = v.venue_code
     AND e.booking_date >= '2025-04-15'
  ORDER BY v.venue_code, e.booking_id;
  ```
  *Result / Behavior:* Preserves all five venues. It joins only events meeting the date condition, so V-CAMPUS and V-TEMP remain with `NULL` event details. It returns six rows: one for V-BAY, one for V-METRO, two for V-PARK, and one NULL-extended row for each unbooked venue.

- **Technical Explanation:** A `LEFT JOIN` first preserves every left-side venue and supplies `NULL` values for columns from `events` when no matching event exists. A condition in `WHERE` is evaluated after the join; `NULL >= '2025-04-15'` is not true, so those preserved rows are removed. Putting the date condition in `ON` restricts which event rows can match without removing unmatched venues from the left-side result.

### Reflection

`= NULL` does not work because SQL uses three-valued logic and NULL represents an unknown or missing value, not an ordinary value. The correct test is `IS NULL`, such as `WHERE e.booking_id IS NULL`, to identify rows with no matching event.

---

## Task 6: Schema Evolution & Cross-Week Synthesis

### Approach

I added `venue_status` to `venues` with `NOT NULL DEFAULT 'ACTIVE'` so existing venues receive a valid initial status automatically. A CHECK constraint limits the column to the business-approved values `ACTIVE`, `MAINTENANCE`, and `INACTIVE`. I then updated the `V-PARK` row by its primary key to demonstrate a targeted schema-aware DML operation.

### 1. ALTER TABLE Statement & Status Constraint

```sql
ALTER TABLE venues
    ADD COLUMN venue_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE'
        AFTER venue_capacity,
    ADD CONSTRAINT chk_venues_status
        CHECK (venue_status IN ('ACTIVE', 'MAINTENANCE', 'INACTIVE'));
```

### 2. Targeted Primary-Key UPDATE

```sql
UPDATE venues
SET venue_status = 'MAINTENANCE'
WHERE venue_code = 'V-PARK';
```

### 3. Constraint Test (invalid status)

- **Invalid SQL Statement:**
  ```sql
  UPDATE venues
  SET venue_status = 'CLOSED'
  WHERE venue_code = 'V-PARK';
  ```
- **MySQL Error Message Received:**
  ```text
  Expected MySQL 8.0 CHECK-constraint error:
  ERROR 3819 (HY000): Check constraint 'chk_venues_status' is violated.
  ```
  Run `task6_invalid_status_test.sql` separately and replace this with the exact error shown by your MySQL server.

### 4. Integrated Synthesis Report Query

**SQL Query:**
```sql
SELECT v.venue_code, v.venue_name, v.venue_city, v.venue_status,
       COUNT(DISTINCT e.booking_id) AS event_count,
       COALESCE(SUM(s.tickets_booked), 0) AS total_tickets_booked,
       COALESCE(SUM(s.ticket_price * s.tickets_booked), 0.00) AS gross_ticket_value,
       COALESCE(GROUP_CONCAT(DISTINCT o.organizer_name
           ORDER BY o.organizer_name SEPARATOR ', '), 'No organizer yet') AS organizers
FROM venues AS v
LEFT JOIN events AS e ON e.venue_code = v.venue_code
LEFT JOIN organizers AS o ON o.organizer_id = e.organizer_id
LEFT JOIN sessions AS s ON s.booking_id = e.booking_id
GROUP BY v.venue_code, v.venue_name, v.venue_city, v.venue_status
ORDER BY gross_ticket_value DESC, v.venue_code;
```

**Expected Output (after the 10% price increase and V-TEMP deletion):**

| venue_code | venue_name | venue_status | event_count | total_tickets_booked | gross_ticket_value |
|---|---|---|---:|---:|---:|
| V-METRO | Metro Tech Auditorium | ACTIVE | 2 | 16 | 7590.00 |
| V-PARK | Greenfield Innovation Center | MAINTENANCE | 2 | 7 | 5610.00 |
| V-BAY | Bayview Convention Hall | ACTIVE | 2 | 8 | 3080.00 |
| V-CAMPUS | Campus Events Center | ACTIVE | 0 | 0 | 0.00 |

### Reflection

Adding `NOT NULL DEFAULT 'ACTIVE'` succeeds because the database can assign the default value to existing rows as the new column is added. Each pre-existing venue receives a non-NULL value, so the NOT NULL constraint is satisfied immediately.

---

## Task 7: Self-Review & Reflection

### Self-Audit Checklist

Use this checklist after executing the scripts and capturing the evidence. Do not tick an item until you have verified it in your own MySQL session.

- [ ] All three anomalies (update, insert, delete) clearly explained with examples
- [ ] Schema systematically normalized from flat table → 1NF → 2NF → 3NF
- [ ] Speakers modeled with a junction table
- [ ] All primary keys underlined and foreign keys marked in schema notation
- [ ] DDL created with `NOT NULL`, `UNIQUE`, `DEFAULT`, and `CHECK` constraints
- [ ] 4-step Safe Change Loop followed for the UPDATE and the DELETE
- [ ] Invalid insert correctly triggered and documented MySQL constraint error
- [ ] Query 1 properly uses parentheses for `AND` / `OR` operator precedence
- [ ] Query 4 properly uses `HAVING` instead of `WHERE` for aggregate filter
- [ ] Outer join missing-record query uses `IS NULL` check
- [ ] Silent inner join trap clearly explained with both query variations
- [ ] `ALTER TABLE` successfully executed and invalid status rejected
- [ ] Integrated synthesis report combines joins, aggregation, grouping, and ordering

### Concluding Reflection

1. **What was the most significant challenge when decomposing the unnormalized flat table into 3NF, and how did separating entities improve data integrity?**

   The main challenge was identifying which attributes described an event, a session, an organizer, a venue, or a speaker when they were all repeated in one flat record. Separating these entities removed repeated descriptive data and allowed primary and foreign keys to control relationships. The speaker junction table also made the many-to-many relationship atomic and easier to maintain without comma-separated values.

2. **What are the practical performance tradeoffs between keeping a single flat table versus querying multiple normalized tables using JOINs in a high-traffic production environment?**

   A flat table can make some read queries simpler because fewer joins are required, but it repeats data, consumes more storage, and makes updates more likely to create inconsistencies. A normalized design reduces duplication and improves write integrity, but reports may require joins and indexes, which can add query cost. In a production system, suitable indexes, query plans, caching, and carefully designed reporting views can balance consistency with read performance.
