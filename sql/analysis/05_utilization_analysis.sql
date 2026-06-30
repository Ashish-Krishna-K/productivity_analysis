-- agent utilization
SELECT
    ROUND(
        (
            SUM(productive_hours) / 
            SUM(working_days_cnt * 8)
        ) * 100
    , 2) AS agent_utilization
FROM
    vw_emp_metrics
WHERE
    role = 'Agent';

-- utilization by team
SELECT
    team,
    ROUND(
        (
            SUM(productive_hours) / 
            SUM(working_days_cnt * 8)
        ) * 100
    , 2) AS utilization
FROM
    vw_emp_metrics
WHERE
    role = 'Agent'
GROUP BY
    team;

-- auditors utilization
SELECT
    ROUND( 
        (
            SUM(productive_hours) / 
            SUM(working_days_cnt * 8)
        ) * 100
    , 2) AS auditor_utilization
FROM
    vw_emp_metrics
WHERE
    role = 'Auditor';

-- managers utilization
SELECT
    ROUND( 
        (
            SUM(productive_hours) / 
            SUM(working_days_cnt * 8)
        ) * 100
    , 2) AS manager_utilization
FROM
    vw_emp_metrics
WHERE
    role = 'Manager';

-- productive hours and utilization by agent
SELECT
    employee_name,
    SUM(productive_hours) AS productive_hours,
    ROUND( 
        (
            SUM(productive_hours) / 
            SUM(working_days_cnt * 8)
        ) * 100
    , 2) AS utilization
FROM
    vw_emp_metrics
WHERE
    role = 'Agent'
GROUP BY
    employee_name
ORDER BY
    productive_hours DESC;

-- productive hours and utilization by auditor
SELECT
    employee_name,
    SUM(productive_hours) AS productive_hours,
    ROUND( 
        (
            SUM(productive_hours) / 
            SUM(working_days_cnt * 8)
        ) * 100
    , 2) AS utilization
FROM
    vw_emp_metrics
WHERE
    role = 'Auditor'
GROUP BY
    employee_name
ORDER BY
    productive_hours DESC;

-- productive hours  and utilization by manager
SELECT
    employee_name,
    SUM(productive_hours) AS productive_hours,
    ROUND( 
        (
            SUM(productive_hours) / 
            SUM(working_days_cnt * 8)
        ) * 100
    , 2) AS utilization
FROM
    vw_emp_metrics
WHERE
    role = 'Manager'
GROUP BY
    employee_name
ORDER BY
    productive_hours DESC;

SELECT
    role,
    ROUND(
        AVG(
            productive_hours / working_days_cnt
        ),
        2
    ) AS avg_productive_hours_per_day
FROM
    vw_emp_metrics
GROUP BY
    role;