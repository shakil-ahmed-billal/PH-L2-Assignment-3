-- create all table in the database


-- 1. create table users
create table users (
    user_id serial primary key,
    name varchar(100) not null,
    email varchar(100) unique not null,
    phone varchar(20),
    role varchar(20) not null
        check (role in ('Admin', 'Customer'))
);

-- 2. create table vehicles
create table vehicles (
    vehicle_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    type VARCHAR(20) NOT NULL
        CHECK (type IN ('car', 'bike', 'truck')),
    model INT,
    registration_number VARCHAR(50) UNIQUE NOT NULL,
    rental_price DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('available', 'rented', 'maintenance'))
);

-- 3. create table bookings
create table bookings (
   booking_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL,
    vehicle_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('pending', 'confirmed', 'completed', 'cancelled')),
    total_cost DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_user
        FOREIGN KEY (user_id) REFERENCES users(user_id),

    CONSTRAINT fk_vehicle
        FOREIGN KEY (vehicle_id) REFERENCES vehicles(vehicle_id)
);




-- insert data into the table

INSERT INTO users (user_id, name, email, phone, role) VALUES
(1, 'Alice', 'alice@example.com', '1234567890', 'Customer'),
(2, 'Bob', 'bob@example.com', '0987654321', 'Admin'),
(3, 'Charlie', 'charlie@example.com', '1122334455', 'Customer');


INSERT INTO vehicles (vehicle_id, name, type, model, registration_number, rental_price, status) VALUES
(1, 'Toyota Corolla', 'car', 2022, 'ABC-123', 50, 'available'),
(2, 'Honda Civic', 'car', 2021, 'DEF-456', 60, 'rented'),
(3, 'Yamaha R15', 'bike', 2023, 'GHI-789', 30, 'available'),
(4, 'Ford F-150', 'truck', 2020, 'JKL-012', 100, 'maintenance');

INSERT INTO bookings (booking_id, user_id, vehicle_id, start_date, end_date, status, total_cost) VALUES
(1, 1, 2, '2023-10-01', '2023-10-05', 'completed', 240),
(2, 1, 2, '2023-11-01', '2023-11-03', 'completed', 120),
(3, 3, 2, '2023-12-01', '2023-12-02', 'confirmed', 60),
(4, 1, 1, '2023-12-10', '2023-12-12', 'pending', 100);




-- Requirement: Find all available vehicles for a specific date range.
-- Requirement: Retrieve booking information along with Customer name and Vehicle name.
SELECT
  b.booking_id,
  u.name AS customer_name,
  v.name AS vehicle_name,
  b.start_date,
  b.end_date,
  b.status
FROM
  bookings b
  INNER JOIN users u ON b.user_id = u.user_id
  INNER JOIN vehicles v ON b.vehicle_id = v.vehicle_id
ORDER BY
  b.booking_id;


-- Requirement: Find all vehicles that have never been booked.
select
  *
from
  vehicles v
where
  not exists (
    select
      1
    from
      bookings b
    where
      b.vehicle_id = v.vehicle_id
  )

  
-- Requirement: Retrieve all available vehicles of a specific type (e.g. cars).
select
  *
from
  vehicles
where
  type = 'car'
  and status = 'available';


-- Requirement: Find the total number of bookings for each vehicle and display only those vehicles that have more than 2 bookings.
select
  v.name as vehicle_name,
  count(b.booking_id) as total_booking
from
  bookings b
  join vehicles v on b.vehicle_id = v.vehicle_id
group by
  v.name
having
  count(b.booking_id) > 2;