# EventHive — Event & Ticket Booking Database

A PostgreSQL-based relational database project for managing events, attendees, organizers, and ticket bookings.

This project demonstrates database design, entity relationships, primary keys, foreign keys, constraints, triggers, business logic, and SQL reporting queries.

---

## 📌 Project Overview

**EventHive** is an event and ticket booking database system designed to manage event information, user accounts, and ticket reservations efficiently.

The database supports two types of users:

- **Attendee:** Can book tickets for available events.
- **Organizer:** Can create and manage events but cannot book their own events.

The system automatically manages available seats, calculates booking prices, maintains booking history, and tracks confirmed booking revenue.

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| PostgreSQL | Relational Database Management System |
| SQL | Database queries and operations |
| PL/pgSQL | Database functions and triggers |
| Beekeeper Studio | Database management and query execution |
| diagrams.net | Entity Relationship Diagram (ERD) |

---

## 🗄️ Database Structure

The project consists of three main tables.

### 1. Users

Stores information about attendees and organizers.

| Column | Description |
|---|---|
| `id` | Primary Key |
| `name` | User's full name |
| `email` | Unique email address |
| `password` | Password hash |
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

---

## 🔗 Entity Relationships

The database uses the following relationships:

- **Users → Events:** One-to-Many (1:N). One organizer can organize multiple events.
- **Users → Bookings:** One-to-Many (1:N). One user can make multiple bookings.
- **Events → Bookings:** One-to-Many (1:N). One event can receive multiple bookings.
- **Users ↔ Events:** Many-to-Many (M:N) through the `bookings` table.

### ER Diagram

The ERD illustrates the database tables, attributes, primary keys, foreign keys, and relationships.

