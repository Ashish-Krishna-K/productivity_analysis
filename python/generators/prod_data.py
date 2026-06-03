import datetime
import random
from collections import deque
from pathlib import Path

import pandas as pd
from faker import Faker

EMPLOYEE_LIST_CSV_PATH = "data/generated/employee_list.csv"
ACTIVITIES_LIST_CSV_PATH = "data/generated/activities_list.csv"
OUTPUT_FOLDER_PATH = Path("data/generated/prod")
VALIDATION_FOLDER_PATH = Path("data/generated/validation_metrics")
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

manager_mapping = {
    team: list(managers_df[managers_df["team"] == team]["employee_id"])
    for team in team_mapping
}

problematic_employees_per_team = set()
for team in team_mapping:
    team_agents = list(agents_df[agents_df["team"] == team]["employee_id"])
    problematic_employees_per_team.update(
        random.sample(team_agents, random.randint(1, 3))
    )
problematic_employees_per_team.update(
    random.sample(list(auditors_df["employee_id"]), random.randint(1, 3))
)

audit_review_id = activities_dict["audit_review"]
supervisor_review_id = activities_dict["supervisor_review"]

OUTPUT_FOLDER_PATH.mkdir(parents=True, exist_ok=True)
VALIDATION_FOLDER_PATH.mkdir(parents=True, exist_ok=True)

# -------------------------------------------------------------------------- #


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


def create_agent_task(act_id, agent_id, perf_factor, current_timestamp):
    duration_range = agnt_dur_mapping[act_id]
    base_duration = random.randint(duration_range[0], duration_range[1])
    final_duration = int(base_duration * perf_factor)
    task_end_dt = pd.to_timedelta(final_duration, unit="s")
    abrt_probability = 0.2 if agent_id in problematic_employees_per_team else 0.05

    return {
        "task_id": fake.unique.bothify(text="TSK########"),
        "user_id": agent_id,
        "activity_id": act_id,
        "task_start": current_timestamp,
        "task_end": current_timestamp + task_end_dt,
        "exit_cd": "ABRT" if random.random() <= abrt_probability else "RSLD",
    }


def create_audit_task(auditor_id, act_id, perf_factor, task):
    duration_range = audit_dur_mapping[task["activity_id"]]
    base_duration = random.randint(duration_range[0], duration_range[1])
    final_duration = int(base_duration * perf_factor)
    task_start_dt = task["task_end"] + pd.to_timedelta(random.randint(5, 10), unit="m")
    task_end_delta = pd.to_timedelta(final_duration, unit="s")
    abrt_probability = 0.15 if auditor_id in problematic_employees_per_team else 0.01

    return {
        "task_id": task["task_id"],
        "user_id": auditor_id,
        "activity_id": act_id,
        "task_start": task_start_dt,
        "task_end": task_start_dt + task_end_delta,
        "exit_cd": "ABRT" if random.random() <= abrt_probability else "RSLD",
    }


def create_supervisor_task(manager_id, task, act_id):
    task_duration = random.randint(30, 45)
    task_start_dt = task["task_end"] + pd.to_timedelta(random.randint(5, 10), unit="m")
    task_end_delta = pd.to_timedelta(task_duration, unit="m")

    return {
        "task_id": task["task_id"],
        "user_id": manager_id,
        "activity_id": act_id,
        "task_start": task_start_dt,
        "task_end": task_start_dt + task_end_delta,
        "exit_cd": "RSLD",
    }


def set_auditor_perf_factor(df, current_dt):
    perf_factor_map = {}
    for auditor_row in df.itertuples(index=False):
        auditor_tenure = get_emp_tenure(auditor_row.date_of_joining, current_dt.date())
        perf_factor_map[auditor_row.employee_id] = get_emp_perf_factor(auditor_tenure)
    return perf_factor_map


for dt in pd.date_range(start=START_DATE, end=END_DATE):
    if dt.dayofweek >= 5:
        continue
    auditor_perf_factor_map = set_auditor_perf_factor(auditors_df, dt)
    output_path = OUTPUT_FOLDER_PATH / f"{dt.strftime('%Y-%m-%d')}.csv"
    auditor_queue = deque(auditors_df["employee_id"])
    daily_tasks = []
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
            agent_task = create_agent_task(
                act_id=chosen_activity,
                agent_id=row.employee_id,
                perf_factor=performance_factor,
                current_timestamp=current_time_dt,
            )
            daily_tasks.append(agent_task)
            current_time_dt = agent_task["task_end"]

            if chosen_activity in activities_to_escalate:
                if random.random() < 0.01 and agent_task["exit_cd"] == "RSLD":
                    selected_manager = random.choice(manager_mapping[emp_team])
                    sup_task = create_supervisor_task(
                        manager_id=selected_manager,
                        task=agent_task,
                        act_id=supervisor_review_id,
                    )
                    daily_tasks.append(sup_task)
            if chosen_activity in activities_to_audit:
                if random.random() < 0.3 and agent_task["exit_cd"] == "RSLD":
                    selected_auditor = auditor_queue.popleft()
                    audit_task = create_audit_task(
                        auditor_id=selected_auditor,
                        act_id=audit_review_id,
                        perf_factor=auditor_perf_factor_map[selected_auditor],
                        task=agent_task,
                    )
                    auditor_queue.append(selected_auditor)
                    daily_tasks.append(audit_task)

    daily_tasks_df = pd.DataFrame(daily_tasks)
    daily_tasks_df.to_csv(output_path, index=False)
    daily_folder = VALIDATION_FOLDER_PATH / f"{dt.strftime('%Y-%m-%d')}"
    daily_folder.mkdir(parents=True, exist_ok=True)
    act_dist_path = daily_folder / "activity_distribution.csv"
    ext_dist_path = daily_folder / "exit_cd_distribution.csv"
    act_counts_path = daily_folder / "activity_counts.csv"
    daily_tasks_df["activity_id"].value_counts(normalize=True).to_csv(act_dist_path)
    daily_tasks_df["exit_cd"].value_counts(normalize=True).to_csv(ext_dist_path)
    daily_tasks_df["activity_id"].value_counts().to_csv(act_counts_path)
