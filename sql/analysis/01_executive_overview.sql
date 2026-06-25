-- total tasks processed in the year
SELECT
    COUNT(*) AS total_tasks_processed
FROM
    vw_combined_prod_table;

-- unique tasks processed in the year
SELECT
    COUNT(DISTINCT task_id) AS unique_tasks_processed
FROM
    vw_combined_prod_table;

-- total tasks processed by month
SELECT 
    year,
    month_num AS month,
    month_name,
    COUNT(*) AS total_tasks_processed
FROM
    vw_combined_prod_table
GROUP BY
    year,
    month_num,
    month_name
ORDER BY
    year,
    month_num;

-- total tasks processed by activity
SELECT 
    activity_name,
    COUNT(*) AS total_tasks_processed
FROM
    vw_combined_prod_table
GROUP BY
    activity_name
ORDER BY
    total_tasks_processed DESC;

-- total tasks processed by team
SELECT 
    team,
    COUNT(*) AS total_tasks_processed
FROM
    vw_combined_prod_table
GROUP BY
    team
ORDER BY
    total_tasks_processed DESC;

-- total productive hours for the year
SELECT
    ROUND(SUM(duration_seconds)::NUMERIC / 3600, 2) AS total_productive_hours,
    ROUND(8 * COUNT(DISTINCT employee_id) * COUNT(DISTINCT task_date), 2) AS total_available_hours
FROM
    vw_combined_prod_table;

-- total productive hours by month
SELECT
    year,
    month_num AS month,
    month_name,
    ROUND(SUM(duration_seconds)::NUMERIC / 3600, 2) AS total_productive_hours
FROM
    vw_combined_prod_table
GROUP BY
    year,
    month_num,
    month_name
ORDER BY
    month;

-- total productive hours by activity
SELECT 
    activity_name,
    ROUND(SUM(duration_seconds)::NUMERIC / 3600, 2) AS total_productive_hours
FROM
    vw_combined_prod_table
GROUP BY
    activity_name
ORDER BY
    total_productive_hours DESC;

-- total productive hours by team
SELECT 
    team,
    ROUND(SUM(duration_seconds)::NUMERIC / 3600, 2) AS total_productive_hours
FROM
    vw_combined_prod_table
GROUP BY
    team
ORDER BY
    total_productive_hours DESC;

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
    month;

-- total AHT by activity
SELECT 
    activity_name,
    ROUND(AVG(duration_seconds), 2) AS average_handling_time
FROM
    vw_combined_prod_table
GROUP BY
    activity_name
ORDER BY
    average_handling_time DESC;

-- total AHT by team
SELECT 
    team,
    ROUND(AVG(duration_seconds), 2) AS average_handling_time
FROM
    vw_combined_prod_table
GROUP BY
    team
ORDER BY
    average_handling_time DESC;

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
    month;

-- total PPH by activity
SELECT 
    activity_name,
    ROUND(
        COUNT(*) / (SUM(duration_seconds)::NUMERIC / 3600)
    , 2) AS tasks_per_hour
FROM
    vw_combined_prod_table
GROUP BY
    activity_name
ORDER BY
    tasks_per_hour DESC;

-- total PPH by team
SELECT 
    team,
    ROUND(
        COUNT(*) / (SUM(duration_seconds)::NUMERIC / 3600)
    , 2) AS tasks_per_hour
FROM
    vw_combined_prod_table
GROUP BY
    team
ORDER BY
    tasks_per_hour DESC;

-- total aborted tasks
SELECT
    COUNT(*) FILTER(WHERE exit_cd = 'ABRT') AS abort_volume
FROM
    vw_combined_prod_table;

-- abort volume by month
SELECT
    year,
    month_num as month,
    month_name,
    COUNT(*) FILTER(WHERE exit_cd = 'ABRT') AS abort_volume
FROM
    vw_combined_prod_table
GROUP BY
    year,
    month_num,
    month_name
ORDER BY
    month;

-- abort volume by activity
SELECT 
    activity_name,
    COUNT(*) FILTER(WHERE exit_cd = 'ABRT') AS abort_volume
FROM
    vw_combined_prod_table
GROUP BY
    activity_name
ORDER BY
    abort_volume DESC;

-- total abort rate by team
SELECT 
    team,
    COUNT(*) FILTER(WHERE exit_cd = 'ABRT') AS abort_volume
FROM
    vw_combined_prod_table
GROUP BY
    team
ORDER BY
    abort_volume DESC;

-- Total Abort rate for the year
SELECT
    ROUND(
        COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)
    , 2) * 100 AS abort_rate
FROM
    vw_combined_prod_table;

-- totals abort rate by month
SELECT
    year,
    month_num as month,
    month_name,
    ROUND(
        COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)
    , 2) * 100 AS abort_rate
FROM
    vw_combined_prod_table
GROUP BY
    year,
    month_num,
    month_name
ORDER BY
    month;

-- total abort rate by activity
SELECT 
    activity_name,
    ROUND(
        COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)
    , 2) * 100 AS abort_rate
FROM
    vw_combined_prod_table
GROUP BY
    activity_name
ORDER BY
    abort_rate DESC;

-- total abort rate by team
SELECT 
    team,
    ROUND(
        COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)
    , 2) * 100 AS abort_rate
FROM
    vw_combined_prod_table
GROUP BY
    team
ORDER BY
    abort_rate DESC;
    
