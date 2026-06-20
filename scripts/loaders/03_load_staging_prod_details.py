from pathlib import Path

from scripts.utils.dataloader import DataLoader

CSV_FOLDER = Path("data/prod")
SCHEMA_NAME = "staging"
TABLE_NAME = "production_details"


def main():
    loader = DataLoader()
    csv_files = sorted(list(CSV_FOLDER.glob("*.csv")))
    for ind, file in enumerate(csv_files):
        prod_df = loader.load_csv(file)
        loader.load_sql(
            df=prod_df,
            schema_name=SCHEMA_NAME,
            table_name=TABLE_NAME,
            should_clear_table=ind == 0,
        )


if __name__ == "__main__":
    main()
