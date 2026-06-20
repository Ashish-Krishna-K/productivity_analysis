from scripts.utils.dataloader import DataLoader

CSV_PATH = "data/employee_list.csv"
SCHEMA_NAME = "staging"
TABLE_NAME = "employee_details"


def main():
    loader = DataLoader()
    emp_df = loader.load_csv(CSV_PATH)
    print(f"rows read: {len(emp_df)}")
    rows_written = loader.load_sql(
        df=emp_df,
        schema_name=SCHEMA_NAME,
        table_name=TABLE_NAME,
        should_clear_table=True,
    )
    print(f"rows written: {rows_written}")


if __name__ == "__main__":
    main()
