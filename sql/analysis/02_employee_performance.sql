-- AHT by employee
SELECT
    employee_id,
    employee_name,
    average_handling_time
FROM
    vw_emp_metrics
ORDER BY
    average_handling_time DESC;

-- PPH by employee
SELECT
    employee_id,
    employee_name,
    tasks_per_hour,
    DENSE_RANK() OVER(ORDER BY tasks_per_hour DESC) AS PPH_ranking
FROM 
    vw_emp_metrics;

-- Top 10 performers by PPH
SELECT
    employee_id,
    employee_name,
    tasks_per_hour,
    DENSE_RANK() OVER(ORDER BY tasks_per_hour DESC) AS PPH_ranking
FROM
    vw_emp_metrics
ORDER BY
    tasks_per_hour DESC
LIMIT 10;

-- Bottom 10 performers by PPH
SELECT
    employee_id,
    employee_name,
    tasks_per_hour,
    DENSE_RANK() OVER(ORDER BY tasks_per_hour) AS PPH_ranking
FROM
    vw_emp_metrics
ORDER BY
    tasks_per_hour
LIMIT 10;

-- Abort rate by employee
SELECT
    employee_id,
    employee_name,
    abort_rate
FROM 
    vw_emp_metrics
ORDER BY 
    abort_rate DESC;

-- PPH, AHT and Abort rate by tenure bucket
SELECT
    tenure_bucket,
    ROUND(
        COUNT(task_id)::NUMERIC / (SUM(duration_seconds)::NUMERIC / 3600)
    , 2) AS tasks_per_hour,
    ROUND(AVG(duration_seconds), 2) AS average_handling_time,
    ROUND((
        COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)
    ) * 100, 2) AS abort_rate
FROM
    vw_combined_prod_table
GROUP BY
    tenure_bucket
ORDER BY
    CASE tenure_bucket
        WHEN 'New' THEN 1
        WHEN 'Intermediate' THEN 2
        WHEN 'Experienced' THEN 3
    END;
