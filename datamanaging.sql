---SMART CITY MANAGEMENT SYSTEM – DML PHASE
---CMPE343 Term Project Student 3 – Data Manager

-- ---------------------------------------------------------------
-- PHASE 1: BASE TABLES (No Foreign Keys)
-- ---------------------------------------------------------------

-- Insert CityZone
INSERT INTO CityZone (zone_name, district, population)
VALUES ('Downtown Core', 'Central District', 52000);

INSERT INTO CityZone (zone_name, district, population)
VALUES ('Industrial Park', 'East District', 13500);

-- Insert Department
INSERT INTO Department (department_name, contact_phone)
VALUES ('Transportation', '555-0100');

INSERT INTO Department (department_name, contact_phone)
VALUES ('Utilities', '555-0200');

-- Insert ServiceCategory
INSERT INTO ServiceCategory (category_name, description)
VALUES ('Road Damage', 'Potholes, cracks, or surface-level road issues');

INSERT INTO ServiceCategory (category_name, description)
VALUES ('Street Light', 'Bulb outages, flickering, or broken lamp posts');

-- ---------------------------------------------------------------
-- PHASE 2: ENTITIES WITH FOREIGN KEYS
-- We now reference the PKs generated in Phase 1.
-- ---------------------------------------------------------------

-- Insert Citizen (FK: zone_id -> CityZone)
INSERT INTO Citizen (first_name, last_name, email, phone, registration_date, zone_id)
VALUES ('Ahmed', 'Ali', 'ahmed.ali@test.com', '555-1001', '2024-01-15', 1);

INSERT INTO Citizen (first_name, last_name, email, phone, registration_date, zone_id)
VALUES ('Sara', 'Jones', 'sara.jones@test.com', '555-1002', '2024-02-20', 2);

-- Insert Employee (FK: department_id -> Department)
INSERT INTO Employee (first_name, last_name, email, job_title, department_id)
VALUES ('John', 'Smith', 'john.smith@city.gov', 'Senior Inspector', 1);

INSERT INTO Employee (first_name, last_name, email, job_title, department_id)
VALUES ('Maria', 'Garcia', 'maria.garcia@city.gov', 'Technician', 2);

-- Insert Sensor (FK: zone_id -> CityZone)
INSERT INTO Sensor (zone_id, sensor_type, unit, installation_date, sensor_status)
VALUES (1, 'Air Quality', 'AQI', '2024-01-01', 'Active');

INSERT INTO Sensor (zone_id, sensor_type, unit, installation_date, sensor_status)
VALUES (2, 'Traffic Camera', 'FPS', '2024-03-15', 'Active');

-- Insert Vehicle (FK: owner_id -> Citizen)
INSERT INTO Vehicle (plate_number, vehicle_type, make, model, owner_id)
VALUES ('ABC-1234', 'Sedan', 'Toyota', 'Camry', 1);

INSERT INTO Vehicle (plate_number, vehicle_type, make, model, owner_id)
VALUES ('XYZ-9876', 'SUV', 'Ford', 'Explorer', NULL);

-- Insert CityAsset (FK: zone_id, department_id)
INSERT INTO CityAsset (asset_name, asset_type, zone_id, department_id, installation_date, operational_status)
VALUES ('Main Street Transformer', 'Electrical Box', 1, 2, '2023-05-10', 'Operational');


-- ---------------------------------------------------------------
-- PHASE 3: TRANSACTIONAL DATA
-- ---------------------------------------------------------------

-- Insert ServiceRequest (FKs: citizen, category, zone, employee)
INSERT INTO ServiceRequest (citizen_id, category_id, zone_id, assigned_employee_id, title, description, priority, status, created_at)
VALUES (1, 1, 1, 1, 'Large Pothole on Main St', 'Dangerous pothole near intersection. Risk of tyre damage.', 'High', 'Open', NOW());

INSERT INTO ServiceRequest (citizen_id, category_id, zone_id, assigned_employee_id, title, description, priority, status, created_at)
VALUES (2, 2, 2, 2, 'Street Light Out in Parking Lot', 'Lamp post #44 has been dark for 3 days.', 'Medium', 'Open', NOW());

-- Insert RequestStatusHistory (FK: request_id -> ServiceRequest)
INSERT INTO RequestStatusHistory (request_id, employee_id, previous_status, new_status, changed_at, comment)
VALUES (1, 1, NULL, 'Open', NOW(), 'Ticket auto-created when citizen submitted the form.');

INSERT INTO RequestStatusHistory (request_id, employee_id, previous_status, new_status, changed_at, comment)
VALUES (1, 1, 'Open', 'In Progress', NOW(), 'Inspector assigned and site visit scheduled for tomorrow.');

