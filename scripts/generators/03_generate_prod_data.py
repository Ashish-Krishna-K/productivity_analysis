"""
Synthetic production workflow data generator.

This script generates one year of simulated operational task data for a
document-processing environment. The generated dataset includes:

- Agent production tasks
- Audit review tasks
- Supervisor review tasks
- Employee performance variation based on tenure
- Team-specific activity distributions
- Employee break schedules
- Task abort behaviour
- Auditor and manager capacity constraints

Output is generated as one CSV file per business day, containing all tasks
created on that date.

The purpose of this dataset is to provide realistic data for analytics,
reporting, SQL, Power BI, dimensional modeling, and workflow analysis
portfolio projects.

Generation is deterministic through the use of a fixed random seed.

Future plans -
    1. Implement rework of backlog and abrt items
"""

import datetime
import random
from collections import deque
from pathlib import Path

import pandas as pd

# -------------------------------------------------------------------------- #
# Initialization
# -------------------------------------------------------------------------- #

# Init global constants
EMPLOYEE_LIST_CSV_PATH = "data/employee_list.csv"
ACTIVITIES_LIST_CSV_PATH = "data/activities_list.csv"
OUTPUT_FOLDER_PATH = Path("data/prod")
VALIDATION_FOLDER_PATH = Path("data/validation_metrics")

DATA_START_DATE = datetime.datetime(2025, 1, 1)
DATA_END_DATE = datetime.datetime(2025, 12, 31)
SHIFT_START = datetime.time(9, 0, 0)
SHIFT_END = datetime.time(18, 0, 0)

# set seed values to make the random data reproducible for debugging
random.seed(67)

# counter used to create task_id
global_task_id_counter = 1

# read csv files
employee_df = pd.read_csv(EMPLOYEE_LIST_CSV_PATH)
activities_df = pd.read_csv(ACTIVITIES_LIST_CSV_PATH)

# create intermediate dataframes
agent_teams = {"Team A", "Team B", "Team C", "Team D"}
agents_df = employee_df[employee_df["role"] == "Agent"]
auditors_df = employee_df[employee_df["role"] == "Auditor"]
managers_df = employee_df[
    (employee_df["role"] == "Manager") & (employee_df["team"].isin(agent_teams))
]

# mapping activity_name to it's activity_id
activities_dict = activities_df.set_index("activity_name")["activity_id"].to_dict()

# mapping the activities each agent of a team can process including the distribution
# probabilities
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

# mapping the potential proceessing duration by agents and auditors range for each
# activity
agnt_dur_mapping = {
    activities_dict["scanned_docs"]: (120, 180),
    activities_dict["data_entry"]: (180, 300),
    activities_dict["exceptions_processing"]: (300, 600),
    activities_dict["expiring_lines"]: (600, 900),
}
audit_dur_mapping = {
    activities_dict["scanned_docs"]: (30, 60),
    activities_dict["data_entry"]: (60, 120),
    activities_dict["exceptions_processing"]: (90, 180),
    activities_dict["expiring_lines"]: (150, 180),
}

# creating a list of activity_id of activities that can potentially be audited
activities_to_audit = [
    activities_dict[act]
    for act in ["scanned_docs", "data_entry", "exceptions_processing", "expiring_lines"]
]

# creating a list of activity_id of activities that can potentially be escalated for
# supervisor review
activities_to_escalate = [
    activities_dict[act] for act in ["exceptions_processing", "expiring_lines"]
]

# mapping a list of all managers handling each team
# team: list of manager ids
manager_mapping = {
    team: list(managers_df[managers_df["team"] == team]["employee_id"])
    for team in team_mapping
}

# randomly selecting a few employees each from the various teams to mark them as "problematic".
# Problematic employees will have elevated probability of aborting tasks
problematic_employees_per_team = set()
for team in team_mapping:
    team_agents = list(agents_df[agents_df["team"] == team]["employee_id"])
    problematic_employees_per_team.update(
        random.sample(team_agents, random.randint(1, 3))
    )
problematic_employees_per_team.update(
    random.sample(list(auditors_df["employee_id"]), random.randint(1, 3))
)

# extracting the acitivity id for audit_review and supervisor_review activities
audit_review_id = activities_dict["audit_review"]
supervisor_review_id = activities_dict["supervisor_review"]

# ensuring the folder for the outputs actually exist
OUTPUT_FOLDER_PATH.mkdir(parents=True, exist_ok=True)


