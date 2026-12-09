
-- =====================================================================
-- EXPERIMENT 6: CONSTRAINTS, ALTER, DATE/STRING FUNCTIONS, SET OPERATIONS AND JOINS (MySQL)
-- Tables used: category_header, place_header, route_header, fleet_header, ticket_header, ticket_detail
-- =====================================================================

-- 6.1 Create tables with all necessary constraints (parent tables first).
-- Note: all key columns are INT so that primary and foreign key types match.
CREATE TABLE category_header (
cat_code INT PRIMARY KEY,
cat_desc VARCHAR(20)
);

CREATE TABLE place_header (
place_id INT PRIMARY KEY,
place_name VARCHAR(20),
place_address VARCHAR(20),
bus_station VARCHAR(15)
);

CREATE TABLE route_header (
route_id INT PRIMARY KEY,
route_no INT,
cat_code INT,
origin VARCHAR(20),
destination VARCHAR(20),
fare DECIMAL(7,2) CHECK (fare <> 0),
distance DECIMAL(3,0) NOT NULL,
capacity DECIMAL(3,0),
FOREIGN KEY (cat_code) REFERENCES category_header(cat_code)
);

CREATE TABLE fleet_header (
fleet_id INT PRIMARY KEY,
day DATE,
route_id INT,
cat_code INT,
FOREIGN KEY (route_id) REFERENCES route_header(route_id),
FOREIGN KEY (cat_code) REFERENCES category_header(cat_code)
);

CREATE TABLE ticket_header (
fleet_id INT,
ticket_no INT PRIMARY KEY,
doi DATE,
dot DATE,
time_travel CHAR(8),
board_place VARCHAR(20),
origin VARCHAR(20),
destination VARCHAR(20),
adults INT,
children INT,
total_fare DECIMAL(7,2) CHECK (total_fare <> 0),
route_id INT,
FOREIGN KEY (fleet_id) REFERENCES fleet_header(fleet_id),
FOREIGN KEY (route_id) REFERENCES route_header(route_id)
);

CREATE TABLE ticket_detail (
ticket_no INT,
name VARCHAR(20),
sex CHAR(1) CHECK (sex IN ('F','M')),
age INT,
fare DECIMAL(5,2) CHECK (fare <> 0),
FOREIGN KEY (ticket_no) REFERENCES ticket_header(ticket_no)
);

-- 6.2 Insert values into the tables.
INSERT INTO category_header VALUES
(1, 'Super deluxe'),
(2, 'Deluxe'),
(3, 'Super fast'),
(4, 'Normal');

INSERT INTO place_header VALUES
(1, 'MADRAS', '10,PTC ROAD', 'PARRYS'),
(2, 'MADURAI', '21,CANAL BANK ROAD', 'KKNAGAR'),
(3, 'TRICHY', '11,FIRST CROSS ROAD', 'BNELTOWN'),
(4, 'BANGLOR', '15,FIRST MAIN ROAD', 'CUBBON PARK'),
(5, 'HYDERABAD', '115, LAKE VIEW ROAD', 'CHARMINAR'),
(6, 'THANIJAYUR', '12,TEMPLE ROAD', 'RAILWAY IN');

INSERT INTO route_header VALUES
(101, 33, 1, 'Madurai', 'Madras', 35, 250, 50),
(102, 25, 2, 'Trichy', 'Madurai', 40, 159, 50),
(103, 15, 3, 'Thanjavur', 'Madurai', 59, 140, 50),
(104, 36, 4, 'Madras', 'Bangalore', 79, 375, 50),
(105, 40, 1, 'Bangalore', 'Madras', 80, 375, 50),
(106, 38, 2, 'Madras', 'Madurai', 39, 250, 50),
(107, 39, 3, 'Hyderabad', 'Madras', 50, 430, 50),
(108, 41, 4, 'Madras', 'Cochin', 47, 576, 50);

INSERT INTO fleet_header VALUES
(1, '1996-04-10', 101, 1),
(2, '1996-04-10', 101, 1),
(3, '1996-04-10', 101, 1),
(4, '1996-04-10', 102, 2),
(5, '1996-04-10', 102, 3),
(6, '1996-04-10', 103, 4);

