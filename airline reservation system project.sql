-- CREATE DATABASE
CREATE DATABASE AirlineReservation;
USE AirlineReservation;

-- SEE DATABASES
SHOW DATABASES;

/* TABLES 
1.Passengers
2.Airlines
3.Airports
4.Flights
5.Reservations
6.Tickets
7.Payments
*/
-- PASSENGER
CREATE TABLE Passengers (
    passenger_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    phone VARCHAR(20),
    passport_no VARCHAR(50)
);
SELECT * FROM Passengers;

-- AIRLINES
CREATE TABLE Airlines (
    airline_id INT PRIMARY KEY,
    airline_name VARCHAR(150)
);
SELECT * FROM Airlines;

-- AIRPORTS
CREATE TABLE Airports (
    airport_id INT PRIMARY KEY,
    airport_name VARCHAR(200),
    city VARCHAR(80),
    country VARCHAR(80)
);
SELECT * FROM Airports;

-- FLIGHTS
CREATE TABLE Flights (
    flight_id INT PRIMARY KEY,
    airline_id INT,
    source_airport_id INT,
    destination_airport_id INT,
    departure_time DATETIME,
    arrival_time DATETIME,
    seat_capacity INT,
    seats_booked INT DEFAULT 0,
    fare_base DECIMAL(10,2) DEFAULT 5000.00,
    status ENUM('Scheduled','Cancelled','Completed') DEFAULT 'Scheduled',
    FOREIGN KEY (airline_id) REFERENCES Airlines(airline_id),
    FOREIGN KEY (source_airport_id) REFERENCES Airports(airport_id),
    FOREIGN KEY (destination_airport_id) REFERENCES Airports(airport_id)
);

SELECT * FROM Flights;

-- RESERVATIONS
CREATE TABLE Reservations (
    reservation_id INT PRIMARY KEY,
    passenger_id INT,
    flight_id INT,
    reservation_date DATE,
    status ENUM('Booked','Cancelled','Completed') DEFAULT 'Booked',
    fare_paid DECIMAL(10,2) DEFAULT 0.00,
    FOREIGN KEY (passenger_id) REFERENCES Passengers(passenger_id),
    FOREIGN KEY (flight_id) REFERENCES Flights(flight_id)
);
SELECT * FROM Reservations;

-- TICKETS
CREATE TABLE Tickets (
    ticket_id INT PRIMARY KEY,
    reservation_id INT,
    seat_no VARCHAR(20),
    class ENUM('Economy','Business','First Class') DEFAULT 'Economy',
    price DECIMAL(10,2) DEFAULT 0.00,
    issued_date DATETIME,
    FOREIGN KEY (reservation_id) REFERENCES Reservations(reservation_id) ON DELETE CASCADE
);
SELECT * FROM Tickets;

-- PAYMENTS
CREATE TABLE Payments (
    payment_id INT PRIMARY KEY,
    reservation_id INT,
    amount DECIMAL(12,2),
    payment_date DATETIME,
    method VARCHAR(30),
    transaction_ref VARCHAR(120),
    FOREIGN KEY (reservation_id) REFERENCES Reservations(reservation_id) ON DELETE CASCADE
);

SELECT * FROM Payments;

-- 1. Display all passengers with their email and phone number.
SELECT first_name, last_name, email, phone 
FROM Passengers;
-- Insight: Basic SELECT query to list all registered passengers.

-- 2. Show all airlines operating in the system.
SELECT airline_id, airline_name 
FROM Airlines;
-- Insight: Retrieves the master list of airlines.

-- 3. List all airports located in India.
SELECT airport_name, city, country 
FROM Airports
WHERE country = 'India';
-- Insight: Demonstrates use of a WHERE condition.

-- 4. Show all scheduled flights with airline names and route.
SELECT f.flight_id, a.airline_name, s.airport_name AS Source, d.airport_name AS Destination, f.departure_time, f.arrival_time
FROM Flights f
JOIN Airlines a ON f.airline_id = a.airline_id
JOIN Airports s ON f.source_airport_id = s.airport_id
JOIN Airports d ON f.destination_airport_id = d.airport_id
WHERE f.status = 'Scheduled';
-- Insight: Uses JOINs to fetch full flight details from related tables.

-- 5. Find flights that are fully booked.
SELECT flight_id, seat_capacity, seats_booked
FROM Flights
WHERE seats_booked >= seat_capacity;
-- Insight: Shows use of comparison operators to find full flights.

-- 6. List all reservations made by a specific passenger.
SELECT r.reservation_id, r.reservation_date, r.status, f.flight_id
FROM Reservations r
JOIN Flights f ON r.flight_id = f.flight_id
WHERE r.passenger_id = 101;
-- Insight: Filters reservations using passenger ID.

