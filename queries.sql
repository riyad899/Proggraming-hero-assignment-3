CREATE TABLE Users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(15) NOT NULL,
    role ENUM('Admin', 'Customer') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Vehicles (
    vehicle_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    type ENUM('car', 'bike', 'truck') NOT NULL,
    model VARCHAR(50) NOT NULL,
    registration_number VARCHAR(20) NOT NULL UNIQUE,
    rental_price DECIMAL(10, 2) NOT NULL,
    status ENUM('available', 'rented', 'maintenance') NOT NULL DEFAULT 'available',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    vehicle_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status ENUM('pending', 'confirmed', 'completed', 'cancelled') NOT NULL DEFAULT 'pending',
    total_cost DECIMAL(10, 2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (vehicle_id) REFERENCES Vehicles(vehicle_id) ON DELETE CASCADE
);

INSERT INTO Users (user_id, name, email, password, phone, role) VALUES
(1, 'Alice', 'alice@example.com', 'hashed_password_1', '1234567890', 'Customer'),
(2, 'Bob', 'bob@example.com', 'hashed_password_2', '0987654321', 'Admin'),
(3, 'Charlie', 'charlie@example.com', 'hashed_password_3', '1122334455', 'Customer');

INSERT INTO Vehicles (vehicle_id, name, type, model, registration_number, rental_price, status) VALUES
(1, 'Toyota Corolla', 'car', '2022', 'ABC-123', 50.00, 'available'),
(2, 'Honda Civic', 'car', '2021', 'DEF-456', 60.00, 'rented'),
(3, 'Yamaha R15', 'bike', '2023', 'GHI-789', 30.00, 'available'),
(4, 'Ford F-150', 'truck', '2020', 'JKL-012', 100.00, 'maintenance');

INSERT INTO Bookings (booking_id, user_id, vehicle_id, start_date, end_date, status, total_cost) VALUES
(1, 1, 2, '2023-10-01', '2023-10-05', 'completed', 240.00),
(2, 1, 2, '2023-11-01', '2023-11-03', 'completed', 120.00),
(3, 3, 2, '2023-12-01', '2023-12-02', 'confirmed', 60.00),
(4, 1, 1, '2023-12-10', '2023-12-12', 'pending', 100.00);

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

SELECT 
    b.booking_id,
    v.name AS vehicle_name,
    b.start_date,
    b.end_date,
    b.total_cost,
    b.status
FROM 
    Bookings b
INNER JOIN 
    Vehicles v ON b.vehicle_id = v.vehicle_id
WHERE 
    b.user_id = 1
ORDER BY 
    b.start_date DESC;

SELECT 
    SUM(total_cost) AS total_revenue
FROM 
    Bookings
WHERE 
    status = 'completed';

SELECT 
    u.name,
    u.email,
    COUNT(b.booking_id) AS total_bookings
FROM 
    Users u
INNER JOIN 
    Bookings b ON u.user_id = b.user_id
GROUP BY 
    u.user_id, u.name, u.email
ORDER BY 
    total_bookings DESC;

SELECT 
    v.name AS vehicle_name,
    v.registration_number,
    u.name AS customer_name,
    b.start_date,
    b.end_date
FROM 
    Vehicles v
INNER JOIN 
    Bookings b ON v.vehicle_id = b.vehicle_id
INNER JOIN 
    Users u ON b.user_id = u.user_id
WHERE 
    v.status = 'rented' 
    AND b.status IN ('confirmed', 'pending')
    AND CURDATE() BETWEEN b.start_date AND b.end_date;