**ERD Document:** [View EventHive Entity Relationship Diagram](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=modern&highlight=0000ff&edit=_blank&layers=1&nav=1&dark=auto#R7Z1Zc+K6Esc/DVXnPEzKC2Z5ZDGZ3CRkLlnmzHmhFFsBzxiba5ss8+mv5AXbYYnIsLSgU6lULAvZSP3rlv80UkXvTF6fHJdWdLOitCqawn/1ju2QUUAm7MAjE3ayW9G0b2REv6jsH1bq2EmZNw2u7gb13lvj5+/vl8EX83/fDV6j2FrW5uT1PCDT8bVvU5eV2K9JE0ZNqyWN2m9JiV5TqknJKMgupOYFt87v9I5UJS2dOTYNSxUj33cjZ1outHzPo1ZUKiNB4L+Uqz35bvmqU/bOFwpuLeIuln537GiclDYMJS//Sp3ROLuyqqRnJiSrnBaEY2L7L4WixY7MujPw/Wjl6bzPO9R1CwOWXqei9TZ/7fxtBtSL/ry56+jLz6nxcF59vb00qsa/N+H3uX0Vr5EWhdFb1t+BP/NsypthDbdfxk5Eb6fE4mdfmImxsnE0cdmRyv4No8D/RTu+6wfxq/Vmt93oafMz2Yjxuk++F6XmperpceGValvtaVVe7rhuodw0e9Ue64F2cqfPxJ2ld5oW0CCir4V3s76vCsBQf0Kj4I0djwsG1Ei7/SU3NrWWlqWXqVXT45QptZkek9TWR/OmRQeQ1UnHcDtDreFQyz/U9yENbh5/cq+qKS55pG6xNyY0mBDH7pKIpMV11nHM3euvJO7DpKHa/2bcl7VtXm9+VNFbpbMVo+PRoJtGJnZQvJX7W3Nwy/+td9jvly9+fCXFfDD7d3F50pjRydvzgxHxmAWEpVLBhts3N5cX/fMVTU/Irw+azW9sk3YDalHneVnTK+964crF34v+nXluDhJSNeXb5fsLnpt9c9C6M9nYKa2r760fvNEW/3PRZW/g4u7H2ndZ/H1oDTpfW4NhHPySacW7i/Vv7lhR//7qavNGeaxVKDM27nbuF97HJ5q+M/+5i91TGL74gb3Fm40PAt9d1wGa0jV7rfsrXkCiiDInSBNiOl/NzmWxVFOYc+J/EnMOxN/hxbV5e9e6/nb3LzuyAkoiag9JJHhb/Zvvf/39yYvNpvbWL1bvLiOhABo4FLQYhciJ1prChgbLZsJW4Ewjx/e2CVh8qxYbtJEfB6k/vtuSPXBr2CZhBnsKUVyf3e92uiG3jsiPiDsMGSvhmnZLpLIaoygpUj5xRfLMvBp5dOknr8oDbzx6q+N1W1oek0+MULdT+BVGhh483qB7y+rkd1hQKbja9+m5WvGZ22HjAIySU+kL3hyuEfhJf8H#%7B%22pageId%22%3A%22nprLTR7Fy8jzWKr-EqW5%22%7D)

---

## ⚙️ Database Constraints & Business Rules

The database implements several constraints to maintain data integrity.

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

PostgreSQL functions and triggers automate important operations.

### 1. Automatic Timestamp Updates

Automatically updates the `updated_at` field whenever a record is modified in the users, events, or bookings table.

### 2. Event Seat Initialization

Automatically sets `available_seats` equal to `total_seats` when a new event is created.

### 3. Booking Management

When a booking is created:

- Checks whether the event exists.
- Prevents organizers from booking their own events.
- Calculates the total booking price automatically.
- Checks available seat capacity.
- Decreases available seats for confirmed bookings.

### 4. Booking Cancellation

When a confirmed booking is cancelled:

- Updates the booking status.
- Restores the previously booked seats.
- Preserves the booking record for historical tracking.

---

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

Finds events that have no booking records using `NOT EXISTS`.

Cancelled bookings are also considered booking history.

### Query 03 — Upcoming Tech Events

Retrieves upcoming Tech events with available seats, starting from the specified date and time.

### Query 04 — Event Booking Analytics

Calculates confirmed booking counts, total tickets sold, and revenue for events with more than two confirmed bookings.

Cancelled bookings are excluded from confirmed booking statistics and revenue calculations.

---

## 📁 Project Structure

```text
EventHive-Database-Assignment/
│
├── README.md
├── schema.sql
├── queries.sql
├── sample_data.sql
│
└── ERD/
    ├── EventHive_ERD.drawio
    └── EventHive_ERD.png
```

---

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

Execute:

```text
sample_data.sql
```

This will insert sample users, events, and bookings.

### Step 5 — Run Reporting Queries

Execute the four reporting queries from:

```text
queries.sql
```

---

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

---

## 📸 Project Screenshots

Screenshots demonstrating the database structure, ER diagram, trigger operations, and SQL query results.

- **ER Diagram:** `ERD/EventHive_ERD.png`
- **Database Tables:** Database structure screenshots.
- **Trigger Testing:** Trigger operation screenshots.
- **SQL Query Results:** Reporting query screenshots.

---

## 🎤 Viva / Technical Interview Videos

The following four videos explain important database concepts and SQL operations related to this project.

All videos are available through YouTube Unlisted links.

### Video 01 — Primary Key

**Topic:** Primary Key and its properties in PostgreSQL.

[▶ Watch Primary Key Explained in Bangla](https://www.youtube.com/watch?v=ED2qGZUkxwA)

### Video 02 — Foreign Key

**Topic:** Foreign Key and Referential Integrity.

[▶ Watch Foreign Key Explained in Bangla](https://www.youtube.com/watch?v=sTnfh_xg-YE)

### Video 03 — INNER JOIN vs LEFT JOIN

**Topic:** Understanding SQL Joins with PostgreSQL examples.

[▶ Watch INNER JOIN vs LEFT JOIN Explained in Bangla](https://www.youtube.com/watch?v=U_wGpC1w9vQ)

### Video 04 — WHERE vs HAVING

**Topic:** Understanding the difference between WHERE and HAVING in SQL.

[▶ Watch WHERE vs HAVING Explained in Bangla](https://www.youtube.com/watch?v=p6LZadfw7yc)

---

## 👨‍💻 Author

**Tamim Hasan**

Web Developer | Database & Software Engineering Enthusiast

**GitHub Profile:** [github.com/tamimhasanbd06](https://github.com/tamimhasanbd06)

---

## 📄 License

This project was developed for educational and academic assignment purposes.

---

**Project:** EventHive — Event & Ticket Booking Database

**Database:** PostgreSQL

**Status:** Database Design, Implementation, Trigger Testing, SQL Reporting, and Viva Videos Completed.