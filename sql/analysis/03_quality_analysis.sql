-- total audit volume and audit rate
SELECT
    COUNT(*) FILTER(WHERE queue_type = 'audit') AS audit_volume,
    ROUND(
        (COUNT(*) FILTER(WHERE queue_type = 'audit')::NUMERIC / COUNT(*)) * 100
    , 2) as audit_rate
FROM
    vw_combined_prod_table;

-- total abort volume and abort rate
SELECT
    COUNT(*) FILTER(WHERE exit_cd = 'ABRT') AS abort_volume,
    ROUND(
        (COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)) * 100
    , 2) AS abort_rate
FROM
    vw_combined_prod_table;

-- audit volume and audit rate by month
SELECT
    year,
    month_num,
    month_name,
    COUNT(*) FILTER(WHERE queue_type = 'audit') AS audit_volume,
    ROUND(
        (COUNT(*) FILTER(WHERE queue_type = 'audit')::NUMERIC / COUNT(*)) * 100
    , 2) as audit_rate
FROM
    vw_combined_prod_table
GROUP BY
    year,
    month_num,
    month_name
ORDER BY
    year,
    month_num;

-- volume handled by each auditor
SELECT
    employee_id,
    MIN(employee_name) AS employee_name,
    COUNT(*) FILTER(WHERE queue_type = 'audit') AS audit_volume
FROM
    vw_combined_prod_table
WHERE
    role = 'Auditor'
GROUP BY
    employee_id
ORDER BY
    audit_volume DESC;

-- abort rate by employee
SELECT
    employee_id,
    MIN(employee_name) AS employee_name,
    ROUND(
        (COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)) * 100
    , 2) AS abort_rate
FROM
    vw_combined_prod_table
GROUP BY
    employee_id
HAVING
    COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*) > 0
ORDER BY
    abort_rate DESC;

-- abort volume and abort rate by month
SELECT
    year,
    month_num,
    month_name,
    COUNT(*) FILTER(WHERE exit_cd = 'ABRT') AS abort_volume,
    ROUND(
        (COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)) * 100
    , 2) AS abort_rate
FROM
    vw_combined_prod_table
GROUP BY
    year,
    month_num,
    month_name
ORDER BY
    year,
    month_num;

-- abort volume and rate by activity
SELECT 
    activity_name,
    COUNT(*) FILTER(WHERE exit_cd = 'ABRT') AS abort_volume,
    ROUND(
        COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)
    , 2) * 100 AS abort_rate
FROM
    vw_combined_prod_table
GROUP BY
    activity_name
ORDER BY
    abort_volume DESC;

-- abort volume and abort rate by team
SELECT
    team,
    COUNT(*) FILTER(WHERE exit_cd = 'ABRT') AS abort_volume,
    ROUND(
        (COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)) * 100
    , 2) AS abort_rate
FROM
    vw_combined_prod_table
GROUP BY
    team
ORDER BY
    abort_rate DESC;

-- audit volume by team
WITH audited_tasks AS (
    SELECT 
        *
    FROM
        vw_combined_prod_table
    WHERE
        audit_status = 'audited'
)
SELECT
    team,
    COUNT(*) AS volume_of_tasks_audited
FROM
    audited_tasks
GROUP BY
    team
ORDER BY
    volume_of_tasks_audited DESC;

-- audit volume by activity
WITH audited_tasks AS (
    SELECT 
        *
    FROM
        vw_combined_prod_table
    WHERE
        audit_status = 'audited'
)
SELECT
    activity_name,
    COUNT(*) AS volume_of_tasks_audited
FROM
    audited_tasks
GROUP BY
    activity_name
ORDER BY
    volume_of_tasks_audited DESC;
