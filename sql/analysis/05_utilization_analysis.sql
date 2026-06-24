-- total utilization excluding auditors and managers %
SELECT
    ROUND(
        (
            SUM(productive_hours) / 
            SUM(working_days_cnt * 8)
        ) * 100
    , 2) AS utilization
FROM
    vw_emp_metrics
WHERE
    role NOT IN ('Auditor', 'Manager');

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

-- productive hours by auditor
SELECT
    employee_name,
    productive_hours,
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
ORDER BY
    productive_hours DESC;

-- auditors by audits performed
SELECT
    employee_name,
    tasks_processed,
    RANK() OVER(ORDER BY tasks_processed DESC)
FROM
    vw_emp_metrics
WHERE
    role = 'Auditor';