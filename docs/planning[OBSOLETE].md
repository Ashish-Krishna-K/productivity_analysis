# Business Objective

Analyze workforce productivity, quality, workload distribution, and employee utilization across a simulated document-processing operation.

## Dashboard Pages

### Page 1: Executive Overview

###### Business Questions - 
1. How many tasks are we processing?
2. Are we productive?
3. How are the trends changing over time?

###### Possible KPIs - 
1. Total Tasks Processed
2. Total Productive Hours
3. Average Handling Time(AHT)
4. Tasks per hour(PPH)
5. Abort rate

###### Possible dimensions - 
1. By Month
2. By Team
3. By Activity

### Page 2: Employee Performance

###### Business questions -
1. Who are the top and bottom performers?
2. Does tenure impact productivity?

###### Possible KPIs - 
1. Tasks Processed
2. Productive hours
3. PPH
4. AHT
5. Abort rate

###### Possible dimensions - 
1. By Month
2. By Team
3. By Activity
4. By Tenure

### Page 3: Quality and Work Avoidance

###### Business questions - 
1. Who has the highest abort rate?
2. Which teams have the highest abort rate?
3. How many tasks are audited?

###### Possible KPIs - 
1. Audit volume
2. Abort rate

###### Possible dimensions - 
1. By Month
2. By Team
3. By Activity
4. By Employee

### Page 4: Operations and Workload

###### Business questions - 
1. Which activities take the longest to be processed?
2. How's the workload for different teams looking?
3. What's the percentage of tasks getting escalated?

###### Possible KPIs - 
1. Tasks Processed
2. AHT
3. Productive hours
4. Escalation volume

###### Possible dimensions - 
1. By Month
2. By Team
3. By Activity

### Page 5: Utilization

###### Business questions -
1. Are the auditors fully utilized?
2. How is the work distribution looking?

###### Possible KPIs - 
1. Productive Hours
2. Available Hours
3. Utilization %
4. Audit Volume

###### Possible dimensions - 
1. By Month
2. By Team
3. By Employee

## Planned measures

1. Total Tasks Processed - Count of tasks processed
2. Unique Tasks Processed - Count of Unique tasks processed
2. Audit Volume - Count of tasks processed where task type is "Audit"
3. Escalations Volume - Count of tasks processed where task type is "Escalation"
4. Productive Hours - Total of process duration in hours
5. Average Handling Time(AHT) - Average of process duration
6. Tasks Per Hour(PPH) - Total tasks processed by Producive Hours
7. Abort volume - Count of tasks aborted
8. Abort Rate - Tasks aborted by Total tasks
9. Audit Rate - Audit tasks processed by Total tasks
10. Escalation Rate - Escalations processed by Total tasks
12. Available Hours - (9 hours of shift - 1 hour of break)
13. Utilization % - Productive hours by available hours

## Fact Table Grain

One row in fact_production represents one employee performing one activity on one task.

Examples:

Task ABC processed by Agent 101
→ One row

Task ABC audited by Auditor 201
→ One row

Task ABC escalated to Manager 301
→ One row

The same task_id may appear multiple times if the task passes through multiple workflow stages.

## Data Model

Star Schema

                    dim_date
                        |
                        |
    dim_employee -- fact_production -- dim_activity

Fact Grain:
One row represents one employee performing one activity on one task