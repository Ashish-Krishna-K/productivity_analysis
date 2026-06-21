CREATE OR REPLACE VIEW vw_tenure_bucket AS 
SELECT
    p.row_id,
    p.task_id,
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    p.activity_id,
    p.task_start,
    p.task_end,
    p.exit_cd,
    p.task_date,
    p.duration_seconds,
    CASE
        WHEN
            EXTRACT(YEAR FROM AGE(p.task_date, e.date_of_joining)) * 12 +
            EXTRACT(MONTH FROM AGE(p.task_date, e.date_of_joining)) <= 3
        THEN
            'New'
        WHEN
            EXTRACT(YEAR FROM AGE(p.task_date, e.date_of_joining)) * 12 +
            EXTRACT(MONTH FROM AGE(p.task_date, e.date_of_joining)) <= 12
        THEN
            'Intermediate'
        ELSE
            'Experienced'
    END AS tenure_bucket
FROM
    warehouse.fact_production p
JOIN
    warehouse.dim_employees e
ON
    p.user_id = e.employee_id;

CREATE OR REPLACE VIEW vw_PPH AS
SELECT
    employee_id,
    MIN(employee_name) AS employee_name,
    (
        COUNT(task_id)::NUMERIC / (SUM(duration_seconds)::NUMERIC / 3600)
    ) AS tasks_per_hour
FROM
    vw_tenure_bucket
GROUP BY
    employee_id;

-- AHT by employee
SELECT
    employee_id,
    MIN(employee_name) AS employee_name,
    AVG(duration_seconds) AS average_handling_time
FROM
    vw_tenure_bucket
GROUP BY
    employee_id
ORDER BY
    average_handling_time DESC;

-- PPH by employee
SELECT
    employee_id,
    employee_name,
    tasks_per_hour,
    RANK() OVER(ORDER BY tasks_per_hour DESC) AS PPH_ranking
FROM 
    vw_PPH;

-- Top 10 performers by PPH
SELECT
    employee_id,
    employee_name,
    tasks_per_hour,
    RANK() OVER(ORDER BY tasks_per_hour DESC) AS PPH_ranking
FROM
    vw_PPH
ORDER BY
    tasks_per_hour DESC
LIMIT 10;

-- Bottom 10 performers by PPH
SELECT
    employee_id,
    employee_name,
    tasks_per_hour,
    RANK() OVER(ORDER BY tasks_per_hour) AS PPH_ranking
FROM
    vw_PPH
ORDER BY
    tasks_per_hour
LIMIT 10;

-- Abort rate by employee
SELECT
    employee_id,
    MIN(employee_name) AS employee_name,
    (
        COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)
    ) * 100 AS abort_rate
FROM 
    vw_tenure_bucket
GROUP BY
    employee_id
ORDER BY 
    abort_rate DESC;

-- PPH, AHT and Abort rate by tenure bucket
SELECT
    tenure_bucket,
    (
        COUNT(task_id)::NUMERIC / (SUM(duration_seconds)::NUMERIC / 3600)
    ) AS tasks_per_hour,
    AVG(duration_seconds) AS average_handling_time,
    (
        COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)
    ) * 100 AS abort_rate
FROM
    vw_tenure_bucket 
GROUP BY
    tenure_bucket
ORDER BY
    CASE tenure_bucket
        WHEN 'New' THEN 1
        WHEN 'Intermediate' THEN 2
        WHEN 'Experienced' THEN 3
    END;
