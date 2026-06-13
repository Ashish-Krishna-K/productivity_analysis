import datetime

import pandas as pd

START_DATE = datetime.date(2025, 1, 1)
END_DATE = datetime.date(2025, 12, 31)
OUTPUT_PATH = "data/generated/dates.csv"

date_df = pd.DataFrame({"date": pd.date_range(start=START_DATE, end=END_DATE)})

print(date_df.head())
date_df.to_csv(OUTPUT_PATH, index=False)
