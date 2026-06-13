CREATE TABLE IF NOT EXISTS warehouse.dim_dates (
    date DATE PRIMARY KEY,
    year INT NOT NULL,
    month_num INT NOT NULL,
    day_of_week_num INT NOT NULL,
    quarter_num INT NOT NULL,
    week_num INT NOT NULL,
    month_name TEXT NOT NULL,
    month_year TEXT NOT NULL,
    day_of_week_name TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS warehouse.dim_activities (
    activity_id TEXT PRIMARY KEY,
    activity_name TEXT UNIQUE NOT NULL,
    activity_group TEXT NOT NULL,
    queue_type TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS warehouse.dim_employees (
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
