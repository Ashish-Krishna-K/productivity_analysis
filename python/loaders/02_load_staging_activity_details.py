from python.utils.dataloader import DataLoader

CSV_PATH = "data/activities_list.csv"
SCHEMA_NAME = "staging"
TABLE_NAME = "activity_details"


def main():
    loader = DataLoader()
    act_df = loader.load_csv(CSV_PATH)
    print(f"rows read: {len(act_df)}")
    rows_written = loader.load_sql(act_df, SCHEMA_NAME, TABLE_NAME)
    print(f"rows written: {rows_written}")


if __name__ == "__main__":
    main()
