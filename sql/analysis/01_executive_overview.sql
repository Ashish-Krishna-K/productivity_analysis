-- total tasks processed in the year
SELECT
    COUNT(*) AS total_tasks_processed,
    COUNT(DISTINCT task_id) AS unique_tasks_processed
FROM
    vw_combined_prod_table;

-- total tasks processed by month
SELECT 
    year,
    month_num AS month,
    month_name,
    COUNT(*) AS total_tasks_processed,
    COUNT(DISTINCT task_id) AS unique_tasks_processed
FROM
    vw_combined_prod_table
GROUP BY
    year,
    month_num,
    month_name
ORDER BY
    year,
    month_num;

-- total productive hours for the year
SELECT
    ROUND(SUM(duration_seconds)::NUMERIC / 3600, 2) AS total_productive_hours,
    ROUND(8 * COUNT(DISTINCT employee_id) * COUNT(DISTINCT task_date), 2) AS total_available_hours,
    ROUND(
        (
            (SUM(duration_seconds)::NUMERIC / 3600)::NUMERIC /
            (8 * COUNT(DISTINCT employee_id) * COUNT(DISTINCT task_date))
        ) *100
    , 2) AS utilization
FROM
    vw_combined_prod_table;

-- total productive hours by month
SELECT
    year,
    month_num AS month,
    month_name,
    ROUND(SUM(duration_seconds)::NUMERIC / 3600, 2) AS total_productive_hours,
    ROUND(8 * COUNT(DISTINCT employee_id) * COUNT(DISTINCT task_date), 2) AS total_available_hours,
    ROUND(
        (
            (SUM(duration_seconds)::NUMERIC / 3600)::NUMERIC /
            (8 * COUNT(DISTINCT employee_id) * COUNT(DISTINCT task_date))
        ) *100
    , 2) AS utilization
FROM
    vw_combined_prod_table
GROUP BY
    year,
    month_num,
    month_name
ORDER BY
    year,
    month;

-- total AHT for the year
SELECT
    ROUND(AVG(duration_seconds), 2) AS average_handling_time
FROM
    vw_combined_prod_table;

-- total AHT by month
SELECT
    year,
    month_num as month,
    month_name,
    ROUND(AVG(duration_seconds), 2) AS average_handling_time
FROM
    vw_combined_prod_table
GROUP BY
    year,
    month_num,
    month_name
ORDER BY
    year,
    month;

-- total PPH for the year
SELECT
    ROUND(
        COUNT(*) / (SUM(duration_seconds)::NUMERIC / 3600)
    , 2) AS tasks_per_hour
FROM
    vw_combined_prod_table;

-- total PPH by month
SELECT
    year,
    month_num AS month,
    month_name,
    ROUND(
        COUNT(*) / (SUM(duration_seconds)::NUMERIC / 3600)
    , 2) AS tasks_per_hour
FROM
    vw_combined_prod_table
GROUP BY
    year,
    month_num,
    month_name
ORDER BY
    year,
    month;

-- total aborted tasks
SELECT
    COUNT(*) FILTER(WHERE exit_cd = 'ABRT') AS abort_volume,
    ROUND(
        (
            COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)
        ) * 100
    , 2) AS abort_rate
FROM
    vw_combined_prod_table;

-- abort volume by month
SELECT
    year,
    month_num as month,
    month_name,
    COUNT(*) FILTER(WHERE exit_cd = 'ABRT') AS abort_volume,
    ROUND(
        (
            COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)
        ) * 100
    , 2) AS abort_rate
FROM
    vw_combined_prod_table
GROUP BY
    year,
    month_num,
    month_name
ORDER BY
    year,
    month;

-- highest PPH agnet
SELECT
    employee_id,
    employee_name AS agent_with_highest_PPH,
    tasks_per_hour
FROM
    vw_emp_metrics
WHERE
    role = 'Agent'
ORDER BY
    tasks_per_hour DESC
LIMIT 1;

-- highest PPH auditor 
SELECT
    employee_id,
    employee_name AS auditor_with_highest_PPH,
    tasks_per_hour
FROM
    vw_emp_metrics
WHERE
    role = 'Auditor'
ORDER BY
    tasks_per_hour DESC
LIMIT 1;