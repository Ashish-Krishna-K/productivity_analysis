# Productivity Analysis

## Project Overview

### Business Problem

This project simulates a workforce analytics solution for a document-processing operation and demonstrates an end-to-end analytics workflow using Python, PostgreSQL, SQL, and Power BI.

The solution enables analysis of:

* Workforce productivity
* Employee performance
* Quality and audit outcomes
* Operational workload
* Escalation patterns
* Employee utilization

---

## Objectives

The primary objectives of this project are:

* Generate realistic workforce and production datasets.
* Design a dimensional data warehouse.
* Build SQL-based analytical datasets.
* Develop business KPIs and operational metrics.
* Create interactive Power BI dashboards.
* Demonstrate end-to-end Data Analytics skills.

---

## Tech Stack

### Data Generation

* Python
* Pandas
* Faker

### Data Warehouse

* PostgreSQL

### Analytics

* SQL
* DAX

### Visualization

* Power BI

### Version Control

* Git
* GitHub

---

## Project Architecture

![Project Architecture](/screenshots/productivity_analysis_architecture.png)

Synthetic Data Generation (Python)
→ PostgreSQL Staging Tables
→ Star Schema Warehouse
→ SQL Views
→ Power BI Semantic Model
→ Interactive Dashboards

---

## Dataset Overview

### Employee Dataset

Contains information such as:

* Employee ID
* Employee Name
* Team
* Manager
* Location
* Role
* Date of Joining
* Department

### Activity Dataset

Contains:

* Activity ID
* Activity Name
* Activity Group

### Production Dataset

Contains:

* Task ID
* Employee ID
* Activity ID
* Task Start Timestamp
* Task End Timestamp
* Exit Code

---

## Data Model

### Star Schema

#### Fact Table

* fact_production

#### Dimension Tables

* dim_dates
* dim_employees
* dim_activities

![Data Model](/screenshots/data_model_powerbi_model_view.png)

---

## ETL Process

### Data Generation

Python scripts generate:

* Employee master data
* Activity master data
* Daily production transactions
* Audit activities
* Escalation activities

### Data Loading

Data is loaded into PostgreSQL through staging tables and transformed into dimensional structures.

### Reporting Views

Business-ready reporting views were created to simplify analytical SQL and Power BI development.

Key views:

* vw_combined_prod_table
* vw_emp_metrics
* vw_audited_tasks
* vw_escalated_tasks

---

## KPI Definitions

### Productivity Metrics

#### Total Tasks Processed

Total number of task records processed.

#### Productive Hours

Total processing duration converted into hours.

#### Average Handling Time (AHT)

Average task processing duration.

#### Tasks Per Hour (PPH)

Tasks Processed ÷ Productive Hours

---

### Quality Metrics

#### Audit Volume

Number of audited tasks.

#### Audit Rate

Audit Volume ÷ Processing Volume

#### Abort Volume

Number of aborted tasks.

#### Abort Rate

Abort Volume ÷ Total Tasks Processed

---

### Operations Metrics

#### Escalation Volume

Number of escalated tasks.

#### Escalation Rate

Escalation Volume ÷ Eligible Processing Volume

---

### Utilization Metrics

#### Available Hours

Employee Count × Working Days × 8

#### Utilization %

Productive Hours ÷ Available Hours

---

## DAX Documentation

The DAX calculations used in the measures and calculated columns are documented here:

[DAX Documenation](/docs/dax_documentation.md)

## Dashboard Pages

### Executive Overview

Purpose:

Provide a high-level operational summary.

Key metrics:

* Total Tasks Processed
* PPH
* AHT
* Audit Rate
* Escalation Rate
* Abort Rate
* Utilization %

![Executive Overview](/screenshots/01_executive_overview.png)

---

### Employee Performance Analysis

Purpose:

Analyze employee productivity and performance.

Key metrics:

* PPH
* AHT
* Abort Rate
* Productive Hours
* Utilization %

![Agent Performance](/screenshots/02_agent_performance.png)

---

### Quality Analysis

Purpose:

Evaluate audit coverage and quality outcomes.

Key metrics:

* Audit Volume
* Audit Rate
* Abort Volume
* Abort Rate

![Quality Analysis](/screenshots/03_quality_analysis.png)

---

### Operations Analysis

Purpose:

Analyze workload distribution and escalation patterns.

Key metrics:

