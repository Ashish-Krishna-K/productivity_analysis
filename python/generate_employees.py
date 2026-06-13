import datetime
import random

import pandas as pd
from faker import Faker

MANAGER_COUNT = 20
AGENT_START = datetime.date(2024, 1, 1)
AGENT_END = datetime.date(2025, 12, 31)
TRAINER_AND_AUDITOR_START = datetime.date(2022, 1, 1)
TRAINER_AND_AUDITOR_END = datetime.date(2024, 12, 31)
MANAGER_START = datetime.date(2020, 1, 1)
MANAGER_END = datetime.date(2021, 12, 31)
OUTPUT_PATH = "data/generated/employee_list.csv"


class EmployeeGenerator:
    headers = [
        "employee_id",
        "first_name",
        "last_name",
        "location",
        "role",
        "date_of_joining",
        "manager_id",
        "department",
        "team",
    ]

    # Generic manager_id for all managers
    ops_id = "AE0001"

    roles = ["Agent", "Trainer", "Auditor", "Manager"]
    departments = ["Operations", "Training", "Quality"]
    teams = [
        "Team A",
        "Team B",
        "Team C",
        "Team D",
        "Training",
        "Quality",
        "Leadership",
    ]

    def __init__(self, locations_count):
        self.fake = Faker()
        self.locations = [self.fake.city() for _ in range(locations_count)]
        # counter used for employee_id
        self.id_increment = 2

    def _randomize_team_sizes(self, count):
        teams = EmployeeGenerator.teams[:4]

        base = count // len(teams)
        rem = count % len(teams)

        team_sizes = {team: base for team in teams}
        for team in teams[:rem]:
            team_sizes[team] += 1

        for _ in range(random.randint(1, 3)):
            donor = random.choice(teams)
            receiver = random.choice(teams)

            if donor == receiver:
                continue

            if team_sizes[donor] > 2:
                team_sizes[donor] -= 1
                team_sizes[receiver] += 1

        return team_sizes

    def generate_managers(self, count, start_date, end_date):
        managers_list = []
        # training manager
        managers_list.append(
            {
                "employee_id": f"AE{str(self.id_increment).zfill(4)}",
                "first_name": self.fake.first_name(),
                "last_name": self.fake.last_name(),
                "location": random.choice(self.locations),
                "role": "Manager",
                "date_of_joining": self.fake.date_between(start_date, end_date),
                "manager_id": self.ops_id,
                "department": "Training",
                "team": "Training",
            }
        )
        self.id_increment += 1
        # quality manager
        managers_list.append(
            {
                "employee_id": f"AE{str(self.id_increment).zfill(4)}",
                "first_name": self.fake.first_name(),
                "last_name": self.fake.last_name(),
                "location": random.choice(self.locations),
                "role": "Manager",
                "date_of_joining": self.fake.date_between(start_date, end_date),
                "manager_id": self.ops_id,
                "department": "Quality",
                "team": "Quality",
            }
        )
        self.id_increment += 1
        # operations department managers
        rand_team_sizes = self._randomize_team_sizes(count - 2)
        teams_list = [
            team for team, size in rand_team_sizes.items() for _ in range(size)
        ]
        random.shuffle(teams_list)
        for team in teams_list:
            managers_list.append(
                {
                    "employee_id": f"AE{str(self.id_increment).zfill(4)}",
                    "first_name": self.fake.first_name(),
                    "last_name": self.fake.last_name(),
                    "location": random.choice(self.locations),
                    "role": "Manager",
                    "date_of_joining": self.fake.date_between(start_date, end_date),
                    "manager_id": self.ops_id,
                    "department": "Operations",
                    "team": team,
                }
            )
            self.id_increment += 1
        return managers_list

    def generate_trainers(self, count, manager, start_date, end_date):
        trainers_list = []
        for _ in range(count - 1):
            trainers_list.append(
                {
                    "employee_id": f"AE{str(self.id_increment).zfill(4)}",
                    "first_name": self.fake.first_name(),
                    "last_name": self.fake.last_name(),
                    "location": random.choice(self.locations),
                    "role": "Trainer",
                    "date_of_joining": self.fake.date_between(start_date, end_date),
                    "manager_id": manager["employee_id"],
                    "department": manager["department"],
                    "team": manager["team"],
                }
            )
            self.id_increment += 1
        return trainers_list

    def generate_auditors(self, count, manager, start_date, end_date):
        auditors_list = []
        for _ in range(count - 1):
            auditors_list.append(
                {
                    "employee_id": f"AE{str(self.id_increment).zfill(4)}",
                    "first_name": self.fake.first_name(),
                    "last_name": self.fake.last_name(),
                    "location": random.choice(self.locations),
                    "role": "Auditor",
                    "date_of_joining": self.fake.date_between(start_date, end_date),
                    "manager_id": manager["employee_id"],
                    "department": manager["department"],
                    "team": manager["team"],
                }
            )
            self.id_increment += 1
        return auditors_list

    def generate_agents(self, count, manager_list, start_date, end_date):
        agents_list = []
        for manager in manager_list:
            for _ in range(count - 1):
                agents_list.append(
                    {
                        "employee_id": f"AE{str(self.id_increment).zfill(4)}",
                        "first_name": self.fake.first_name(),
                        "last_name": self.fake.last_name(),
                        "location": random.choice(self.locations),
                        "role": "Agent",
                        "date_of_joining": self.fake.date_between(start_date, end_date),
                        "manager_id": manager["employee_id"],
                        "department": manager["department"],
                        "team": manager["team"],
                    }
                )
                self.id_increment += 1
        return agents_list


generator = EmployeeGenerator(locations_count=2)
all_managers = generator.generate_managers(
    count=MANAGER_COUNT, start_date=MANAGER_START, end_date=MANAGER_END
)
training_manager, quality_manager, *team_leads = all_managers

final_emp_list = (
    all_managers
    + generator.generate_trainers(
        count=5,
        start_date=TRAINER_AND_AUDITOR_START,
        end_date=TRAINER_AND_AUDITOR_END,
        manager=training_manager,
    )
    + generator.generate_auditors(
        count=10,
        start_date=TRAINER_AND_AUDITOR_START,
        end_date=TRAINER_AND_AUDITOR_END,
        manager=quality_manager,
    )
    + generator.generate_agents(
        count=15,
        start_date=AGENT_START,
        end_date=AGENT_END,
        manager_list=team_leads,
    )
)

emp_df = pd.DataFrame(final_emp_list)
emp_df.to_csv(OUTPUT_PATH, index=False)
