CREATE OR REPLACE VIEW vw_escalated_tasks AS 
WITH escalation_tasks AS (
    SELECT 
        task_id
    FROM
        warehouse.fact_production
    WHERE
        activity_id = 'ACT005'
)
SELECT
    *
FROM
    vw_combined_prod_table
WHERE
    activity_id NOT IN ('ACT005', 'ACT006')
    AND
    task_id IN (SELECT task_id FROM escalation_tasks);
