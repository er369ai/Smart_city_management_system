-- =====================================================
-- SMART CITY MANAGEMENT SYSTEM - QUERIES (17)
-- Run smart_city.sql first (creates tables + data).

-- =====================================================

-- Q1: All requests with citizen, category and district (JOIN)
SELECT r.request_id, c.first_name || ' ' || c.last_name AS citizen,
       sc.name AS category, d.name AS district, r.priority, r.status
FROM service_request r
JOIN citizen c ON c.citizen_id = r.citizen_id
JOIN service_category sc ON sc.category_id = r.category_id
JOIN district d ON d.district_id = r.district_id
ORDER BY r.request_id;

-- Q2: Number of requests per category (GROUP BY, COUNT)
SELECT sc.name AS category, COUNT(*) AS total_requests
FROM service_request r
JOIN service_category sc ON sc.category_id = r.category_id
GROUP BY sc.name
ORDER BY total_requests DESC, category;

-- Q3: Average resolution time (days) per department (DATE arithmetic, AVG, ROUND)
SELECT dep.name AS department,
       ROUND(AVG(r.resolved_at - r.created_at), 2) AS avg_days_to_resolve
FROM service_request r
JOIN service_category sc ON sc.category_id = r.category_id
JOIN department dep ON dep.department_id = sc.department_id
WHERE r.resolved_at IS NOT NULL
GROUP BY dep.name
ORDER BY avg_days_to_resolve;

-- Q4: Employees earning more than their department average (SUBQUERY)
SELECT e.first_name, e.last_name, e.salary, d.name AS department
FROM employee e
JOIN department d ON d.department_id = e.department_id
WHERE e.salary > (SELECT AVG(salary) FROM employee WHERE department_id = e.department_id)
ORDER BY d.name, e.salary DESC;

-- Q5: Open / in-progress requests per district (HAVING)
SELECT d.name AS district, COUNT(*) AS active_requests
FROM service_request r
JOIN district d ON d.district_id = r.district_id
WHERE r.status IN ('Open','In Progress')
GROUP BY d.name
HAVING COUNT(*) >= 1
ORDER BY active_requests DESC, district;

-- Q6: String functions: upper-case name, email domain, name length
SELECT UPPER(last_name) AS last_name_upper,
       LOWER(first_name) AS first_name_lower,
       SUBSTRING(email FROM POSITION('@' IN email) + 1) AS email_domain,
       LENGTH(first_name || last_name) AS name_length
FROM employee
ORDER BY employee_id;

-- Q7: Requests that missed the SLA (JOIN + date arithmetic)
SELECT r.request_id, r.title, sc.sla_days,
       (r.resolved_at - r.created_at) AS actual_days
FROM service_request r
JOIN service_category sc ON sc.category_id = r.category_id
WHERE r.resolved_at IS NOT NULL
  AND (r.resolved_at - r.created_at) > sc.sla_days
ORDER BY r.request_id;

-- Q8: Average citizen rating per employee (JOIN 3 tables, AVG)
SELECT e.first_name || ' ' || e.last_name AS employee,
       COUNT(f.feedback_id) AS feedback_count,
       ROUND(AVG(f.rating),2) AS avg_rating
FROM employee e
JOIN service_request r ON r.assigned_employee_id = e.employee_id
JOIN feedback f ON f.request_id = r.request_id
GROUP BY e.employee_id, e.first_name, e.last_name
ORDER BY avg_rating DESC;

-- Q9: Citizens who never made a request (LEFT JOIN)
SELECT c.citizen_id, c.first_name, c.last_name
FROM citizen c
LEFT JOIN service_request r ON r.citizen_id = c.citizen_id
WHERE r.request_id IS NULL
ORDER BY c.citizen_id;

-- Q10: Requests per month (DATE function TO_CHAR)
SELECT TO_CHAR(created_at, 'YYYY-MM') AS month, COUNT(*) AS requests
FROM service_request
GROUP BY TO_CHAR(created_at, 'YYYY-MM')
ORDER BY month;

-- Q11: Average sensor value per district and type (JOIN, AVG, MAX)
SELECT d.name AS district, s.sensor_type,
       ROUND(AVG(sr.value),2) AS avg_value, MAX(sr.value) AS max_value
FROM sensor_reading sr
JOIN sensor s ON s.sensor_id = sr.sensor_id
JOIN district d ON d.district_id = s.district_id
GROUP BY d.name, s.sensor_type
ORDER BY d.name, s.sensor_type;

-- Q12: Total salary cost per department (SUM)
SELECT d.name AS department, COUNT(e.employee_id) AS employees,
       ROUND(SUM(e.salary),2) AS total_salary
FROM department d
JOIN employee e ON e.department_id = d.department_id
GROUP BY d.name
ORDER BY total_salary DESC;

-- Q13: Top 3 employees by resolved requests (LIMIT)
SELECT e.first_name || ' ' || e.last_name AS employee, COUNT(*) AS resolved_count
FROM service_request r
JOIN employee e ON e.employee_id = r.assigned_employee_id
WHERE r.status = 'Resolved'
GROUP BY e.employee_id, e.first_name, e.last_name
ORDER BY resolved_count DESC, employee
LIMIT 3;

-- Q14: Priority label with CASE
SELECT request_id, title, priority,
       CASE priority
            WHEN 'Urgent' THEN 'Act within 1 day'
            WHEN 'High'   THEN 'Act within 3 days'
            WHEN 'Medium' THEN 'Act within 7 days'
            ELSE 'Normal queue'
       END AS action_plan
FROM service_request
WHERE status IN ('Open','In Progress')
ORDER BY request_id;

-- Q15: Employee and their manager (SELF JOIN)
SELECT e.first_name || ' ' || e.last_name AS employee,
       COALESCE(m.first_name || ' ' || m.last_name, 'No manager') AS manager
FROM employee e
LEFT JOIN employee m ON m.employee_id = e.manager_id
ORDER BY manager, employee;

-- Q16: Rank districts by requests per 1000 citizens (window function RANK)
SELECT d.name AS district, COUNT(r.request_id) AS requests,
       ROUND(COUNT(r.request_id) * 1000.0 / d.population, 3) AS per_1000_people,
       RANK() OVER (ORDER BY COUNT(r.request_id) * 1.0 / d.population DESC) AS rank_no
FROM district d
LEFT JOIN service_request r ON r.district_id = d.district_id
GROUP BY d.district_id, d.name, d.population
ORDER BY rank_no, district;

-- Q17: Citizens aged 30+ with their number of requests (EXTRACT, AGE)
SELECT c.first_name, c.last_name,
       EXTRACT(YEAR FROM AGE(DATE '2026-12-19', c.birth_date)) AS age,
       COUNT(r.request_id) AS total_requests
FROM citizen c
LEFT JOIN service_request r ON r.citizen_id = c.citizen_id
WHERE EXTRACT(YEAR FROM AGE(DATE '2026-12-19', c.birth_date)) >= 30
GROUP BY c.citizen_id, c.first_name, c.last_name, c.birth_date
ORDER BY total_requests DESC, c.last_name;
