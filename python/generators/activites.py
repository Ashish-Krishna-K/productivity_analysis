import pandas as pd

OUTPUT_PATH = "data/generated/activities_list.csv"

activities_list = [
    {
        "activity_id": "ACT001",
        "activity_name": "scanned_docs",
        "activity_group": "processing",
    },
    {
        "activity_id": "ACT002",
        "activity_name": "data_entry",
        "activity_group": "processing",
    },
    {
        "activity_id": "ACT003",
        "activity_name": "exceptions_processing",
        "activity_group": "exception_handling",
    },
    {
        "activity_id": "ACT004",
        "activity_name": "expiring_lines",
        "activity_group": "exception_handling",
    },
    {
        "activity_id": "ACT005",
        "activity_name": "supervisor_review",
        "activity_group": "escalations",
    },
    {
        "activity_id": "ACT006",
        "activity_name": "audit_review",
        "activity_group": "quality",
    },
]

activities_df = pd.DataFrame(activities_list)
activities_df.to_csv(OUTPUT_PATH, index=False)
