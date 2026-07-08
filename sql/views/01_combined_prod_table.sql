CREATE OR REPLACE VIEW vw_combined_prod_table AS
SELECT
    p.row_id,
    p.task_id,
    p.task_start,
    p.task_end,
    p.exit_cd,
    p.task_date,
    p.duration_seconds,
    p.audit_status,
    p.escalation_status,
    a.activity_id,
    a.activity_name,
    a.activity_group,
    a.queue_type,
    d.date,
    d.year,
    d.month_num,
    d.month_name,
    d.month_year,
    e.employee_id,
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.role,
    e.team,
    e.location,
    e.date_of_joining,
    e.department,
    CASE
        WHEN
            EXTRACT(YEAR FROM AGE(p.task_date, e.date_of_joining)) * 12 +
            EXTRACT(MONTH FROM AGE(p.task_date, e.date_of_joining)) <= 3
        THEN
            'New'
        WHEN
            EXTRACT(YEAR FROM AGE(p.task_date, e.date_of_joining)) * 12 +
            EXTRACT(MONTH FROM AGE(p.task_date, e.date_of_joining)) <= 12
        THEN
            'Intermediate'
        ELSE
            'Experienced'
    END AS tenure_bucket
FROM    
    warehouse.fact_production p
JOIN
    warehouse.dim_activities a
USING
    (activity_id)
JOIN
    warehouse.dim_dates d
ON
    p.task_date = d.date
JOIN
    warehouse.dim_employees e
ON
    p.user_id = e.employee_id;
