CREATE TABLE IF NOT EXISTS staging.employee_details (
    employee_id TEXT PRIMARY KEY,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    location TEXT NOT NULL,
    role TEXT NOT NULL,
    date_of_joining DATE NOT NULL,
    manager_id TEXT NOT NULL,
    department TEXT NOT NULL,
    team TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS staging.activity_details (
    activity_id TEXT PRIMARY KEY,
    activity_name TEXT UNIQUE NOT NULL,
    activity_group TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS staging.production_details (
    task_id TEXT NOT NULL,
    user_id TEXT NOT NULL,
    activity_id TEXT NOT NULL,
    task_start TIMESTAMP NOT NULL,
    task_end TIMESTAMP NOT NULL,
    exit_cd VARCHAR(4) NOT NULL
);
