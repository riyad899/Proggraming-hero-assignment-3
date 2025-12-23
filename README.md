# Vehicle Rental Management System - Database Documentation

## Overview
This database system manages a vehicle rental service with support for users, vehicles, and bookings. It handles the complete rental workflow from vehicle availability to booking management.

---

## Database Schema

### 1. Users Table
Stores information about system users (both customers and admins).

**Columns:**
- `user_id` (INT, PRIMARY KEY, AUTO_INCREMENT): Unique identifier for each user
- `name` (VARCHAR(100), NOT NULL): User's full name
- `email` (VARCHAR(100), NOT NULL, UNIQUE): User's email address (must be unique)
- `password` (VARCHAR(255), NOT NULL): Hashed password for authentication
- `phone` (VARCHAR(15), NOT NULL): Contact phone number
- `role` (ENUM: 'Admin', 'Customer', NOT NULL): User role in the system
- `created_at` (TIMESTAMP, DEFAULT CURRENT_TIMESTAMP): Account creation timestamp

**Business Rules:**
- Each email must be unique (no duplicate accounts)
- Role determines access level (Admin vs Customer)

---

### 2. Vehicles Table
Stores information about available rental vehicles.

**Columns:**
- `vehicle_id` (INT, PRIMARY KEY, AUTO_INCREMENT): Unique identifier for each vehicle
- `name` (VARCHAR(100), NOT NULL): Vehicle name/model name
- `type` (ENUM: 'car', 'bike', 'truck', NOT NULL): Type of vehicle
- `model` (VARCHAR(50), NOT NULL): Model year
- `registration_number` (VARCHAR(20), NOT NULL, UNIQUE): Vehicle registration (must be unique)
- `rental_price` (DECIMAL(10, 2), NOT NULL): Daily rental price
- `status` (ENUM: 'available', 'rented', 'maintenance', DEFAULT 'available'): Current vehicle status
- `created_at` (TIMESTAMP, DEFAULT CURRENT_TIMESTAMP): Record creation timestamp

**Business Rules:**
- Registration number must be unique
- Status determines if vehicle can be booked
- Price is stored per day

---

### 3. Bookings Table
Stores rental booking information linking users to vehicles.

**Columns:**
- `booking_id` (INT, PRIMARY KEY, AUTO_INCREMENT): Unique identifier for each booking
- `user_id` (INT, NOT NULL, FOREIGN KEY → Users): Reference to the customer
- `vehicle_id` (INT, NOT NULL, FOREIGN KEY → Vehicles): Reference to the booked vehicle
- `start_date` (DATE, NOT NULL): Rental start date
- `end_date` (DATE, NOT NULL): Rental end date
- `status` (ENUM: 'pending', 'confirmed', 'completed', 'cancelled', DEFAULT 'pending'): Booking status
- `total_cost` (DECIMAL(10, 2), NOT NULL): Total cost of the rental
- `created_at` (TIMESTAMP, DEFAULT CURRENT_TIMESTAMP): Booking creation timestamp

**Business Rules:**
- Links users to vehicles for a specific time period
- Status tracks booking lifecycle
- Foreign keys ensure data integrity (cascade on delete)

---

## SQL Queries Explained

### Query 1: JOIN - Retrieve Booking Details with Customer and Vehicle Names

```sql
SELECT 
    b.booking_id,
    u.name AS customer_name,
    v.name AS vehicle_name,
    b.start_date,
    b.end_date,
    b.status
FROM 
    Bookings b
INNER JOIN 
    Users u ON b.user_id = u.user_id
INNER JOIN 
    Vehicles v ON b.vehicle_id = v.vehicle_id
ORDER BY 
    b.booking_id;
```

**Purpose:** Display complete booking information with readable customer and vehicle names instead of just IDs.

**How it works:**
1. Starts with the `Bookings` table as the main table
2. Uses `INNER JOIN` to connect to `Users` table via `user_id` to get customer name
3. Uses another `INNER JOIN` to connect to `Vehicles` table via `vehicle_id` to get vehicle name
4. Orders results by booking ID for easier reading

**Use Case:** Admin dashboard showing all bookings with full details; Customer viewing their rental history.

**Expected Result:** 4 rows showing all bookings with customer names (Alice, Charlie) and vehicle names (Honda Civic, Toyota Corolla).

---

### Query 2: EXISTS - Find Vehicles That Have Never Been Booked

```sql
SELECT 
    v.vehicle_id,
    v.name,
    v.type,
    v.model,
    v.registration_number,
    v.rental_price,
    v.status
FROM 
    Vehicles v
WHERE 
    NOT EXISTS (
        SELECT 1 
        FROM Bookings b 
        WHERE b.vehicle_id = v.vehicle_id
    )
ORDER BY 
    v.vehicle_id;
```

**Purpose:** Identify vehicles that have no booking history.

**How it works:**
1. Selects all vehicle information from `Vehicles` table
2. Uses `NOT EXISTS` subquery to check if there are any bookings for each vehicle
3. The subquery returns true if a booking exists for that vehicle
4. `NOT EXISTS` inverts this, so only vehicles with NO bookings are returned

**Why use EXISTS instead of LEFT JOIN:**
- More efficient for checking existence
- Clearer intent in the query
- Better performance on large datasets

**Use Case:** Marketing team identifying unpopular vehicles; Inventory management to find unused assets.

**Expected Result:** 2 vehicles (Yamaha R15 and Ford F-150) that have never been booked.

---

### Query 3: WHERE - Retrieve Available Vehicles of a Specific Type

