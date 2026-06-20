import pandas as pd

from scripts.utils.db_ops import DBOperator


class DataLoader:
    def __init__(self):
        self.db = DBOperator()

    def load_csv(self, csv_path):
        return pd.read_csv(csv_path)

    def load_sql(self, df, schema_name, table_name, should_clear_table):
        if should_clear_table:
            self.db.clear_table(schema_name, table_name)
        df.to_sql(
            table_name,
            schema=schema_name,
            con=self.db.get_engine(),
            if_exists="append",
            index=False,
        )
        return self.db.get_total_rows_in_table(schema_name, table_name)
