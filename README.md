# EventHive — Event & Ticket Booking Database

A PostgreSQL-based relational database project for managing events, attendees, organizers, and ticket bookings. This project demonstrates database design, entity relationships, constraints, triggers, business logic, and SQL reporting queries.

---

## 📌 Project Overview

**EventHive** is an event and ticket booking database system designed to manage event information, user accounts, and ticket reservations efficiently.

The database supports two types of users:

- **Attendee:** Can book tickets for available events.
- **Organizer:** Can create and manage events but cannot book their own events.

The system maintains booking history, automatically manages available seats, calculates booking prices, and tracks confirmed booking revenue.

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| PostgreSQL | Relational Database Management System |
| SQL | Database queries and operations |
| PL/pgSQL | Database functions and triggers |
| Beekeeper Studio | Database management and query execution |
| diagrams.net | Entity Relationship Diagram (ERD) |

## 🗄️ Database Structure

The database consists of three main tables:

### 1. Users

Stores information about attendees and organizers.

| Column | Description |
|---|---|
| `id` | Primary Key |
| `name` | User's full name |
| `email` | Unique email address |
| `password` | Hashed password |
| `role` | `attendee` or `organizer` |
| `created_at` | Account creation timestamp |
| `updated_at` | Last modification timestamp |

### 2. Events

Stores event information and seat availability.

| Column | Description |
|---|---|
| `id` | Primary Key |
| `title` | Event title |
| `description` | Event description |
| `category` | Event category |
| `date` | Event date and time |
| `location` | Event location |
| `total_seats` | Total event capacity |
| `available_seats` | Remaining available seats |
| `price` | Price per ticket |
| `organizer_id` | Foreign Key referencing `users.id` |
| `created_at` | Creation timestamp |
| `updated_at` | Last modification timestamp |

### 3. Bookings

Stores ticket booking information and booking history.

| Column | Description |
|---|---|
| `id` | Primary Key |
| `event_id` | Foreign Key referencing `events.id` |
| `attendee_id` | Foreign Key referencing `users.id` |
| `tickets_booked` | Number of tickets booked |
| `total_price` | Total booking price |
| `status` | `confirmed` or `cancelled` |
| `created_at` | Booking creation timestamp |
| `updated_at` | Last modification timestamp |

## 🔗 Entity Relationships

The database uses the following relationships:

- **Users → Events:** One-to-Many (1:N). One organizer can organize multiple events.
- **Users → Bookings:** One-to-Many (1:N). One user can make multiple bookings.
- **Events → Bookings:** One-to-Many (1:N). One event can receive multiple bookings.
- **Users ↔ Events:** Many-to-Many (M:N) through the `bookings` table.

### ER Diagram

The complete Entity Relationship Diagram illustrates the database tables, attributes, primary keys, foreign keys, and relationships.

**ERD Link:** [View EventHive ER Diagram](ADD_YOUR_PUBLIC_ERD_LINK_HERE)

## ⚙️ Database Constraints & Business Rules

The database implements several constraints and business rules to maintain data integrity.

- Every table has a Primary Key named `id`.
- Email addresses must be unique.
- User roles are restricted to `attendee` and `organizer`.
- Every event must have a valid organizer.
- Event capacity must be greater than zero.
- Available seats cannot be negative or exceed total seats.
- Event prices cannot be negative.
- Every booking must reference an existing event and user.
- At least one ticket must be booked.
- Booking status must be either `confirmed` or `cancelled`.
- An organizer cannot book their own event.
- A booking cannot exceed the available seat capacity.

## ⚡ Database Triggers & Automated Business Logic

PostgreSQL triggers and PL/pgSQL functions automate important operations.

### 1. Automatic Timestamp Updates

Automatically updates the `updated_at` field whenever a record is modified in the `users`, `events`, or `bookings` table.

### 2. Event Seat Initialization

Automatically sets `available_seats` equal to `total_seats` when a new event is created.

### 3. Booking Management

When a booking is created:

- Validates that the event exists.
- Prevents organizers from booking their own events.
- Calculates the total booking price automatically.
- Checks available seat capacity.
- Decreases available seats for confirmed bookings.

### 4. Booking Cancellation

When a confirmed booking is cancelled:

- Updates the booking status to `cancelled`.
- Restores the previously booked seats.
- Preserves the booking record for historical tracking.

## 📊 SQL Reporting Queries

The project includes four SQL reporting queries.

| Query | Description | SQL Concepts |
|---|---|---|
| 01 | Booking History | INNER JOIN, ORDER BY |
| 02 | Events Without Bookings | NOT EXISTS, ORDER BY |
| 03 | Upcoming Tech Events | WHERE, AND, ORDER BY |
| 04 | Event Booking Analytics | JOIN, COUNT, SUM, GROUP BY, HAVING |

### Query 01 — Booking History

Retrieves booking history with attendee information and event details, including cancelled bookings.

### Query 02 — Events Without Bookings

Finds events that have no booking records using `NOT EXISTS`. Cancelled bookings are still considered booking history.

### Query 03 — Upcoming Tech Events

Retrieves upcoming Tech events with available seats, starting from the specified date and time.

### Query 04 — Event Booking Analytics

Calculates confirmed booking counts, total tickets sold, and revenue for events with more than two confirmed bookings.

Cancelled bookings are excluded from confirmed booking statistics and revenue calculations.

## 📁 Project Structure

```text
EventHive-Database-Assignment/
│
├── README.md
├── schema.sql
├── queries.sql
│
└── ERD/
    ├── EventHive_ERD.drawio
    └── EventHive_ERD.png
```

## 🚀 How to Run the Project

### Prerequisites

- PostgreSQL installed and running.
- Beekeeper Studio or another PostgreSQL client.

### Step 1 — Create the Database

```sql
CREATE DATABASE eventhive;
```

### Step 2 — Connect to the Database

Connect your PostgreSQL client to the `eventhive` database.

### Step 3 — Create Tables and Triggers

Execute the SQL statements from:

```text
schema.sql
```

### Step 4 — Insert Sample Data

Execute the sample data SQL statements to populate the database with users, events, and bookings.

### Step 5 — Run Reporting Queries

Execute the four reporting queries from:

```text
queries.sql
```

## 🧪 Testing & Verification

The database business logic was tested through practical SQL operations.

| Test Case | Expected Behavior |
|---|---|
| Create a new event | Available seats initialize to total seats |
| Create a confirmed booking | Available seats decrease |
| Calculate booking price | Total price is calculated automatically |
| Book more tickets than available | Booking is rejected |
| Organizer books own event | Booking is rejected |
| Cancel a confirmed booking | Available seats are restored |
| Preserve cancelled booking | Booking history remains available |
| Update a record | `updated_at` is refreshed |

## 📸 Project Screenshots

Screenshots demonstrating the database structure, ER diagram, trigger operations, and SQL query results will be included here.

- **ER Diagram:** `ERD/EventHive_ERD.png`
- **Database Tables:** Add screenshot here.
- **Trigger Testing:** Add screenshot here.
- **SQL Query Results:** Add screenshots here.

## 🎤 Viva / Technical Interview Video

**Video Link:** Pending — will be added after recording.

## 👨‍💻 Author

**Tamim Hasan**

Web Developer | Database & Software Engineering Enthusiast

**GitHub:** [Your GitHub Profile](ADD_YOUR_GITHUB_PROFILE_LINK_HERE)

---

## 📄 License

This project was developed for educational and academic assignment purposes.

---

**Project:** EventHive — Event & Ticket Booking Database  
**Database:** PostgreSQL  
**Status:** Database Design, Implementation, Trigger Testing, and SQL Reporting Completed.
