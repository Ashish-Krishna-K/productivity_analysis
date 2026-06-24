CREATE OR REPLACE VIEW vw_emp_metrics AS
SELECT
    employee_id,
    MIN(employee_name) AS employee_name,
    MIN(location) AS location,
    MIN(role) AS role,
    MIN(date_of_joining) AS date_of_joining,
    MIN(department) AS department,
    MIN(team) AS team,
    COUNT(*) AS tasks_processed,
    SUM(duration_seconds)::NUMERIC / 3600 AS productive_hours,
    COUNT(*) FILTER(WHERE exit_cd = 'ABRT') AS abort_volume,
    (
        COUNT(task_id)::NUMERIC / (SUM(duration_seconds)::NUMERIC / 3600)
    ) AS tasks_per_hour,
    AVG(duration_seconds) AS average_handling_time,
    (
        COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)
    ) * 100 AS abort_rate,
    COUNT(DISTINCT task_date) AS working_days_cnt
FROM
    vw_combined_prod_table
GROUP BY
    employee_id;