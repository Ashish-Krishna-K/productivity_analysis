TRUNCATE TABLE warehouse.fact_production;

INSERT INTO warehouse.fact_production (
    task_id,
    user_id,
    activity_id,
    task_start,
    task_end,
    exit_cd,
    task_date,
    duration_seconds
)
SELECT
    task_id,
    user_id,
    activity_id,
    task_start,
    task_end,
    exit_cd,
    DATE(task_start) AS task_date,
    EXTRACT(
        EPOCH FROM (task_end - task_start)
    )::INTEGER AS duration_seconds
FROM
    staging.production_details;