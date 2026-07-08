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
    ROUND(SUM(duration_seconds)::NUMERIC / 3600, 2) AS productive_hours,
    COUNT(*) FILTER(WHERE exit_cd = 'ABRT') AS abort_volume,
    ROUND(
        COUNT(task_id)::NUMERIC / (SUM(duration_seconds)::NUMERIC / 3600)
    , 2) AS tasks_per_hour,
    ROUND(AVG(duration_seconds), 2) AS average_handling_time,
    ROUND((
        COUNT(*) FILTER(WHERE exit_cd = 'ABRT')::NUMERIC / COUNT(*)
    ) * 100, 2) AS abort_rate,
    COUNT(DISTINCT task_date) AS working_days_cnt,
    COUNT(task_id) FILTER(WHERE audit_status = 'audited') AS audited_tasks,
    COUNT(task_id) FILTER(WHERE escalation_status = 'escalated') AS escalated_tasks
FROM
    vw_combined_prod_table
GROUP BY
    employee_id;