# -------------------------------------------------------------------------- #
# Functions
# -------------------------------------------------------------------------- #


def get_emp_perf_factor(tenure_in_months):
    """
    Calculate an employee performance multiplier based on tenure.

    Lower-tenured employees receive a higher multiplier, resulting in
    longer processing times. Additional random variance is applied to
    simulate differences between employees.

    Args:
        tenure_in_months (int):
            Employee tenure in months.

    Returns:
        float:
            Performance multiplier applied to task durations.
    """
    base_factor = random.uniform(0.8, 1.2)
    if tenure_in_months < 3:
        # new agents, simulating a longer processing time
        return base_factor * random.uniform(1.3, 1.5)
    if tenure_in_months < 12:
        # mid-level agents, simulating a slightly elevated processing time
        return base_factor * random.uniform(1.1, 1.3)
    return base_factor


def get_emp_tenure(joining_date, current_date):
    """
    Calculate employee tenure in months.

    Args:
        joining_date:
            Employee joining date.

        current_date:
            Date on which tenure should be calculated.

    Returns:
        int:
            Number of completed months of tenure.
    """
    return (
        pd.to_datetime(current_date).to_period("M")
        - pd.to_datetime(joining_date).to_period("M")
    ).n


def create_agent_task(task_id_cntr, act_id, agent_id, perf_factor, current_timestamp):
    """
    Create a simulated production task performed by an agent.

    Task duration is determined by activity type and employee
    performance factor. Problematic employees have a higher
    probability of aborting tasks.

    Args:
        task_id_cntr (int):
            Unique task identifier counter.

        act_id (str):
            Activity identifier.

        agent_id (str):
            Agent employee identifier.

        perf_factor (float):
            Performance multiplier for the employee.

        current_timestamp:
            Task start timestamp.

    Returns:
        dict:
            Task record containing task metadata and outcome.
    """

    # simulating a random processing duration after applying a tenure based modifier
    duration_range = agnt_dur_mapping[act_id]
    base_duration = random.randint(duration_range[0], duration_range[1])
    final_duration = int(base_duration * perf_factor)

    task_end_dt = pd.to_timedelta(final_duration, unit="s")

    # Problematic employees will have an elevated abort rate of 10% while other employees
    # will have an abort rate of only 2%
    abrt_probability = 0.1 if agent_id in problematic_employees_per_team else 0.02

    return {
        "task_id": f"TSK{str(task_id_cntr).zfill(8)}",
        "user_id": agent_id,
        "activity_id": act_id,
        "task_start": current_timestamp,
        "task_end": current_timestamp + task_end_dt,
        "exit_cd": "ABRT" if random.random() <= abrt_probability else "RSLD",
    }


def create_audit_task(
    auditor_id, act_id, perf_factor, task, auditor_nxt_avail, requested_start
):
    """
    Create a simulated audit review task.

    Audit tasks are generated from completed production tasks.
    Auditor availability is respected to prevent overlapping work.

    Args:
        auditor_id (str):
            Assigned auditor.

        act_id (str):
            Audit activity identifier.

        perf_factor (float):
            Auditor performance multiplier.

        task (dict):
            Source production task.

        auditor_nxt_avail (dict):
            Mapping of auditor ID to next available timestamp.

        requested_start(timestamp):
            The timestamp at which the task arrived at the queue.

    Returns:
        dict:
            Audit task record.
    """

    # ensuring audit task will not begin while the auditor is currently engaged in an
    # audit
    actual_start = max(
        requested_start,
        auditor_nxt_avail[auditor_id],
    )

    duration_range = audit_dur_mapping[task["activity_id"]]
    base_duration = random.randint(duration_range[0], duration_range[1])
    final_duration = int(base_duration * perf_factor)

    task_end_delta = pd.to_timedelta(
        final_duration,
        unit="s",
    )
    actual_end = actual_start + task_end_delta
    auditor_nxt_avail[auditor_id] = actual_end

    # problematic auditors will have an elevated abort rate of 7.5% while other auditors will
    # have only 1% abort rate
    abrt_probability = 0.075 if auditor_id in problematic_employees_per_team else 0.01
    return {
        "task_id": task["task_id"],
        "user_id": auditor_id,
        "activity_id": act_id,
        "task_start": actual_start,
        "task_end": actual_end,
        "exit_cd": "ABRT" if random.random() <= abrt_probability else "RSLD",
    }


