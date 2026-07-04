### Calculated columns
1. tenure_bucket = 
    VAR tenure_months = 
        DATEDIFF(RELATED(dim_employees[date_of_joining]), fact_production[task_date], MONTH)
    RETURN
        SWITCH(
            TRUE(),
            tenure_months <= 3, "New",
            tenure_months <= 12, "Intermediate",
            "Experienced"
        )

### Measures
1. Total Tasks Processed = COUNT(fact_production[task_id])
2. Unique Tasks Processed = DISTINCTCOUNT(fact_production[task_id])
3. Audit Volume = 
    CALCULATE(
        COUNTROWS(fact_production),
        dim_activities[queue_type] = "audit"
    )
4. Productive Hours = DIVIDE(SUM(fact_production[duration_seconds]), 3600)
5. Average Handling Time(AHT) = AVERAGE(fact_production[duration_seconds])
6. Tasks per hour(PPH) = DIVIDE([Total Tasks Processed], [Productive Hours])
7. Abort Volume = 
    CALCULATE(
        COUNTROWS(fact_production),
        fact_production[exit_cd] = "ABRT"
    )
8. Abort rate = DIVIDE([Abort Volume], [Total Tasks Processed])
9. Working Days Count = DISTINCTCOUNT(fact_production[task_date])
10. Employees Count = DISTINCTCOUNT(fact_production[user_id])
11. Available Hours = 8 * [Employees Count] * [Working Days Count]
12. Utilization % = DIVIDE([Productive Hours], [Available Hours])
13. Processing volume = 
    CALCULATE(
        COUNTROWS(fact_production),
        dim_activities[queue_type] = "processing"
    )
14. Audit rate = DIVIDE([Audit Volume], [Processing volume])
15. Critical Processing Volume = 
    CALCULATE(
        COUNTROWS(fact_production),
        dim_activities[activity_id] IN {"ACT003", "ACT004"}
    )
16. Escalations Volume = 
    CALCULATE(
        COUNTROWS(fact_production),
        dim_activities[queue_type] = "escalation"
    )
17. Escalation rate = DIVIDE([Escalations Volume], [Critical Processing Volume])
18. Average Daily Volume = DIVIDE([Total Tasks Processed], [Working Days Count])
19. Average Daily Productive Hours = DIVIDE([Productive Hours], [Working Days Count])
20. Average Tasks per Employee = DIVIDE([Total Tasks Processed], [Employees Count])

