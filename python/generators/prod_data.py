import datetime
import random

import pandas as pd
from faker import Faker

EMPLOYEE_LIST_CSV_PATH = "data/generated/employee_list.csv"
ACTIVITIES_LIST_CSV_PATH = "data/generated/activities_list.csv"
OUTPUT_PATH = "data/generated/prod_data.csv"
START_DATE = datetime.datetime(2025, 1, 1)
END_DATE = datetime.datetime(2025, 12, 31)
SHIFT_START = datetime.time(9, 0, 0)
SHIFT_END = datetime.time(18, 0, 0)

random.seed(67)
Faker.seed(67)
fake = Faker()


employee_df = pd.read_csv(EMPLOYEE_LIST_CSV_PATH)
activities_df = pd.read_csv(ACTIVITIES_LIST_CSV_PATH)

agents_df = employee_df[employee_df["role"] == "Agent"]
auditors_df = employee_df[employee_df["role"] == "Auditor"]
managers_df = employee_df[employee_df["role"] == "Manager"]

activities_dict = activities_df.set_index("activity_name")["activity_id"].to_dict()

team_mapping = {
    "Team A": {
        activities_dict["scanned_docs"]: 0.85,
        activities_dict["data_entry"]: 0.15,
    },
    "Team B": {
        activities_dict["data_entry"]: 0.85,
        activities_dict["scanned_docs"]: 0.15,
    },
    "Team C": {
        activities_dict["exceptions_processing"]: 0.85,
        activities_dict["expiring_lines"]: 0.15,
    },
    "Team D": {
        activities_dict["exceptions_processing"]: 0.15,
        activities_dict["expiring_lines"]: 0.85,
    },
}

agnt_dur_mapping = {
    activities_dict["scanned_docs"]: (120, 180),
    activities_dict["data_entry"]: (180, 300),
    activities_dict["exceptions_processing"]: (300, 600),
    activities_dict["expiring_lines"]: (600, 900),
}

audit_dur_mapping = {
    activities_dict["scanned_docs"]: (60, 120),
    activities_dict["data_entry"]: (120, 180),
    activities_dict["exceptions_processing"]: (180, 300),
    activities_dict["expiring_lines"]: (300, 360),
}

activities_to_audit = [
    activities_dict[act]
    for act in ["scanned_docs", "data_entry", "exceptions_processing", "expiring_lines"]
]

activities_to_escalate = [
    activities_dict[act] for act in ["exceptions_processing", "expiring_lines"]
]

manager_mapping = managers_df.set_index("team")["employee_id"].to_dict()

problematic_employees_per_team = []
for team in team_mapping:
    team_agents = list(agents_df[agents_df["team"] == team]["employee_id"])
    problematic_employees_per_team.extend(
        random.sample(team_agents, random.randint(1, 3))
    )
problematic_employees_per_team.extend(
    random.sample(list(auditors_df["employee_id"]), random.randint(1, 3))
)

prod_data_rows = []


def get_emp_perf_factor(tenure_in_months):
    base_factor = random.uniform(0.8, 1.2)
    if tenure_in_months < 3:
        return base_factor * random.uniform(1.3, 1.5)
    if tenure_in_months < 12:
        return base_factor * random.uniform(1.1, 1.3)
    return base_factor


def get_emp_tenure(joining_date, current_date):
    return (
        pd.to_datetime(current_date).to_period("M")
        - pd.to_datetime(joining_date).to_period("M")
    ).n


def create_agent_task(activity, emp_id, perf_factor, current_timestamp):
    duration_range = agnt_dur_mapping[activity]
    base_duration = random.randint(duration_range[0], duration_range[1])
    final_duration = int(base_duration * perf_factor)
    task_end_dt = pd.to_timedelta(final_duration, unit="s")
    abrt_probability = 0.5 if emp_id in problematic_employees_per_team else 0.1

    return {
        "task_id": fake.unique.uuid4(),
        "user_id": emp_id,
        "activity_id": activity,
        "task_start": current_timestamp,
        "task_end": current_timestamp + task_end_dt,
        "exit_cd": "ABRT" if random.random() <= abrt_probability else "RSLD",
    }


for dt in pd.date_range(start=START_DATE, end=END_DATE):
    if dt.dayofweek >= 5:
        continue
    for row in agents_df.itertuples(index=False):
        emp_team = str(row.team)
        skills_dict = team_mapping[emp_team]
        pop = list(skills_dict.keys())
        weights = list(skills_dict.values())
        shift_start_dt = dt.replace(hour=SHIFT_START.hour, minute=SHIFT_START.minute)
        shift_end_dt = dt.replace(hour=SHIFT_END.hour, minute=SHIFT_END.minute)
        break_hr = random.randint(12, 14)
        break_min = random.randint(0, 59)
        break_start_dt = dt.replace(hour=break_hr, minute=break_min, second=0)
        current_time_dt = shift_start_dt
        break_taken = False
        tenure = get_emp_tenure(row.date_of_joining, current_time_dt.date())
        performance_factor = get_emp_perf_factor(tenure)

        while current_time_dt < shift_end_dt:
            if not break_taken and current_time_dt >= break_start_dt:
                break_end_dt = current_time_dt + datetime.timedelta(minutes=60)
                current_time_dt = break_end_dt
                break_taken = True
            chosen_activity = random.choices(pop, weights=weights, k=1)[0]
            task_details = create_agent_task(
                activity=chosen_activity,
                emp_id=row.employee_id,
                perf_factor=performance_factor,
                current_timestamp=current_time_dt,
            )
            prod_data_rows.append(task_details)

            if chosen_activity in activities_to_escalate:
                if random.random() < 0.01 and task_details["exit_cd"] == "RSLD":
                    # TODO: create sup review
                    pass
            if chosen_activity in activities_to_audit:
                if random.random() < 0.3 and task_details["exit_cd"] == "RSLD":
                    # TODO: create audit task
                    pass

            current_time_dt = task_details["task_end"]

prod_data_df = pd.DataFrame(prod_data_rows)
print(len(prod_data_df))
print(prod_data_df.head())
print(prod_data_df["activity_id"].value_counts())
print(prod_data_df["exit_cd"].value_counts(normalize=True))
prod_data_df.to_csv(OUTPUT_PATH)
