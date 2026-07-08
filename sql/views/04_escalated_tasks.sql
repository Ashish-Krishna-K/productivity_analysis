CREATE OR REPLACE VIEW vw_escalated_tasks AS 
SELECT
    *
FROM
    vw_combined_prod_table
WHERE
    escalation_status = 'escalated';