* Escalation Volume
* Escalation Rate
* AHT
* Productive Hours
* Average Tasks per Employee 

![Escalation Analysis](/screenshots/04_escalations_analysis.png)

---

### Utilization Analysis

Purpose:

Analyze workforce capacity and utilization.

Key metrics:

* Overall Utilization %
* Agent Utilization %
* Auditor Utilization %

![Utilization Analysis](/screenshots/05_utilization_analysis.png)

---

## Key Insights

Examples:

* A monthly variance is found in the total tasks processed however PPH seems to remain in a consistent increasing trend month-on-month.
* _23.91%_ of the processed tasks were audited which falls short of the targetted audit rate of 30%.
* _Scanned Docs_ has the highest number of tasks processed and the highest PPH.
* _Team A_ has processed the most tasks with the highest team PPH.
* PPH improvement is noticebale among the various tenure groups.
* Abort rate hovers around the 2% mark while not catastrophic is still concerning.
* _Team D_ has the highest abort rate among the teams.
* Overall Escalations rate of _1.48%_ is acceptable.
* _Expiring Lines_ has the highest average handling time, further investigation is required to explore ways to reduce the AHT.
* Agent Utilization stands at _100.81%_ and Auditor Utilization at _111.38%_ this is a direct result of the limiations of the generated data, where unproductive time was not simulated.

---

## Assumptions

* Employees work an 8-hour productive shift.
* Audit activities represent quality reviews.
* Escalations occur only for selected processing queues.
* All data is synthetic and generated for analytical purposes.

---

## Limitations

### Synthetic Data

All datasets are artificially generated and do not represent real operational performance.

### Utilization Exceeding 100%

The data generator does not simulate:

* Breaks
* Meetings
* Training
* Downtime
* Administrative work

As a result, utilization can exceed 100% for some employee groups.

### Simplified Workforce Simulation

The project focuses on analytics and reporting rather than perfectly replicating operational behavior.

---

## Future Enhancements

Potential improvements include:

* More realistic workforce scheduling simulation.
* Absence and leave modeling.
* Forecasting and capacity planning metrics.
* Automated dashboard refresh workflows.

---

## Repository Structure

```text
.
├── data
│   ├── prod
│   │   ├── 2025-01-01.csv
│   │   ├── 2025-01-02.csv
│   │   ├── 2025-01-03.csv
│   │   ├── 2025-01-06.csv
│   │   ├── ....
│   ├── activities_list.csv
│   └── employee_list.csv
├── docs
│   ├── dax_measusres.md
│   └── planning.md
├── powerbi
│   └── productivity_analysis.pbix
├── screenshots
│   ├── 01_executive_overview.png
│   ├── 02_agent_performance.png
│   ├── 03_quality_analysis.png
│   ├── 04_escalations_analysis.png
│   ├── 05_utilization_analysis.png
│   ├── data_model_powerbi_model_view.png
│   └── productivity_analysis_architecture.png
├── scripts
│   ├── generators
│   │   ├── 01_generate_employees.py
│   │   ├── 02_generate_activities.py
│   │   └── 03_generate_prod_data.py
│   ├── loaders
│   │   ├── 01_load_staging_employee_details.py
│   │   ├── 02_load_staging_activity_details.py
│   │   └── 03_load_staging_prod_details.py
│   └── utils
│       ├── dataloader.py
│       └── db_ops.py
├── sql
│   ├── analysis
│   │   ├── 01_executive_overview.sql
│   │   ├── 02_employee_performance.sql
│   │   ├── 03_quality_analysis.sql
│   │   ├── 04_operations_analysis.sql
│   │   └── 05_utilization_analysis.sql
│   ├── ddl
│   │   ├── 01_create_schemas.sql
│   │   ├── 02_create_staging_tables.sql
│   │   ├── 03_create_dimensions_tables.sql
│   │   └── 04_create_fact_table.sql
│   ├── load
│   │   ├── 01_load_dim_dates.sql
│   │   ├── 02_load_dim_employees.sql
│   │   ├── 03_load_dim_activities.sql
│   │   └── 04_load_fact_production.sql
│   └── views
│       ├── 01_combined_prod_table.sql
│       ├── 02_employee_metrics.sql
│       ├── 03_audited_tasks.sql
│       └── 04_escalated_tasks.sql
└── README.md

```

---

## Author

Ashish Krishna K

[My GitHub Page](https://github.com/Ashish-Krishna-K)

