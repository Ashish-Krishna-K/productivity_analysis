INSERT INTO warehouse.dim_dates(
    date,
    year,
    month_num,
    day_of_week_num,
    quarter_num,
    week_num,
    month_name,
    month_year,
    day_of_week_name
)
SELECT
    d::date AS date,
    EXTRACT(YEAR FROM d) AS year,
    EXTRACT(MONTH FROM d) AS month_num,
    EXTRACT(ISODOW FROM d) AS day_of_week_num,
    EXTRACT(QUARTER FROM d) AS quarter_num,
    EXTRACT(WEEK FROM d) AS week_num,
    TO_CHAR(d, 'TMMonth') AS month_name,
    TO_CHAR(d, 'Mon-YYYY') AS month_year,
    TO_CHAR(d, 'TMDay') AS day_of_week_name
FROM
    generate_series(
        DATE '2025-01-01',
        DATE '2025-12-31',
        INTERVAL '1 day'
    ) AS d
ON CONFLICT(date)
DO NOTHING;