def create_supervisor_task(manager_id, task, act_id, man_nxt_avail, requested_start):
    """
    Create a simulated supervisor review task.

    Supervisor reviews represent escalated production items that require
    managerial attention. Manager availability is respected to prevent
    overlapping review assignments.

    Args:
        manager_id (str):
            Assigned manager.

        task (dict):
            Source production task.

        act_id (str):
            Supervisor review activity identifier.

        man_nxt_avail (dict):
            Mapping of manager ID to next available timestamp.

        requested_start(timestamp):
            The timestamp at which the task arrived at the queue.

    Returns:
        dict:
            Supervisor review task record.
    """

    # ensuring task will not begin while the manager is currently engaged with an escalation
    actual_start = max(
        requested_start,
        man_nxt_avail[manager_id],
    )

    duration_minutes = random.randint(30, 45)

    actual_end = actual_start + pd.to_timedelta(
        duration_minutes,
        unit="m",
    )
    man_nxt_avail[manager_id] = actual_end

    return {
        "task_id": task["task_id"],
        "user_id": manager_id,
        "activity_id": act_id,
        "task_start": actual_start,
        "task_end": actual_end,
        "exit_cd": "RSLD",
    }


def set_auditor_perf_factor(df, current_dt):
    """
    Generate performance multipliers for all auditors for a given day.

    Performance factors are calculated once per day to simulate daily
    performance variation while maintaining consistency across all
    tasks performed by the same auditor on that date.

    Args:
        df (pd.DataFrame):
            Auditor employee dataset.

        current_dt:
            Date being processed.

    Returns:
        dict:
            Mapping of auditor ID to performance multiplier.
    """

    perf_factor_map = {}
    for auditor_row in df.itertuples(index=False):
        auditor_tenure = get_emp_tenure(auditor_row.date_of_joining, current_dt.date())
        perf_factor_map[auditor_row.employee_id] = get_emp_perf_factor(auditor_tenure)
    return perf_factor_map


# -------------------------------------------------------------------------- #
# Main Data Generation Loop
# -------------------------------------------------------------------------- #

audit_backlog = []
escalation_backlog = []

