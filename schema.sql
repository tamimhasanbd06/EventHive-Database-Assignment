
-- ============================================================
-- EventHive - Complete Database Schema
-- Assignment 3 | Batch 8
-- Database: PostgreSQL
--
-- Includes:
-- 1. Users, Events and Bookings tables
-- 2. Primary Keys and Foreign Keys
-- 3. UNIQUE and CHECK constraints
-- 4. Identity columns
-- 5. Timestamp defaults
-- 6. Database functions
-- 7. Database triggers
-- ============================================================


-- ============================================================
-- 1. USERS TABLE
-- ============================================================

CREATE TABLE public.users (
    id INTEGER GENERATED ALWAYS AS IDENTITY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    password TEXT NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'attendee',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT users_pkey PRIMARY KEY (id),
    CONSTRAINT users_email_key UNIQUE (email),
    CONSTRAINT check_user_role
        CHECK (role IN ('attendee', 'organizer'))
);


-- ============================================================
-- 2. EVENTS TABLE
-- ============================================================

CREATE TABLE public.events (
    id INTEGER GENERATED ALWAYS AS IDENTITY,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    category VARCHAR(100) NOT NULL,
    date TIMESTAMPTZ NOT NULL,
    location VARCHAR(255) NOT NULL,
    total_seats INTEGER NOT NULL,
    available_seats INTEGER NOT NULL,
    price NUMERIC(10, 2) NOT NULL,
    organizer_id INTEGER NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT events_pkey PRIMARY KEY (id),

    CONSTRAINT fk_event_organizer
        FOREIGN KEY (organizer_id)
        REFERENCES public.users(id),

    CONSTRAINT check_total_seats
        CHECK (total_seats > 0),

    CONSTRAINT check_available_seats
        CHECK (
            available_seats >= 0
            AND available_seats <= total_seats
        ),

    CONSTRAINT check_event_price
        CHECK (price >= 0)
);


-- ============================================================
-- 3. BOOKINGS TABLE
-- ============================================================

CREATE TABLE public.bookings (
    id INTEGER GENERATED ALWAYS AS IDENTITY,
    event_id INTEGER NOT NULL,
    attendee_id INTEGER NOT NULL,
    tickets_booked INTEGER NOT NULL,
    total_price NUMERIC(10, 2) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'confirmed',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CONSTRAINT bookings_pkey PRIMARY KEY (id),

    CONSTRAINT fk_booking_event
        FOREIGN KEY (event_id)
        REFERENCES public.events(id),

    CONSTRAINT fk_booking_attendee
        FOREIGN KEY (attendee_id)
        REFERENCES public.users(id),

    CONSTRAINT check_tickets_booked
        CHECK (tickets_booked > 0),

    CONSTRAINT check_booking_total_price
        CHECK (total_price >= 0),

    CONSTRAINT check_booking_status
        CHECK (status IN ('confirmed', 'cancelled'))
);


-- ============================================================
-- 4. FUNCTION: UPDATE MODIFIED TIMESTAMP
-- ============================================================

CREATE OR REPLACE FUNCTION public.update_modified_timestamp()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $function$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$function$;


-- ============================================================
-- 5. FUNCTION: INITIALIZE EVENT SEATS
-- ============================================================

CREATE OR REPLACE FUNCTION public.initialize_event_seats()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $function$
BEGIN
    NEW.available_seats = NEW.total_seats;
    RETURN NEW;
END;
$function$;


-- ============================================================
-- 6. FUNCTION: HANDLE NEW BOOKING
-- ============================================================

CREATE OR REPLACE FUNCTION public.handle_new_booking()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $function$
DECLARE
    event_price NUMERIC(10, 2);
    seats_available INTEGER;
    event_organizer INTEGER;

BEGIN
    SELECT
        price,
        available_seats,
        organizer_id
    INTO
        event_price,
        seats_available,
        event_organizer
    FROM public.events
    WHERE id = NEW.event_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Event does not exist.';
    END IF;

    IF NEW.attendee_id = event_organizer THEN
        RAISE EXCEPTION
            'Organizer cannot book their own event.';
    END IF;

    NEW.total_price := NEW.tickets_booked * event_price;

    IF NEW.status = 'confirmed' THEN

        IF seats_available < NEW.tickets_booked THEN
            RAISE EXCEPTION 'Not enough available seats.';
        END IF;

        UPDATE public.events
        SET available_seats = available_seats - NEW.tickets_booked
        WHERE id = NEW.event_id;

    END IF;

    RETURN NEW;
END;
$function$;


-- ============================================================
-- 7. FUNCTION: HANDLE BOOKING CANCELLATION
-- ============================================================

CREATE OR REPLACE FUNCTION public.handle_booking_cancellation()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $function$
BEGIN

    IF OLD.status = 'confirmed'
       AND NEW.status = 'cancelled' THEN

        UPDATE public.events
        SET available_seats = available_seats + OLD.tickets_booked
        WHERE id = OLD.event_id;

    END IF;

    RETURN NEW;
END;
$function$;


-- ============================================================
-- 8. TRIGGERS: USERS
-- ============================================================

CREATE TRIGGER update_users_timestamp
BEFORE UPDATE ON public.users
FOR EACH ROW
EXECUTE FUNCTION public.update_modified_timestamp();


-- ============================================================
-- 9. TRIGGERS: EVENTS
-- ============================================================

CREATE TRIGGER set_initial_event_seats
BEFORE INSERT ON public.events
FOR EACH ROW
EXECUTE FUNCTION public.initialize_event_seats();


CREATE TRIGGER update_events_timestamp
BEFORE UPDATE ON public.events
FOR EACH ROW
EXECUTE FUNCTION public.update_modified_timestamp();


-- ============================================================
-- 10. TRIGGERS: BOOKINGS
-- ============================================================

CREATE TRIGGER before_booking_insert
BEFORE INSERT ON public.bookings
FOR EACH ROW
EXECUTE FUNCTION public.handle_new_booking();


CREATE TRIGGER after_booking_cancellation
AFTER UPDATE ON public.bookings
FOR EACH ROW
EXECUTE FUNCTION public.handle_booking_cancellation();


CREATE TRIGGER update_bookings_timestamp
BEFORE UPDATE ON public.bookings
FOR EACH ROW
EXECUTE FUNCTION public.update_modified_timestamp();


-- ============================================================
-- END OF EVENTHIVE DATABASE SCHEMA
-- ============================================================