-- Insert SensorReading (FK: sensor_id -> Sensor)
INSERT INTO SensorReading (sensor_id, reading_value, recorded_at)
VALUES (1, 45.20, '2024-05-10 08:00:00');

INSERT INTO SensorReading (sensor_id, reading_value, recorded_at)
VALUES (1, 47.80, '2024-05-10 09:00:00');

INSERT INTO SensorReading (sensor_id, reading_value, recorded_at)
VALUES (2, 62.00, '2024-05-10 08:00:00');

-- Insert Accident (FK: zone_id, reported_by)
INSERT INTO Accident (zone_id, reported_by, accident_datetime, severity, description, accident_status)
VALUES (1, 1, '2024-05-12 16:30:00', 'Minor', 'Rear-end collision at Main St / 5th Ave. No injuries.', 'Reported');

-- Insert AccidentVehicle (Composite PK: accident_id, vehicle_id)
INSERT INTO AccidentVehicle (accident_id, vehicle_id, vehicle_role)
VALUES (1, 1, 'Primary');

-- ---------------------------------------------------------------
-- PHASE 4: UPDATE STATEMENTS
-- ---------------------------------------------------------------

UPDATE ServiceRequest
SET status = 'Resolved', resolved_at = NOW()
WHERE request_id = 1;


INSERT INTO RequestStatusHistory (request_id, employee_id, previous_status, new_status, changed_at, comment)
VALUES (1, 1, 'In Progress', 'Resolved', NOW(), 'Pothole repaired. Asphalt patch applied.');

-- Update 3: Promote Employee Maria Garcia
UPDATE Employee
SET job_title = 'Senior Technician'
WHERE employee_id = 2;

UPDATE Sensor
SET sensor_status = 'Maintenance'
WHERE sensor_id = 1;

UPDATE Accident
SET accident_status = 'Under Investigation'
WHERE accident_id = 1;


-- ---------------------------------------------------------------
-- PHASE 5: DELETE STATEMENTS
-- ---------------------------------------------------------------

DELETE FROM SensorReading
WHERE reading_id = 3;

DELETE FROM Accident
WHERE accident_id = 1;

DELETE FROM Vehicle
WHERE vehicle_id = 2;

-- ---------------------------------------------------------------
-- PHASE 6: VERIFICATION QUERIES (Screenshots)
-- ---------------------------------------------------------------

SELECT * FROM CityZone ORDER BY zone_name;
SELECT * FROM Department ORDER BY department_name;
SELECT * FROM ServiceCategory ORDER BY category_name;

SELECT c.citizen_id, c.first_name, c.last_name, z.zone_name, c.registration_date
FROM Citizen c JOIN CityZone z ON c.zone_id = z.zone_id
ORDER BY c.citizen_id;

SELECT e.employee_id, e.first_name, e.last_name, d.department_name, e.job_title
FROM Employee e JOIN Department d ON e.department_id = d.department_id
ORDER BY e.employee_id;

SELECT sr.request_id, sr.title, sr.priority, sr.status, sr.resolved_at,
       ci.first_name || ' ' || ci.last_name AS "Citizen",
       cat.category_name AS "Category",
       z.zone_name AS "Zone",
       COALESCE(emp.first_name || ' ' || emp.last_name, 'Unassigned') AS "Assigned To"
FROM ServiceRequest sr
JOIN Citizen ci ON sr.citizen_id = ci.citizen_id
JOIN ServiceCategory cat ON sr.category_id = cat.category_id
JOIN CityZone z ON sr.zone_id = z.zone_id
LEFT JOIN Employee emp ON sr.assigned_employee_id = emp.employee_id
ORDER BY sr.request_id;

SELECT h.history_id, h.previous_status, h.new_status,
       e.first_name || ' ' || e.last_name AS "Changed By",
       h.changed_at, h.comment
FROM RequestStatusHistory h
JOIN Employee e ON h.employee_id = e.employee_id
WHERE h.request_id = 1
ORDER BY h.changed_at;

SELECT r.reading_id, s.sensor_type, s.unit, r.reading_value, r.recorded_at
FROM SensorReading r JOIN Sensor s ON r.sensor_id = s.sensor_id
ORDER BY r.recorded_at;

SELECT v.vehicle_id, v.plate_number, v.make, v.model,
       COALESCE(ci.first_name || ' ' || ci.last_name, 'Unregistered') AS "Owner"
FROM Vehicle v LEFT JOIN Citizen ci ON v.owner_id = ci.citizen_id
ORDER BY v.vehicle_id;

SELECT * FROM Accident ORDER BY accident_id;

SELECT a.asset_name, a.asset_type, z.zone_name, d.department_name, a.operational_status
FROM CityAsset a JOIN CityZone z ON a.zone_id = z.zone_id
JOIN Department d ON a.department_id = d.department_id;