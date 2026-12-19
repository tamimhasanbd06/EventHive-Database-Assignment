
-- ============================================
-- EventHive - Sample Data
-- ============================================

-- 1. Sample Users
INSERT INTO users (name, email, password, role)
VALUES
(
    'EventHive Organizer',
    'organizer@example.com',
    'sample_hash_placeholder_1',
    'organizer'
),
(
    'Tamim Attendee',
    'tamim@example.com',
    'sample_hash_placeholder_2',
    'attendee'
),
(
    'Rahim Attendee',
    'rahim@example.com',
    'sample_hash_placeholder_3',
    'attendee'
);


-- 2. Sample Events
INSERT INTO events (
    title,
    description,
    category,
    date,
    location,
    total_seats,
    available_seats,
    price,
    organizer_id
)
VALUES
(
    'Web Development Conference',
    'A conference about modern web development.',
    'Tech',
    '2027-03-15 10:00:00+06',
    'Dhaka, Bangladesh',
    100,
    100,
    500,
    1
),
(
    'AI and Machine Learning Workshop',
    'A workshop about AI and machine learning.',
    'Tech',
    '2027-04-20 10:00:00+06',
    'Dhaka, Bangladesh',
    50,
    50,
    800,
    1
);


-- 3. Sample Bookings
-- The booking trigger calculates total_price
-- and updates available seats automatically.

INSERT INTO bookings (
    event_id,
    attendee_id,
    tickets_booked,
    total_price,
    status
)
VALUES
(1, 2, 2, 0, 'confirmed'),
(1, 3, 1, 0, 'confirmed'),
(2, 2, 1, 0, 'confirmed');
