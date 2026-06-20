-- total tasks processed in the year
SELECT
    COUNT(*) AS total_tasks_processed
FROM
    warehouse.fact_production;

-- unique tasks processed in the year
SELECT
    COUNT(DISTINCT task_id) AS unique_tasks_processed
FROM
    warehouse.fact_production;

-- total tasks processed by month
SELECT 
    d.year as year,
    d.month_num as month,
    d.month_name as month_name,
    COUNT(p.row_id) AS total_tasks_processed
FROM
    warehouse.fact_production p
JOIN
    warehouse.dim_dates d
ON
    p.task_date = d.date
GROUP BY
    d.year,
    d.month_num,
    d.month_name
ORDER BY
    d.month_num;

-- total tasks processed by activity
SELECT 
    a.activity_name as activity,
    COUNT(p.row_id) AS total_tasks_processed
FROM
    warehouse.fact_production p
JOIN
    warehouse.dim_activities a
USING
    (activity_id)
GROUP BY
    a.activity_name
ORDER BY
    total_tasks_processed DESC;

-- total tasks processed by team
SELECT 
    e.team as team,
    COUNT(p.row_id) AS total_tasks_processed
FROM
    warehouse.fact_production p
JOIN
    warehouse.dim_employees e
ON
    p.user_id = e.employee_id
GROUP BY
    e.team
ORDER BY
    total_tasks_processed DESC;

-- total productive hours for the year
SELECT
    ROUND(SUM(duration_seconds)::NUMERIC / 3600, 2) AS total_productive_hours
FROM
    warehouse.fact_production;

-- total productive hours by month
SELECT
    d.year as year,
    d.month_num as month,
    d.month_name as month_name,
    ROUND(SUM(duration_seconds)::NUMERIC / 3600, 2) AS total_productive_hours
FROM
    warehouse.fact_production p
JOIN
    warehouse.dim_dates d
ON
    p.task_date = d.date
GROUP BY
    d.year,
    d.month_num,
    d.month_name
ORDER BY
    d.month_num;

-- total productive hours by activity
SELECT 
    a.activity_name as activity,
    ROUND(SUM(duration_seconds)::NUMERIC / 3600, 2) AS total_productive_hours
FROM
    warehouse.fact_production p
JOIN
    warehouse.dim_activities a
USING
    (activity_id)
GROUP BY
    a.activity_name
ORDER BY
    total_productive_hours DESC;

-- total productive hours by team
SELECT 
    e.team as team,
    ROUND(SUM(duration_seconds)::NUMERIC / 3600, 2) AS total_productive_hours
FROM
    warehouse.fact_production p
JOIN
    warehouse.dim_employees e
ON
    p.user_id = e.employee_id
GROUP BY
    e.team
ORDER BY
    total_productive_hours DESC;

-- total AHT for the year
SELECT
    ROUND(AVG(duration_seconds), 2) AS average_handling_time
FROM
    warehouse.fact_production;

-- total AHT by month
SELECT
    d.year as year,
    d.month_num as month,
    d.month_name as month_name,
    ROUND(AVG(duration_seconds), 2) AS average_handling_time
FROM
    warehouse.fact_production p
JOIN
    warehouse.dim_dates d
ON
    p.task_date = d.date
GROUP BY
    d.year,
    d.month_num,
    d.month_name
ORDER BY
    d.month_num;

-- total AHT by activity
SELECT 
    a.activity_name as activity,
    ROUND(AVG(duration_seconds), 2) AS average_handling_time
FROM
    warehouse.fact_production p
JOIN
    warehouse.dim_activities a
USING
    (activity_id)
GROUP BY
    a.activity_name
ORDER BY
    average_handling_time DESC;

-- total AHT by team
SELECT 
    e.team as team,
    ROUND(AVG(duration_seconds), 2) AS average_handling_time
FROM
    warehouse.fact_production p
JOIN
    warehouse.dim_employees e
ON
    p.user_id = e.employee_id
GROUP BY
    e.team
ORDER BY
    average_handling_time DESC;

