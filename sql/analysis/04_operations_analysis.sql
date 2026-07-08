-- activity metrics
SELECT
    activity_name,
    COUNT(*) AS task_volume,
    ROUND(SUM(duration_seconds)::NUMERIC / 3600) AS productive_hours,
    ROUND(AVG(duration_seconds), 2) AS average_handling_time,
    ROUND(
        COUNT(*) / (SUM(duration_seconds)::NUMERIC / 3600)
    , 2) AS tasks_per_hour
FROM
    vw_combined_prod_table
GROUP BY
    activity_name
ORDER BY
    task_volume;

-- team metrics
SELECT
    team,
    COUNT(*) AS task_volume,
    ROUND(SUM(duration_seconds)::NUMERIC / 3600) AS productive_hours,
    ROUND(AVG(duration_seconds), 2) AS average_handling_time,
    ROUND(
        COUNT(*) / (SUM(duration_seconds)::NUMERIC / 3600)
    , 2) AS tasks_per_hour
FROM
    vw_combined_prod_table
GROUP BY
    team
ORDER BY
    task_volume;

-- total escalation volume
SELECT
    COUNT(*) FILTER(WHERE queue_type = 'escalation') AS escalation_volume
FROM
    vw_combined_prod_table;

-- escalation rate
SELECT
    ROUND(
        (
            COUNT(*) FILTER(WHERE queue_type = 'escalation')::NUMERIC / 
            COUNT(*) FILTER(WHERE activity_id IN ('ACT003', 'ACT004'))
        ) * 100
    , 2) AS escalation_rate
FROM
    vw_combined_prod_table;


-- escalation metrics by activity
WITH escalated_tasks AS (
    SELECT 
        *
    FROM
        vw_combined_prod_table
    WHERE
        escalation_status = 'escalated'
)
SELECT
    activity_name,
    COUNT(*) AS escalation_volume
FROM
    escalated_tasks
GROUP BY
    activity_name
ORDER BY
    activity_name;

-- escalation metrics by team
WITH escalated_tasks AS (
    SELECT 
        *
    FROM
        vw_combined_prod_table
    WHERE
        escalation_status = 'escalated'
)
SELECT
    team,
    COUNT(*) AS escalation_volume
FROM
    escalated_tasks
GROUP BY
    team
ORDER BY
    team;