```sql
SELECT 
    vehicle_id,
    name,
    type,
    model,
    registration_number,
    rental_price,
    status
FROM 
    Vehicles
WHERE 
    status = 'available' 
    AND type = 'car'
ORDER BY 
    vehicle_id;
```

**Purpose:** Filter vehicles based on availability status and vehicle type.

**How it works:**
1. Selects from `Vehicles` table
2. Applies two conditions using `WHERE` clause:
   - `status = 'available'`: Only vehicles currently available for rent
   - `AND type = 'car'`: Only car-type vehicles
3. Both conditions must be true (AND logic)

**Flexibility:** The vehicle type can be changed to 'bike' or 'truck' as needed.

**Use Case:** Customer browsing available cars for rent; Filtering search results on booking website.

**Expected Result:** 1 vehicle (Toyota Corolla) which is an available car.

---

### Query 4: GROUP BY and HAVING - Find Popular Vehicles with Multiple Bookings

```sql
SELECT 
    v.name AS vehicle_name,
    COUNT(b.booking_id) AS total_bookings
FROM 
    Vehicles v
INNER JOIN 
    Bookings b ON v.vehicle_id = b.vehicle_id
GROUP BY 
    v.vehicle_id, v.name
HAVING 
    COUNT(b.booking_id) > 2
ORDER BY 
    total_bookings DESC;
```

**Purpose:** Identify highly demanded vehicles that have been booked more than 2 times.

**How it works:**
1. Joins `Vehicles` and `Bookings` tables to connect vehicles with their bookings
2. `GROUP BY` groups all bookings by vehicle (using vehicle_id and name)
3. `COUNT(b.booking_id)` counts total bookings for each vehicle
4. `HAVING` filters groups to only show vehicles with more than 2 bookings
   - Note: `HAVING` is used instead of `WHERE` because we're filtering aggregated results
5. Orders by total bookings in descending order (most popular first)

**Difference between WHERE and HAVING:**
- `WHERE` filters rows before grouping
- `HAVING` filters groups after aggregation

**Use Case:** Business analytics to identify most popular vehicles; Inventory decisions for purchasing more of popular models; Pricing strategy adjustments.

**Expected Result:** 1 vehicle (Honda Civic) with 3 total bookings.

---

## Sample Data Overview

### Users
- **Alice** (Customer): Active user with multiple bookings
- **Bob** (Admin): System administrator
- **Charlie** (Customer): Customer with one booking

### Vehicles
- **Toyota Corolla** (Car): Available, $50/day
- **Honda Civic** (Car): Currently rented, $60/day - Most popular vehicle
- **Yamaha R15** (Bike): Available, $30/day - Never booked
- **Ford F-150** (Truck): Under maintenance, $100/day - Never booked

### Bookings
- Total: 4 bookings
- Alice has 3 bookings (2 completed, 1 pending)
- Charlie has 1 confirmed booking
- Honda Civic is the most frequently booked vehicle

---

## Additional Useful Queries

The `queries.sql` file also includes bonus queries for:

1. **Get all bookings for a specific user**: Filter bookings by user ID
2. **Calculate total revenue**: Sum of all completed bookings
3. **Find customers with most bookings**: Rank customers by booking frequency
4. **Get currently rented vehicles**: Show active rentals with customer details

---

## How to Use This Database

### Step 1: Create the Database
```sql
CREATE DATABASE vehicle_rental_system;
USE vehicle_rental_system;
```

### Step 2: Run the Schema Creation
Execute the CREATE TABLE statements from `queries.sql` to create all three tables.

### Step 3: Insert Sample Data
Run the INSERT statements to populate the tables with test data.

### Step 4: Test the Queries
Execute each query to verify the expected outputs match the sample results.

---

## Key Database Concepts Used

### 1. **Primary Keys**
- Unique identifiers for each record
- Auto-increment for easy ID generation

### 2. **Foreign Keys**
- Establish relationships between tables
- Ensure referential integrity
- CASCADE on delete maintains data consistency

### 3. **UNIQUE Constraints**
- Email addresses (prevent duplicate accounts)
- Registration numbers (one per vehicle)

### 4. **ENUM Types**
- Restrict values to predefined options
- Used for role, status, and vehicle type

### 5. **JOINs**
- Combine related data from multiple tables
- INNER JOIN returns only matching records

### 6. **Subqueries (EXISTS)**
- Nested queries for existence checks
- Efficient for filtering based on related data

### 7. **Aggregation (GROUP BY, HAVING)**
- Summarize data by groups
- Filter aggregated results

---

## Business Logic Summary

✅ **User Management**: Unique emails, role-based access (Admin/Customer)

✅ **Vehicle Inventory**: Unique registration numbers, status tracking, pricing

✅ **Booking System**: Links users to vehicles, date ranges, status workflow, cost calculation

✅ **Data Integrity**: Foreign keys ensure valid references, cascade deletes prevent orphaned records

✅ **Query Capabilities**: 
- View detailed booking information
- Find unused inventory
- Filter available vehicles
- Analyze popular vehicles

---

## Future Enhancements

Potential improvements for this system:
- Payment tracking table
- Reviews and ratings for vehicles
- Booking history reports
- Automated pricing based on demand
- Email notifications for booking confirmations
- Late return penalties calculation
- Discount codes and promotional offers

---

## Contact & Support

For questions about this database design or SQL queries, refer to the comments in `queries.sql` or consult SQL documentation for your specific database system (MySQL, PostgreSQL, etc.).

**Note:** This is a learning project demonstrating database design principles and SQL query techniques for a vehicle rental management system.
