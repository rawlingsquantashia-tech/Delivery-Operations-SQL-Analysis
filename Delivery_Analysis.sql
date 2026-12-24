-- PROJECT: Delivery Operations Analysis
-- AUTHOR: Quantashia B. Rawlings
-- TOOL: SQLite
-- DATA SOURCE: Simulated delivery data

-- 1. View all records
SELECT * FROM delivery_routes;

-- 2. Filter high-volume routes
SELECT * FROM delivery_routes
WHERE packages > 150;

-- 3. Rank routes by package volume
SELECT route_id, packages
FROM delivery_routes
ORDER BY packages DESC;

-- 4. Calculate total packages
SELECT SUM(packages) AS total_packages
FROM delivery_routes;

-- 5. Summarize delivery operations
SELECT
    COUNT(*) AS total_routes,
    SUM(packages) AS total_packages,
    SUM(hours) AS total_hours,
    SUM(late_deliveries) AS total_late,
    AVG(packages) AS average_packages
FROM delivery_routes;

-- 6. Calculate route productivity
SELECT
    route_id,
    packages,
    hours,
    ROUND(packages / hours, 2) AS packages_per_hour
FROM delivery_routes
ORDER BY packages_per_hour DESC;

-- 7. Calculate late delivery rates
SELECT
    route_id,
    packages,
    late_deliveries,
    ROUND(late_deliveries * 100.0 / packages, 2)
        AS late_delivery_rate
FROM delivery_routes
ORDER BY late_delivery_rate DESC;

-- 8. Classify route performance
-- Thresholds are for demonstration only.
SELECT
    route_id,
    ROUND(late_deliveries * 100.0 / packages, 2)
        AS late_rate,
    CASE
        WHEN late_deliveries * 100.0 / packages <= 2
            THEN 'Good'
        WHEN late_deliveries * 100.0 / packages <= 5
            THEN 'Needs Improvement'
        ELSE 'High Priority'
    END AS performance_status
FROM delivery_routes;

-- 9. Group routes by performance
SELECT
    CASE
        WHEN late_deliveries * 100.0 / packages <= 2
            THEN 'Good'
        WHEN late_deliveries * 100.0 / packages <= 5
            THEN 'Needs Improvement'
        ELSE 'High Priority'
    END AS performance_status,
    COUNT(*) AS total_routes
FROM delivery_routes
GROUP BY performance_status;

-- 10. Join delivery and route details
SELECT
    r.route_id,
    d.area,
    d.route_type,
    r.packages,
    r.hours,
    r.late_deliveries
FROM delivery_routes AS r
INNER JOIN route_details AS d
    ON r.route_id = d.route_id;

-- 11. Analyze performance by route type
SELECT
    d.route_type,
    COUNT(*) AS total_routes,
    SUM(r.packages) AS total_packages,
    ROUND(SUM(r.packages) / SUM(r.hours), 2)
        AS packages_per_hour,
    ROUND(SUM(r.late_deliveries) * 100.0
        / SUM(r.packages), 2) AS late_rate
FROM delivery_routes AS r
INNER JOIN route_details AS d
    ON r.route_id = d.route_id
GROUP BY d.route_type
ORDER BY packages_per_hour DESC;

-- 12. Calculate overall business KPIs
SELECT
    COUNT(*) AS total_routes,
    SUM(packages) AS total_packages,
    SUM(hours) AS total_hours,
    SUM(late_deliveries) AS total_late,
    ROUND(SUM(packages) / SUM(hours), 2)
        AS productivity,
    ROUND(SUM(late_deliveries) * 100.0
        / SUM(packages), 2) AS late_rate,
    ROUND(100.0 - SUM(late_deliveries) * 100.0
        / SUM(packages), 2) AS on_time_rate
FROM delivery_routes;

-- 13. Validate data quality
SELECT *
FROM delivery_routes
WHERE packages <= 0
    OR hours <= 0
    OR late_deliveries < 0
    OR late_deliveries > packages
    OR packages IS NULL
    OR hours IS NULL
    OR late_deliveries IS NULL;