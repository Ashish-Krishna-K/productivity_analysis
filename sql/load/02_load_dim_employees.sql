INSERT INTO warehouse.dim_employees (
    employee_id,
    first_name,
    last_name,
    location,
    role,
    date_of_joining,
    manager_id,
    department,
    team
)
SELECT
    employee_id,
    first_name,
    last_name,
    location,
    role,
    date_of_joining,
    manager_id,
    department,
    team   
FROM
    staging.employee_details
ON CONFLICT(employee_id)
DO UPDATE SET
    location = EXCLUDED.location,
    role = EXCLUDED.role,
    manager_id = EXCLUDED.manager_id,
    department = EXCLUDED.department,
    team = EXCLUDED.team;