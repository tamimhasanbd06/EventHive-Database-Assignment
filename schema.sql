
-- EventHive Database Schema
-- Batch 8 Assignment 3
-- PostgreSQL


-- 1. Users Table

CREATE TABLE public.users (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password TEXT NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'attendee'
        CHECK (role IN ('attendee', 'organizer')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


-- 2. Events Table

CREATE TABLE public.events (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    category VARCHAR(100) NOT NULL,
    date TIMESTAMPTZ NOT NULL,
    location VARCHAR(255) NOT NULL,
    total_seats INTEGER NOT NULL CHECK (total_seats > 0),
    available_seats INTEGER NOT NULL,
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    organizer_id INTEGER NOT NULL REFERENCES public.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

    CHECK (
        available_seats >= 0
        AND available_seats <= total_seats
    )
);


-- 3. Bookings Table

CREATE TABLE public.bookings (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    event_id INTEGER NOT NULL REFERENCES public.events(id),
    attendee_id INTEGER NOT NULL REFERENCES public.users(id),
    tickets_booked INTEGER NOT NULL CHECK (tickets_booked > 0),
    total_price NUMERIC(10,2) NOT NULL CHECK (total_price >= 0),
    status VARCHAR(20) NOT NULL DEFAULT 'confirmed'
        CHECK (status IN ('confirmed', 'cancelled')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


-- Update timestamp

CREATE OR REPLACE FUNCTION public.update_modified_timestamp()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$;


-- Set event seats

CREATE OR REPLACE FUNCTION public.initialize_event_seats()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.available_seats := NEW.total_seats;
    RETURN NEW;
END;
$$;


-- Check event organizer

CREATE OR REPLACE FUNCTION public.check_event_organizer()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    user_role VARCHAR(20);
BEGIN
    SELECT role
    INTO user_role
    FROM public.users
    WHERE id = NEW.organizer_id;

    IF user_role IS DISTINCT FROM 'organizer' THEN
        RAISE EXCEPTION 'Event owner must be an organizer.';
    END IF;

    RETURN NEW;
END;
$$;


-- Prevent organizer role change if they have events

CREATE OR REPLACE FUNCTION public.check_user_role_update()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.role = 'organizer'
       AND NEW.role = 'attendee'
       AND EXISTS (
           SELECT 1
           FROM public.events
           WHERE organizer_id = OLD.id
       ) THEN

        RAISE EXCEPTION
            'Cannot change role. This user has existing events.';

    END IF;

    RETURN NEW;
END;
$$;


-- Handle new booking

CREATE OR REPLACE FUNCTION public.handle_new_booking()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    event_price NUMERIC(10,2);
    seats_available INTEGER;
    event_organizer INTEGER;
BEGIN
    IF NEW.status <> 'confirmed' THEN
        RAISE EXCEPTION 'A new booking must be confirmed.';
    END IF;

    SELECT price, available_seats, organizer_id
    INTO event_price, seats_available, event_organizer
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

    IF seats_available < NEW.tickets_booked THEN
        RAISE EXCEPTION 'Not enough available seats.';
    END IF;

    NEW.total_price := NEW.tickets_booked * event_price;

    UPDATE public.events
    SET available_seats = available_seats - NEW.tickets_booked
    WHERE id = NEW.event_id;

    RETURN NEW;
END;
$$;


-- Check booking updates

CREATE OR REPLACE FUNCTION public.check_booking_update()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.event_id IS DISTINCT FROM OLD.event_id
       OR NEW.attendee_id IS DISTINCT FROM OLD.attendee_id
       OR NEW.tickets_booked IS DISTINCT FROM OLD.tickets_booked
       OR NEW.total_price IS DISTINCT FROM OLD.total_price THEN

        RAISE EXCEPTION
            'Booking details cannot be changed after creation.';
    END IF;

    IF OLD.status = 'cancelled'
       AND NEW.status = 'confirmed' THEN

        RAISE EXCEPTION
            'Cancelled booking cannot be confirmed again.';
    END IF;

    RETURN NEW;
END;
$$;


-- Restore seats after cancellation

CREATE OR REPLACE FUNCTION public.handle_booking_cancellation()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.status = 'confirmed'
       AND NEW.status = 'cancelled' THEN

        UPDATE public.events
        SET available_seats = available_seats + OLD.tickets_booked
        WHERE id = OLD.event_id;

    END IF;

    RETURN NEW;
END;
$$;


-- Users triggers

CREATE TRIGGER update_users_timestamp
BEFORE UPDATE ON public.users
FOR EACH ROW
EXECUTE FUNCTION public.update_modified_timestamp();


CREATE TRIGGER check_user_role
BEFORE UPDATE OF role ON public.users
FOR EACH ROW
EXECUTE FUNCTION public.check_user_role_update();


-- Events triggers

CREATE TRIGGER set_initial_event_seats
BEFORE INSERT ON public.events
FOR EACH ROW
EXECUTE FUNCTION public.initialize_event_seats();


CREATE TRIGGER check_event_organizer
BEFORE INSERT OR UPDATE OF organizer_id ON public.events
FOR EACH ROW
EXECUTE FUNCTION public.check_event_organizer();


CREATE TRIGGER update_events_timestamp
BEFORE UPDATE ON public.events
FOR EACH ROW
EXECUTE FUNCTION public.update_modified_timestamp();


-- Bookings triggers

CREATE TRIGGER before_booking_insert
BEFORE INSERT ON public.bookings
FOR EACH ROW
EXECUTE FUNCTION public.handle_new_booking();


CREATE TRIGGER check_booking_update
BEFORE UPDATE ON public.bookings
FOR EACH ROW
EXECUTE FUNCTION public.check_booking_update();


CREATE TRIGGER after_booking_cancellation
AFTER UPDATE ON public.bookings
FOR EACH ROW
EXECUTE FUNCTION public.handle_booking_cancellation();


CREATE TRIGGER update_bookings_timestamp
BEFORE UPDATE ON public.bookings
FOR EACH ROW
EXECUTE FUNCTION public.update_modified_timestamp();
