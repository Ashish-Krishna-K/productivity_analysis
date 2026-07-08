TRUNCATE TABLE warehouse.fact_production;

WITH audit_tasks AS (
    SELECT
        DISTINCT task_id
    FROM
        staging.production_details
    WHERE
        activity_id = 'ACT006'
), escalated_tasks AS (
    SELECT
        DISTINCT task_id
    FROM
        staging.production_details
    WHERE
        activity_id = 'ACT005'
)
INSERT INTO warehouse.fact_production (
    task_id,
    user_id,
    activity_id,
    task_start,
    task_end,
    exit_cd,
    task_date,
    duration_seconds,
    audit_status,
    escalation_status
)
SELECT
    p.task_id,
    p.user_id,
    p.activity_id,
    p.task_start,
    p.task_end,
    p.exit_cd,
    DATE(p.task_start) AS task_date,
    EXTRACT(
        EPOCH FROM (p.task_end - p.task_start)
    )::INTEGER AS duration_seconds,
    CASE
        WHEN
            a.task_id IS NOT NULL
        THEN
            'audited'
        ELSE
            'not_audited'
    END AS audit_status,
    CASE
        WHEN
            e.task_id IS NOT NULL
        THEN
            'escalated'
        ELSE
            'not_escalated'
    END AS escalation_status
FROM
    staging.production_details p
LEFT JOIN
    audit_tasks a
ON
    a.task_id = p.task_id
LEFT JOIN
    escalated_tasks e
ON
    e.task_id = p.task_id
ORDER BY
    task_date;