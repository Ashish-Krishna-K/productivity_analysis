from sqlalchemy import URL, create_engine, text


class DBOperator:
    db_username = "reporting_analytics"
    db_password = "analysts@work247"
    db_host = "localhost"
    db_database = "employee_productivity"

    def __init__(self):
        url_obj = URL.create(
            drivername="postgresql+psycopg2",
            username=DBOperator.db_username,
            password=DBOperator.db_password,
            host=DBOperator.db_host,
            database=DBOperator.db_database,
        )
        self.engine = create_engine(url_obj)

    def get_engine(self):
        return self.engine

    def get_total_rows_in_table(self, schema_name, table_name):
        query = text(f"SELECT COUNT(*) AS total_rows FROM {schema_name}.{table_name}")
        with self.engine.connect() as conn:
            result = conn.execute(query)
            return result.scalar_one_or_none()

    def clear_table(self, schema_name, table_name):
        query = text(f"TRUNCATE TABLE {schema_name}.{table_name}")
        with self.engine.connect() as conn:
            conn.execute(query)
            conn.commit()