-- 7. Count how many reservations are currently booked.
SELECT COUNT(*) AS Total_Booked
FROM Reservations
WHERE status = 'Booked';
-- Insight: Aggregation function COUNT() to get totals.

-- 8. Show total seats booked per airline.
SELECT a.airline_name, SUM(f.seats_booked) AS Total_Booked
FROM Flights f
JOIN Airlines a ON f.airline_id = a.airline_id
GROUP BY a.airline_name;
-- Insight: Demonstrates GROUP BY with SUM aggregation.

-- 9. Find total revenue earned by each airline.
SELECT a.airline_name, SUM(p.amount) AS Total_Revenue
FROM Payments p
JOIN Reservations r ON p.reservation_id = r.reservation_id
JOIN Flights f ON r.flight_id = f.flight_id
JOIN Airlines a ON f.airline_id = a.airline_id
GROUP BY a.airline_name;
-- Insight: Combines multiple joins and SUM to analyze revenue.

-- 10. List passengers who have completed their journeys.
SELECT DISTINCT p.first_name, p.last_name
FROM Passengers p
JOIN Reservations r ON p.passenger_id = r.passenger_id
WHERE r.status = 'Completed';
-- Insight: Uses DISTINCT to avoid duplicates in completed trips.

-- 11. Show the top 5 flights with the highest seats booked.
SELECT flight_id, seats_booked
FROM Flights
ORDER BY seats_booked DESC
LIMIT 5;
-- Insight: Demonstrates ORDER BY with LIMIT for ranking results.

-- 12. Display total number of tickets booked for each flight.
SELECT 
  f.flight_id,
  a.airline_name,
  COUNT(t.ticket_id) AS total_tickets
FROM Flights f
LEFT JOIN Reservations r ON f.flight_id = r.flight_id
LEFT JOIN Tickets t ON r.reservation_id = t.reservation_id
JOIN Airlines a ON f.airline_id = a.airline_id
GROUP BY f.flight_id, a.airline_name
ORDER BY total_tickets DESC;
-- Insight: Shows which flights have the most ticket bookings. Useful for analyzing popular routes and load factors.


-- 13. Find passengers who haven’t made any reservation.
SELECT p.passenger_id, p.first_name, p.last_name
FROM Passengers p
WHERE p.passenger_id NOT IN (SELECT passenger_id FROM Reservations);
-- Insight: Subquery example to detect inactive users.

-- 14. Show total tickets issued by class type.
SELECT class, COUNT(*) AS Tickets_Count
FROM Tickets
GROUP BY class;
-- Insight: Classifies ticket counts by category.

-- 15. Display payments made in the last 7 days.
SELECT * 
FROM Payments
WHERE payment_date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY);
-- Insight: Uses DATE functions to filter recent payments.

-- 16. Find average fare of all completed reservations.
SELECT AVG(fare_paid) AS Avg_Fare
FROM Reservations
WHERE status = 'Completed';
-- Insight: Uses AVG() to calculate mean fare.

-- 17. Show passengers and total amount they paid.
SELECT p.first_name, p.last_name, SUM(py.amount) AS Total_Paid
FROM Payments py
JOIN Reservations r ON py.reservation_id = r.reservation_id
JOIN Passengers p ON r.passenger_id = p.passenger_id
GROUP BY p.passenger_id;
-- Insight: Demonstrates JOINs + aggregation by passenger.

-- 18. Identify flights departing from 'Delhi' to 'Mumbai'.
SELECT f.flight_id, a.airline_name, f.departure_time, f.arrival_time
FROM Flights f
JOIN Airlines a ON f.airline_id = a.airline_id
JOIN Airports s ON f.source_airport_id = s.airport_id
JOIN Airports d ON f.destination_airport_id = d.airport_id
WHERE s.city = 'Delhi' AND d.city = 'Mumbai';
-- Insight: Realistic travel search query using JOINs + filters.

-- 19. Check total completed vs cancelled flights.
SELECT status, COUNT(*) AS Count
FROM Flights
GROUP BY status;
-- Insight: Compares number of flights by their operational status.

-- 20. Find highest-paying passenger in the system.
SELECT p.first_name, p.last_name, SUM(py.amount) AS Total_Spent
FROM Passengers p
JOIN Reservations r ON p.passenger_id = r.passenger_id
JOIN Payments py ON r.reservation_id = py.reservation_id
GROUP BY p.passenger_id
ORDER BY Total_Spent DESC
LIMIT 1;
-- Insight: Identifies top customer by total spend.












