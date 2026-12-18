-- Case Study 2: Property Rental and Maintenance Management
-- Database: MySQL 8.0+
-- ---------- DDL Command ----------

CREATE DATABASE IF NOT EXISTS real_estate_rentals;
USE real_estate_rentals;

CREATE TABLE landlords (
    landlord_id INT PRIMARY KEY,
    landlord_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15),
    email VARCHAR(100) UNIQUE
);

CREATE TABLE tenants (
    tenant_id INT PRIMARY KEY,
    tenant_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15),
    email VARCHAR(100) UNIQUE,
    occupation VARCHAR(60)
);

CREATE TABLE rental_properties (
    property_id INT PRIMARY KEY,
    property_title VARCHAR(120) NOT NULL,
    city VARCHAR(60),
    locality VARCHAR(80),
    property_type VARCHAR(40),
    monthly_rent DECIMAL(10,2),
    landlord_id INT NOT NULL,
    availability_status VARCHAR(20),
    FOREIGN KEY (landlord_id) REFERENCES landlords(landlord_id)
);

CREATE TABLE leases (
    lease_id INT PRIMARY KEY,
    property_id INT NOT NULL,
    tenant_id INT NOT NULL,
    start_date DATE,
    end_date DATE,
    monthly_rent DECIMAL(10,2),
    security_deposit DECIMAL(10,2),
    lease_status VARCHAR(20),
    FOREIGN KEY (property_id) REFERENCES rental_properties(property_id),
    FOREIGN KEY (tenant_id) REFERENCES tenants(tenant_id)
);

CREATE TABLE maintenance_requests (
    request_id INT PRIMARY KEY,
    property_id INT NOT NULL,
    tenant_id INT NOT NULL,
    request_date DATE,
    issue_type VARCHAR(60),
    description VARCHAR(255),
    estimated_cost DECIMAL(10,2),
    request_status VARCHAR(20),
    FOREIGN KEY (property_id) REFERENCES rental_properties(property_id),
    FOREIGN KEY (tenant_id) REFERENCES tenants(tenant_id)
);

ALTER TABLE maintenance_requests ADD COLUMN completed_date DATE NULL;

-- Example of a DDL DROP command. Kept commented so the working schema is not deleted.
-- DROP TABLE IF EXISTS temporary_maintenance_import;


-- ---------- DML Command ----------

-- Case Study 2: Sample records and DML examples
USE real_estate_rentals;

INSERT INTO landlords VALUES
(1,'Suresh Kulkarni','9822001001','suresh@estate.com'),
(2,'Meena Shah','9822001002','meena@estate.com'),
(3,'Devendra Rao','9822001003','devendra@estate.com');

INSERT INTO tenants VALUES
(1,'Ananya Gupta','9811002001','ananya@mail.com','Analyst'),
(2,'Rohit Patil','9811002002','rohit@mail.com','Teacher'),
(3,'Simran Kaur','9811002003','simran@mail.com','Designer'),
(4,'Aditya Nair','9811002004','aditya@mail.com','Engineer'),
(5,'Nisha Jain','9811002005','nisha@mail.com','Consultant');

INSERT INTO rental_properties VALUES
(201,'Maple Residency 2BHK','Pune','Wakad','Apartment',22000,1,'Rented'),
(202,'City View Studio','Pune','Baner','Studio',15000,2,'Rented'),
(203,'Orange Homes 1BHK','Nagpur','Dharampeth','Apartment',12000,1,'Available'),
(204,'Tech Park Flat 2BHK','Pune','Hinjewadi','Apartment',25000,3,'Rented'),
(205,'Garden Villa','Nagpur','Manish Nagar','Villa',30000,2,'Available'),
(206,'Lake Side Apartment','Pune','Kharadi','Apartment',20000,3,'Rented'),
(207,'Central Office Space','Nagpur','Civil Lines','Commercial',35000,1,'Available');

INSERT INTO leases VALUES
(3001,201,1,'2026-01-01','2026-12-31',22000,44000,'Active'),
(3002,202,2,'2026-02-01','2027-01-31',15000,30000,'Active'),
(3003,204,3,'2026-03-01','2027-02-28',25000,50000,'Active'),
(3004,206,4,'2026-04-01','2026-09-30',20000,40000,'Expired');

