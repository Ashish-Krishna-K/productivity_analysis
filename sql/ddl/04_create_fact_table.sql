CREATE TABLE IF NOT EXISTS warehouse.fact_production (
    row_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    task_id TEXT NOT NULL,
    user_id TEXT NOT NULL,
    activity_id TEXT NOT NULL,
    task_start TIMESTAMP NOT NULL,
    task_end TIMESTAMP NOT NULL,
    exit_cd VARCHAR(4) NOT NULL,
    task_date DATE NOT NULL,
    duration_seconds INT NOT NULL,
    audit_status TEXT NOT NULL,
    escalation_status TEXT NOT NULL,

    FOREIGN KEY (task_date) REFERENCES warehouse.dim_dates(date),
    FOREIGN KEY (user_id) REFERENCES warehouse.dim_employees(employee_id),
    FOREIGN KEY (activity_id) REFERENCES warehouse.dim_activities(activity_id)
);


CREATE INDEX idx_fact_production_employees
ON warehouse.fact_production (user_id);

CREATE INDEX idx_fact_production_activities
ON warehouse.fact_production (activity_id);

CREATE INDEX idx_fact_production_dates
ON warehouse.fact_production (task_date);