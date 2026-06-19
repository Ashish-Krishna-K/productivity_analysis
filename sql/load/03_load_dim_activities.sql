INSERT INTO warehouse.dim_activities (
    activity_id,
    activity_name,
    activity_group,
    queue_type
)
SELECT
    activity_id,
    activity_name,
    activity_group,
    (
        CASE
            WHEN
                activity_name = 'audit_review'
            THEN
                'audit'
            WHEN
                activity_name = 'supervisor_review'
            THEN
                'escalation'
            ELSE
                'processing'
        END
    ) AS queue_type
FROM
    staging.activity_details
ON CONFLICT(activity_id)
DO NOTHING;