INSERT INTO ticket_header VALUES
(1, 1, '1996-04-10', '1996-05-10', '15:00', 'Parrys', 'Madras', 'Madurai', 1, 1, 60, 101),
(2, 2, '1996-04-12', '1996-05-05', '09:00', 'Kknagar', 'Madurai', 'Madras', 2, 1, 60, 102),
(3, 3, '1996-04-21', '1996-05-15', '21:00', 'cubbonpark', 'Bangalore', 'Madras', 4, 2, 400, 101),
(4, 4, '1996-04-25', '1996-05-25', '10:00', 'Vitthalgadh', 'Hyderabad', 'Madras', 10, 0, 500, 103),
(5, 5, '1996-04-22', '1996-05-22', '15:00', 'Parrys', 'Madras', 'Cochin', 2, 2, 141, 103);

INSERT INTO ticket_detail VALUES
(1, 'Charu', 'F', 24, 14.00),
(1, 'Lata', 'F', 10, 15.55),
(2, 'Aanand', 'M', 28, 17.80),
(2, 'Gautam', 'M', 28, 16.00),
(2, 'Balu', 'M', 9, 17.65),
(5, 'Sandeep', 'M', 30, 18.00);

-- =====================================================================
-- 6.3 TABLE STRUCTURE, ALTER, UPDATE, DELETE AND DROP
-- =====================================================================

-- 3a. Show the structure of the route_header table.
DESCRIBE route_header;

-- 3b. Modify the length of the column distance in route_header to 4.
ALTER TABLE route_header MODIFY distance DECIMAL(4,0) NOT NULL;

-- 3c. Display all the details of all the routes.
SELECT * FROM route_header;

-- 3d. Set the distance between Madras and Madurai to 300.
-- SQL_SAFE_UPDATES is switched off because the WHERE clause does not use a key column.
SET SQL_SAFE_UPDATES = 0;
UPDATE route_header
SET distance = 300
WHERE origin = 'Madras' AND destination = 'Madurai';

-- 3e. Create a pseudo table ticket_det with the same structure as ticket_detail
-- and insert rows into it using the SELECT clause.
CREATE TABLE ticket_det LIKE ticket_detail;
INSERT INTO ticket_det
SELECT * FROM ticket_detail;

-- 3f. Remove all the details of ticket no 5 from ticket_detail.
DELETE FROM ticket_detail
WHERE ticket_no = 5;

-- 3g. Alter the pseudo table (ticket_det) to add a foreign key for ticket_no.
ALTER TABLE ticket_det
ADD CONSTRAINT fk_ticket_det_ticket FOREIGN KEY (ticket_no) REFERENCES ticket_header(ticket_no);

-- 3h. Remove the table ticket_detail from the database.
-- NOTE: Executed at the very end of this experiment (see last query), because the
-- queries below still use ticket_detail.

-- 3i. Find the system's current date.
SELECT CURDATE() AS System_Date;

-- 3j. Find the sum of 5 and 10.
SELECT 5 + 10 AS Sum_Result;

-- 3k. Find only those routes that originate in Madras and terminate at Cochin.
SELECT *
FROM route_header
WHERE origin = 'Madras' AND destination = 'Cochin';

-- =====================================================================
-- 6.4 FILTERING, RANGE, SORTING AND PATTERN MATCHING
-- =====================================================================

-- 4a. Find the fare and the origin for those routes whose route_no is greater than 15.
SELECT fare, origin
FROM route_header
WHERE route_no > 15;

-- 4b. Find only those rows where fare ranges between 30 and 50.
SELECT *
FROM route_header
WHERE fare BETWEEN 30 AND 50;

-- 4c. Display details of all the routes in descending order of their distance.
SELECT *
FROM route_header
ORDER BY distance DESC;

-- 4d. Find only those rows from route_header where origin begins with 'm'.
SELECT *
FROM route_header
WHERE origin LIKE 'm%';

-- 4e. Find the places whose name has a maximum of 6 characters
-- and whose 3rd character is 'i'.
SELECT *
FROM place_header
WHERE LENGTH(place_name) <= 6
AND place_name LIKE '__i%';

-- =====================================================================
-- 6.5 DATE, STRING AND GROUP FUNCTIONS
-- =====================================================================

-- 5a. Find the date two months later than the date of issue of the ticket.
SELECT ticket_no, doi, DATE_ADD(doi, INTERVAL 2 MONTH) AS Two_Months_Later
FROM ticket_header;

-- 5b. Find the months between the date of travel and the date of issue.
SELECT ticket_no, doi, dot, TIMESTAMPDIFF(MONTH, doi, dot) AS Months_Between
FROM ticket_header;

-- 5c. Display the first three characters of place_name where the name is 'banglore'.
-- The stored spelling is BANGLOR, so that value is matched.
SELECT SUBSTRING(place_name, 1, 3) AS First_Three_Chars
FROM place_header
WHERE place_name = 'BANGLOR';

