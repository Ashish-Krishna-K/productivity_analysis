-- activity metrics
SELECT
    activity_name,
    COUNT(*) AS task_volume,
    ROUND(SUM(duration_seconds)::NUMERIC / 3600) AS productive_hours,
    ROUND(AVG(duration_seconds), 2) AS average_handling_time
FROM
    vw_combined_prod_table
GROUP BY
    activity_name
ORDER BY
    activity_name;

-- team metrics
SELECT
    team,
    COUNT(*) AS task_volume,
    ROUND(SUM(duration_seconds)::NUMERIC / 3600) AS productive_hours,
    ROUND(AVG(duration_seconds), 2) AS average_handling_time
FROM
    vw_combined_prod_table
GROUP BY
    team
ORDER BY
    team;

-- total escalation volume
SELECT
    COUNT(*) FILTER(WHERE queue_type = 'escalation') AS escalation_volume
FROM
    vw_combined_prod_table;

-- escalation rate
SELECT
    ROUND(
        (COUNT(*) FILTER(WHERE queue_type = 'escalation')::NUMERIC / COUNT(*)) * 100
    ) AS escalation_rate
FROM
    vw_combined_prod_table;

-- escalation metrics by activity
SELECT
    activity_name,
    COUNT(*) FILTER(WHERE queue_type = 'escalation') AS escalation_volume,
    ROUND(
        COUNT(*) FILTER(WHERE queue_type = 'escalation')::NUMERIC / COUNT(*)
    ) AS escalation_rate
FROM
    vw_combined_prod_table
GROUP BY
    activity_name
ORDER BY
    activity_name;

-- escalation metrics by team
SELECT
    team,
    COUNT(*) FILTER(WHERE queue_type = 'escalation') AS escalation_volume,
    ROUND(
        COUNT(*) FILTER(WHERE queue_type = 'escalation')::NUMERIC / COUNT(*)
    ) AS escalation_rate
FROM
    vw_combined_prod_table
GROUP BY
    team
ORDER BY
    team;

-- activity ranking by AHT
SELECT
    activity_name,
    ROUND(AVG(duration_seconds), 2) AS AHT,
    RANK() OVER (
        ORDER BY AVG(duration_seconds) DESC
    ) AS AHT_rank
FROM
    vw_combined_prod_table
GROUP BY
    activity_name;

-- activity ranking by productive_hours
SELECT
    activity_name,
    ROUND(SUM(duration_seconds)::NUMERIC / 3600, 2) AS productive_hours,
    RANK() OVER (
        ORDER BY SUM(duration_seconds)::NUMERIC / 3600 DESC
    ) AS productive_hours_rank
FROM
    vw_combined_prod_table
GROUP BY
    activity_name;

-- team ranking by task_volume
SELECT
    team,
    COUNT(*) AS task_volume,
    RANK() OVER (
        ORDER BY COUNT(*) DESC
    ) AS task_volume_rank
FROM
    vw_combined_prod_table
GROUP BY
    team;