INSERT INTO maintenance_requests VALUES
(4001,201,1,'2026-02-10','Plumbing','Kitchen tap leakage',1800,'Completed','2026-02-12'),
(4002,202,2,'2026-03-05','Electrical','Ceiling fan not working',2500,'Open',NULL),
(4003,204,3,'2026-03-18','Painting','Bedroom wall repainting',5000,'In Progress',NULL),
(4004,206,4,'2026-04-20','Plumbing','Bathroom pipe blockage',2200,'Completed','2026-04-22'),
(4005,201,1,'2026-05-02','Electrical','Switchboard repair',1200,'Open',NULL),
(4006,202,2,'2026-05-10','Appliance','Water heater issue',3200,'Completed','2026-05-13');

-- DML examples
UPDATE maintenance_requests
SET request_status = 'In Progress'
WHERE request_id = 4002;

UPDATE rental_properties
SET monthly_rent = 23000
WHERE property_id = 201;

-- Safe example of DELETE; targets a non-existent test request.
DELETE FROM maintenance_requests WHERE request_id = 4999;


-- =====================================================
-- CASE STUDY 2: Property Rental and Maintenance Management
-- =====================================================

USE real_estate_rentals;

-- Q1. List all properties currently available for rent.
SELECT property_id, property_title, city, locality, monthly_rent
FROM rental_properties
WHERE availability_status = 'Available'
ORDER BY monthly_rent;

-- Q2. Display active leases with tenant and property details.
SELECT l.lease_id, t.tenant_name, p.property_title, l.start_date,
       l.end_date, l.monthly_rent
FROM leases l
JOIN tenants t ON l.tenant_id = t.tenant_id
JOIN rental_properties p ON l.property_id = p.property_id
WHERE l.lease_status = 'Active'
ORDER BY l.start_date;

-- Q3. Calculate total monthly rental income from active leases.
SELECT SUM(monthly_rent) AS total_monthly_rental_income
FROM leases
WHERE lease_status = 'Active';

-- Q4. Find landlords and the number of properties owned by each.
SELECT l.landlord_id, l.landlord_name, COUNT(p.property_id) AS property_count
FROM landlords l
LEFT JOIN rental_properties p ON l.landlord_id = p.landlord_id
GROUP BY l.landlord_id, l.landlord_name
ORDER BY property_count DESC;

-- Q5. Find tenants whose lease ends during 2026.
SELECT t.tenant_name, p.property_title, l.end_date
FROM leases l
JOIN tenants t ON l.tenant_id = t.tenant_id
JOIN rental_properties p ON l.property_id = p.property_id
WHERE YEAR(l.end_date) = 2026
ORDER BY l.end_date;

-- Q6. List all open or in-progress maintenance requests with property and tenant details.
SELECT m.request_id, p.property_title, t.tenant_name, m.issue_type,
       m.request_status, m.request_date
FROM maintenance_requests m
JOIN rental_properties p ON m.property_id = p.property_id
JOIN tenants t ON m.tenant_id = t.tenant_id
WHERE m.request_status IN ('Open','In Progress')
ORDER BY m.request_date;

-- Q7. Calculate total estimated maintenance cost by issue type.
SELECT issue_type, SUM(estimated_cost) AS total_estimated_cost
FROM maintenance_requests
GROUP BY issue_type
ORDER BY total_estimated_cost DESC;

-- Q8. Find the property with the highest monthly rent.
SELECT property_id, property_title, city, monthly_rent
FROM rental_properties
WHERE monthly_rent = (SELECT MAX(monthly_rent) FROM rental_properties);

-- Q9. Count maintenance requests for each property.
SELECT p.property_id, p.property_title, COUNT(m.request_id) AS request_count
FROM rental_properties p
LEFT JOIN maintenance_requests m ON p.property_id = m.property_id
GROUP BY p.property_id, p.property_title
ORDER BY request_count DESC;

-- Q10. Calculate average monthly rent by city for currently rented properties.
SELECT city, ROUND(AVG(monthly_rent), 2) AS average_monthly_rent
FROM rental_properties
WHERE availability_status = 'Rented'
GROUP BY city
ORDER BY average_monthly_rent DESC;