for dt in pd.date_range(start=DATA_START_DATE, end=DATA_END_DATE):
    if dt.dayofweek >= 5:
        # Skip weekends
        continue

    shift_start_dt = dt.replace(hour=SHIFT_START.hour, minute=SHIFT_START.minute)
    shift_end_dt = dt.replace(hour=SHIFT_END.hour, minute=SHIFT_END.minute)

    # setting the auditor performance factor once a day ensures consistency while
    # simulating daily variance in performance
    auditor_perf_factor_map = set_auditor_perf_factor(auditors_df, dt)

    # tracking the next_available_time for the auditor to ensure a new task is not
    # started while the auditor is engaged with one task
    auditor_next_available = {
        auditor_id: shift_start_dt for auditor_id in auditors_df["employee_id"]
    }

    # tracking the next_available_time for the manager to ensure a new task is not
    # started while the manager is engaged with one task
    manager_next_available = {
        manager_id: shift_start_dt for manager_id in managers_df["employee_id"]
    }

    output_path = OUTPUT_FOLDER_PATH / f"{dt.strftime('%Y-%m-%d')}.csv"

    # creating a deque of auditor_ids to facilitate assigning tasks to auditors in
    # a round robin fashion
    auditor_queue = deque(auditors_df["employee_id"])

    # selecting a random escalation distribution of 1-2% for the day
    escalation_dist = random.uniform(0.01, 0.02)

    daily_tasks = []
    tasks_to_audit = []
    tasks_to_escalate = []

    for row in agents_df.itertuples(index=False):
        emp_team = str(row.team)

        # randomly picking one of the two activites this particular agent can
        # process based on team mapping
        skills_dict = team_mapping[emp_team]
        pop = list(skills_dict.keys())
        weights = list(skills_dict.values())

        # determining a random break start time between 12:00 and 14:00 hours
        break_taken = False
        break_hr = random.randint(12, 14)
        break_min = random.randint(0, 59)
        break_start_dt = dt.replace(hour=break_hr, minute=break_min, second=0)

        current_time_dt = shift_start_dt

        tenure = get_emp_tenure(row.date_of_joining, current_time_dt.date())
        performance_factor = get_emp_perf_factor(tenure)

        while current_time_dt < shift_end_dt:
            if not break_taken and current_time_dt >= break_start_dt:
                break_end_dt = current_time_dt + pd.to_timedelta(60, unit="m")
                current_time_dt = break_end_dt
                # tracking break status to ensure an agent won't end up with more
                # than 1 break
                break_taken = True

            chosen_activity = random.choices(pop, weights=weights, k=1)[0]

            agent_task = create_agent_task(
                task_id_cntr=global_task_id_counter,
                act_id=chosen_activity,
                agent_id=row.employee_id,
                perf_factor=performance_factor,
                current_timestamp=current_time_dt,
            )
            daily_tasks.append(agent_task)
            global_task_id_counter += 1

            # advancing the current_time to the task_end time
            current_time_dt = agent_task["task_end"]

            review_delay = pd.to_timedelta(random.randint(1, 5), unit="m")
            next_item = {
                "task": agent_task,
                "arrival_time": agent_task["task_end"] + review_delay,
            }

            if chosen_activity in activities_to_escalate:
                # only 1-2% of total processed volume in a day will be escalated
                # Aborted tasks will not get escalated
                if (
                    random.random() < escalation_dist
                    and agent_task["exit_cd"] == "RSLD"
                ):
                    tasks_to_escalate.append(next_item)
            if chosen_activity in activities_to_audit:
                # upto 30% of processed tasks will be audited
                # aborted tasks will not arrive in audit queue
                if random.random() < 0.3 and agent_task["exit_cd"] == "RSLD":
                    tasks_to_audit.append(next_item)

    tasks_to_audit.sort(key=lambda x: x["arrival_time"], reverse=True)
    tasks_to_escalate.sort(key=lambda x: x["arrival_time"], reverse=True)

    while len(tasks_to_audit) > 0:
        audit_item = tasks_to_audit.pop()
        task_to_audit = audit_item["task"]
        arrival_time = audit_item["arrival_time"]

        # selecting an auditor with the earliest next available time while ensuring
        # shift end boundary is respected
        selected_auditor = min(
            (
                auditor_id
                for auditor_id, available_dt in auditor_next_available.items()
                if available_dt < shift_end_dt
            ),
            key=lambda x: auditor_next_available[x],
            default=None,
        )
        if selected_auditor is None:
            audit_backlog.append(audit_item)
            continue

        audit_task = create_audit_task(
            auditor_id=selected_auditor,
            act_id=audit_review_id,
            perf_factor=auditor_perf_factor_map[selected_auditor],
            task=task_to_audit,
            auditor_nxt_avail=auditor_next_available,
            requested_start=arrival_time,
        )

        if audit_task is not None:
            daily_tasks.append(audit_task)

    while len(tasks_to_escalate) > 0:
        escalation_item = tasks_to_escalate.pop()
        escalated_task = escalation_item["task"]
        arrival_time = escalation_item["arrival_time"]

        # selecting a manager with the earliest next available time while ensuring
        # shift end boundary is respected
        selected_manager = min(
            (
                man_id
                for man_id, avail_dt in manager_next_available.items()
                if avail_dt < shift_end_dt
            ),
            key=lambda x: manager_next_available[x],
            default=None,
        )
        if selected_manager is None:
            escalation_backlog.append(escalation_item)
            continue

        sup_task = create_supervisor_task(
            manager_id=selected_manager,
            task=escalated_task,
            act_id=supervisor_review_id,
            man_nxt_avail=manager_next_available,
            requested_start=arrival_time,
        )
        if sup_task is not None:
            daily_tasks.append(sup_task)

    daily_tasks_df = pd.DataFrame(daily_tasks)
    daily_tasks_df.to_csv(output_path, index=False)

    # -------------------------------------------------------------------------- #
    # Optional Validation Outputs
    # -------------------------------------------------------------------------- #

    # Uncomment below lines for validation metrics

    # VALIDATION_FOLDER_PATH.mkdir(parents=True, exist_ok=True)
    # daily_folder = VALIDATION_FOLDER_PATH / f"{dt.strftime('%Y-%m-%d')}"
    # daily_folder.mkdir(parents=True, exist_ok=True)
    # act_dist_path = daily_folder / "activity_distribution.csv"
    # ext_dist_path = daily_folder / "exit_cd_distribution.csv"
    # act_counts_path = daily_folder / "activity_counts.csv"
    # daily_tasks_df["activity_id"].value_counts(normalize=True).to_csv(act_dist_path)
    # daily_tasks_df["exit_cd"].value_counts(normalize=True).to_csv(ext_dist_path)
    # daily_tasks_df["activity_id"].value_counts().to_csv(act_counts_path)
