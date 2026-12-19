-- ---------------------------------------------------------------
-- SMART CITY MANAGEMENT SYSTEM – 15 QUERIES
-- CMPE343 Term Project
-- Student 4 – Queries and Report Manager
-- ---------------------------------------------------------------


-- ---------------------------------------------------------------
-- QUERY 1: COMPLETE SERVICE REQUEST INFORMATION
-- ---------------------------------------------------------------

SELECT sr.request_id,
       sr.title,
       ci.first_name || ' ' || ci.last_name AS "Citizen",
       sc.category_name AS "Category",
       cz.zone_name AS "Zone",
       COALESCE(emp.first_name || ' ' || emp.last_name, 'Unassigned') AS "Assigned Employee",
       sr.priority,
       sr.status,
       sr.created_at
FROM ServiceRequest sr
JOIN Citizen ci ON sr.citizen_id = ci.citizen_id
JOIN ServiceCategory sc ON sr.category_id = sc.category_id
JOIN CityZone cz ON sr.zone_id = cz.zone_id
LEFT JOIN Employee emp ON sr.assigned_employee_id = emp.employee_id
ORDER BY sr.request_id;


-- ---------------------------------------------------------------
-- QUERY 2: COUNT SERVICE REQUESTS BY STATUS
-- ---------------------------------------------------------------

SELECT status,
       COUNT(*) AS total_requests
FROM ServiceRequest
GROUP BY status
ORDER BY total_requests DESC;


-- ---------------------------------------------------------------
-- QUERY 3: COUNT SERVICE REQUESTS BY PRIORITY
-- ---------------------------------------------------------------

SELECT priority,
       COUNT(*) AS total_requests
FROM ServiceRequest
GROUP BY priority
ORDER BY total_requests DESC;


-- ---------------------------------------------------------------
-- QUERY 4: COUNT CITIZENS IN EACH CITY ZONE
-- ---------------------------------------------------------------

SELECT cz.zone_name,
       COUNT(ci.citizen_id) AS total_citizens
FROM CityZone cz
LEFT JOIN Citizen ci ON cz.zone_id = ci.zone_id
GROUP BY cz.zone_id, cz.zone_name
ORDER BY cz.zone_name;


-- ---------------------------------------------------------------
-- QUERY 5: TOTAL POPULATION BY DISTRICT
-- ---------------------------------------------------------------

SELECT district,
       SUM(population) AS total_population
FROM CityZone
GROUP BY district
ORDER BY total_population DESC;


-- ---------------------------------------------------------------
-- QUERY 6: AVERAGE SENSOR READING BY SENSOR TYPE
-- ---------------------------------------------------------------

SELECT s.sensor_type,
       s.unit,
       ROUND(AVG(sr.reading_value), 2) AS average_reading
FROM Sensor s
JOIN SensorReading sr ON s.sensor_id = sr.sensor_id
GROUP BY s.sensor_type, s.unit
ORDER BY s.sensor_type;


-- ---------------------------------------------------------------
-- QUERY 7: TOTAL SENSOR READINGS PER SENSOR
-- ---------------------------------------------------------------

SELECT s.sensor_id,
       s.sensor_type,
       COUNT(sr.reading_id) AS total_readings
FROM Sensor s
LEFT JOIN SensorReading sr ON s.sensor_id = sr.sensor_id
GROUP BY s.sensor_id, s.sensor_type
ORDER BY s.sensor_id;


-- ---------------------------------------------------------------
-- QUERY 8: EMPLOYEES BY DEPARTMENT
-- ---------------------------------------------------------------

SELECT d.department_name,
       COUNT(e.employee_id) AS total_employees
FROM Department d
LEFT JOIN Employee e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
ORDER BY d.department_name;


-- ---------------------------------------------------------------
-- QUERY 9: SERVICE REQUESTS BY CATEGORY
-- ---------------------------------------------------------------

SELECT sc.category_name,
       COUNT(sr.request_id) AS total_requests
FROM ServiceCategory sc
LEFT JOIN ServiceRequest sr ON sc.category_id = sr.category_id
GROUP BY sc.category_id, sc.category_name
ORDER BY total_requests DESC;


-- ---------------------------------------------------------------
-- QUERY 10: CITY ASSETS BY DEPARTMENT
-- ---------------------------------------------------------------

SELECT d.department_name,
       COUNT(ca.asset_id) AS total_assets
FROM Department d
LEFT JOIN CityAsset ca ON d.department_id = ca.department_id
GROUP BY d.department_id, d.department_name
ORDER BY d.department_name;


-- ---------------------------------------------------------------
-- QUERY 11: ACCIDENTS BY SEVERITY AND CITY ZONE
-- ---------------------------------------------------------------

SELECT cz.zone_name,
       a.severity,
       COUNT(a.accident_id) AS total_accidents
FROM CityZone cz
LEFT JOIN Accident a ON cz.zone_id = a.zone_id
GROUP BY cz.zone_name, a.severity
ORDER BY cz.zone_name, a.severity;


-- ---------------------------------------------------------------
-- QUERY 12: MONTHLY SERVICE REQUEST ANALYSIS
-- ---------------------------------------------------------------

SELECT DATE_TRUNC('month', created_at) AS request_month,
       COUNT(*) AS total_requests
FROM ServiceRequest
GROUP BY DATE_TRUNC('month', created_at)
ORDER BY request_month;


-- ---------------------------------------------------------------
-- QUERY 13: CURRENT DATE AND TIME FUNCTIONS
-- PostgreSQL equivalent of Oracle SYSDATE
-- ---------------------------------------------------------------

SELECT CURRENT_DATE AS current_date,
       CURRENT_TIMESTAMP AS current_timestamp,
       NOW() AS current_time;


-- ---------------------------------------------------------------
-- QUERY 14: CITIZEN REGISTRATION DATE ANALYSIS
-- ---------------------------------------------------------------

SELECT citizen_id,
       first_name,
       last_name,
       registration_date,
       TO_CHAR(registration_date, 'DD-MM-YYYY') AS formatted_date,
       AGE(CURRENT_DATE, registration_date) AS registration_duration
FROM Citizen
ORDER BY registration_date;


-- ---------------------------------------------------------------
-- QUERY 15: DAILY AND YEARLY SERVICE REQUEST ANALYSIS
-- ---------------------------------------------------------------

SELECT EXTRACT(YEAR FROM created_at) AS request_year,
       EXTRACT(MONTH FROM created_at) AS request_month,
       DATE(created_at) AS request_day,
       COUNT(*) AS total_requests,
       MIN(created_at) AS first_request,
       MAX(created_at) AS last_request
FROM ServiceRequest
GROUP BY EXTRACT(YEAR FROM created_at),
         EXTRACT(MONTH FROM created_at),
         DATE(created_at)
ORDER BY request_year, request_month, request_day;