-- total PPH for the year
SELECT
    ROUND(
        COUNT(*) / (SUM(duration_seconds)::NUMERIC / 3600)
    , 2) AS tasks_per_hour
FROM
    warehouse.fact_production;

-- total PPH by month
SELECT
    d.year as year,
    d.month_num as month,
    d.month_name as month_name,
    ROUND(
        COUNT(*) / (SUM(duration_seconds)::NUMERIC / 3600)
    , 2) AS tasks_per_hour
FROM
    warehouse.fact_production p
JOIN
    warehouse.dim_dates d
ON
    p.task_date = d.date
GROUP BY
    d.year,
    d.month_num,
    d.month_name
ORDER BY
    d.month_num;

-- total PPH by activity
SELECT 
    a.activity_name as activity,
    ROUND(
        COUNT(*) / (SUM(duration_seconds)::NUMERIC / 3600)
    , 2) AS tasks_per_hour
FROM
    warehouse.fact_production p
JOIN
    warehouse.dim_activities a
USING
    (activity_id)
GROUP BY
    a.activity_name
ORDER BY
    tasks_per_hour DESC;

-- total PPH by team
SELECT 
    e.team as team,
    ROUND(
        COUNT(*) / (SUM(duration_seconds)::NUMERIC / 3600)
    , 2) AS tasks_per_hour
FROM
    warehouse.fact_production p
JOIN
    warehouse.dim_employees e
ON
    p.user_id = e.employee_id
GROUP BY
    e.team
ORDER BY
    tasks_per_hour DESC;

-- total aborted tasks
SELECT
    COUNT(*) FILTER(WHERE exit_cd = 'ABRT') AS abort_volume
FROM
    warehouse.fact_production

-- abort volume by month
SELECT
    d.year as year,
    d.month_num as month,
    d.month_name as month_name,
    COUNT(*) FILTER(WHERE exit_cd = 'ABRT') AS abort_volume
FROM
    warehouse.fact_production p
JOIN
    warehouse.dim_dates d
ON
    p.task_date = d.date
GROUP BY
    d.year,
    d.month_num,
    d.month_name
ORDER BY
    d.month_num;

-- abort volume by activity
SELECT 
    a.activity_name as activity,
    COUNT(*) FILTER(WHERE exit_cd = 'ABRT') AS abort_volume
FROM
    warehouse.fact_production p
JOIN
    warehouse.dim_activities a
USING
    (activity_id)
GROUP BY
    a.activity_name
ORDER BY
    abort_volume DESC;

-- total abort rate by team
SELECT 
    e.team as team,
    COUNT(*) FILTER(WHERE exit_cd = 'ABRT') AS abort_volume
FROM
    warehouse.fact_production p
JOIN
    warehouse.dim_employees e
ON
    p.user_id = e.employee_id
GROUP BY
    e.team
ORDER BY
    abort_volume DESC;

-- Total Abort rate for the year
SELECT
    ROUND(
        COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)
    , 2) * 100 AS abort_rate
FROM
    warehouse.fact_production;

-- totals abort rate by month
SELECT
    d.year as year,
    d.month_num as month,
    d.month_name as month_name,
    ROUND(
        COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)
    , 2) * 100 AS abort_rate
FROM
    warehouse.fact_production p
JOIN
    warehouse.dim_dates d
ON
    p.task_date = d.date
GROUP BY
    d.year,
    d.month_num,
    d.month_name
ORDER BY
    d.month_num;

-- total abort rate by activity
SELECT 
    a.activity_name as activity,
    ROUND(
        COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)
    , 2) * 100 AS abort_rate
FROM
    warehouse.fact_production p
JOIN
    warehouse.dim_activities a
USING
    (activity_id)
GROUP BY
    a.activity_name
ORDER BY
    abort_rate DESC;

-- total abort rate by team
SELECT 
    e.team as team,
    ROUND(
        COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)
    , 2) * 100 AS abort_rate
FROM
    warehouse.fact_production p
JOIN
    warehouse.dim_employees e
ON
    p.user_id = e.employee_id
GROUP BY
    e.team
ORDER BY
    abort_rate DESC;
    