-- 5d. Give the average of total_fare.
SELECT AVG(total_fare) AS Avg_Total_Fare
FROM ticket_header;

-- 5e. Which bus runs the minimum distance?
SELECT f.fleet_id, r.route_id, r.origin, r.destination, r.distance
FROM fleet_header f
INNER JOIN route_header r ON f.route_id = r.route_id
WHERE r.distance = (SELECT MIN(distance) FROM route_header);

-- =====================================================================
-- 6.6 GROUPING AND SET OPERATIONS
-- =====================================================================

-- 6a. Give the total number of people who have travelled so far, grouped by ticket no.
SELECT ticket_no, SUM(adults + children) AS Total_People
FROM ticket_header
GROUP BY ticket_no;

-- 6b. Select distinct ticket numbers from both ticket_header and ticket_detail.
-- UNION removes duplicates.
SELECT ticket_no FROM ticket_header
UNION
SELECT ticket_no FROM ticket_detail;

-- 6c. Select all ticket numbers from ticket_header and ticket_detail.
-- UNION ALL keeps duplicates.
SELECT ticket_no FROM ticket_header
UNION ALL
SELECT ticket_no FROM ticket_detail;

-- 6d. Select only the common fleet_ids present in fleet_header and ticket_header.
SELECT DISTINCT f.fleet_id
FROM fleet_header f
INNER JOIN ticket_header t ON f.fleet_id = t.fleet_id;

-- 6e. Select distinct route_id from route_header that are not in the route-usage table.
-- No route_detail table exists in this schema, so fleet_header (which holds route_id) is used.
SELECT DISTINCT r.route_id
FROM route_header r
WHERE r.route_id NOT IN (SELECT route_id FROM fleet_header);

-- =====================================================================
-- 6.7 SUBQUERIES, GROUPING AND OUTER JOINS
-- =====================================================================

-- 7a. Select rows from ticket_detail whose ticket_no exceeds the average total_fare
-- and whose origin is 'Madras' (origin is taken from ticket_header).
-- Ticket numbers are 1 to 5 while the average fare is 232.2, so this returns no rows.
SELECT d.*
FROM ticket_detail d
INNER JOIN ticket_header h ON d.ticket_no = h.ticket_no
WHERE d.ticket_no > (SELECT AVG(total_fare) FROM ticket_header)
AND h.origin = 'Madras';

-- 7b. Count the total number of fleets running on each route.
SELECT route_id, COUNT(*) AS Total_Fleets
FROM fleet_header
GROUP BY route_id;

-- 7c. Display the details of all those routes for which no fleet is assigned.
SELECT r.*
FROM route_header r
LEFT JOIN fleet_header f ON r.route_id = f.route_id
WHERE f.fleet_id IS NULL;

-- 7d. Display details of those fleets for which no ticket is issued.
SELECT f.*
FROM fleet_header f
LEFT JOIN ticket_header t ON f.fleet_id = t.fleet_id
WHERE t.ticket_no IS NULL;

-- 7e. How many passengers are travelling on each ticket?
SELECT ticket_no, COUNT(*) AS Total_Passengers
FROM ticket_detail
GROUP BY ticket_no;

-- =====================================================================
-- 6.8 JOINS
-- =====================================================================

-- 8a. Display details of those fleets for which the origin is 'Madras'.
SELECT f.*, r.origin, r.destination
FROM fleet_header f
INNER JOIN route_header r ON f.route_id = r.route_id
WHERE r.origin = 'Madras';

-- 8b. For each ticket, display details of those passengers whose age is above 20.
SELECT h.ticket_no, h.origin, h.destination, d.name, d.sex, d.age, d.fare
FROM ticket_header h
INNER JOIN ticket_detail d ON h.ticket_no = d.ticket_no
WHERE d.age > 20
ORDER BY h.ticket_no;

-- 8c. Display the details of tickets allocated for the Super deluxe category (using joins).
SELECT t.*
FROM ticket_header t
INNER JOIN fleet_header f ON t.fleet_id = f.fleet_id
INNER JOIN category_header c ON f.cat_code = c.cat_code
WHERE c.cat_desc = 'Super deluxe';

-- 8d. Display details of those routes on which a Deluxe category fleet is running (using joins).
SELECT DISTINCT r.*
FROM route_header r
INNER JOIN fleet_header f ON r.route_id = f.route_id
INNER JOIN category_header c ON f.cat_code = c.cat_code
WHERE c.cat_desc = 'Deluxe';

-- =====================================================================
-- 6.3(h) (executed last). Remove the table ticket_detail from the database.
-- =====================================================================
DROP TABLE ticket_detail;