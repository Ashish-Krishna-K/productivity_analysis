CREATE OR REPLACE VIEW vw_audited_tasks AS 
SELECT
    *
FROM
    vw_combined_prod_table
WHERE
    audit_status = 'audited';
