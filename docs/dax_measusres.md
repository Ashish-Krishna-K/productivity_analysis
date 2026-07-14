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
2. full_name = dim_employees[first_name] & " " & dim_employees[last_name]
3. Manager Name = 
    LOOKUPVALUE(dim_employees[full_name], dim_employees[employee_id], dim_employees[manager_id], "Operations Manager")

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
21. Agent with highest PPH = 
    VAR TopEmp = 
        TOPN(
            1,
            FILTER(
                dim_employees,
                dim_employees[role] = "Agent"
            ),
            [Tasks per hour(PPH)], DESC,
            dim_employees[employee_id], ASC
        )
    RETURN
        MAXX(
            TopEmp,
            dim_employees[full_name]
        )
22. Auditor with highest PPH = 
    VAR TopEmp = 
        TOPN(
            1,
            FILTER(
                dim_employees,
                dim_employees[role] = "Auditor"
            ),
            [Tasks per hour(PPH)], DESC,
            dim_employees[employee_id], ASC
        )
    RETURN
        MAXX(
            TopEmp,
            dim_employees[full_name]
        )
23. Highest Agent PPH = 
    VAR TopEmp = 
        TOPN(
            1,
            FILTER(
                dim_employees,
                dim_employees[role] = "Agent"
            ),
            [Tasks per hour(PPH)], DESC,
            dim_employees[employee_id], ASC
        )
    RETURN
        MAXX(
            TopEmp,
            [Tasks per hour(PPH)]
        )
24. Highest Agent PPH = 
    VAR TopEmp = 
        TOPN(
            1,
            FILTER(
                dim_employees,
                dim_employees[role] = "Agent"
            ),
            [Tasks per hour(PPH)], DESC,
            dim_employees[employee_id], ASC
        )
    RETURN
        MAXX(
            TopEmp,
            [Tasks per hour(PPH)]
        )
25. Agent with highest abort rate =  
    VAR TopEmp = 
        TOPN(
            1,
            FILTER(
                dim_employees,
                dim_employees[role] = "Agent"
            ),
            [Abort rate], DESC,
            dim_employees[employee_id], ASC
        )
    RETURN
        MAXX(
            TopEmp,
            dim_employees[full_name]
        )
26. Auditor with highest Abort rate = 
    VAR TopEmp = 
        TOPN(
            1,
            FILTER(
                dim_employees,
                dim_employees[role] = "Auditor"
            ),
            [Abort rate], DESC,
            dim_employees[employee_id], ASC
        )
    RETURN
        MAXX(
            TopEmp,
            dim_employees[full_name]
        )
27. Highest Agent Abort rate = 
    VAR TopEmp = 
        TOPN(
            1,
            FILTER(
                dim_employees,
                dim_employees[role] = "Agent"
            ),
            [Abort rate], DESC,
            dim_employees[employee_id], ASC
        )
    RETURN
        MAXX(
            TopEmp,
            [Tasks per hour(PPH)]
        )
28. Audited Tasks = 
    CALCULATE(
        COUNTROWS(fact_production),
        FILTER(fact_production, fact_production[audit_status] = "audited")
    )
29. Agent Available Hours = 8 *
    CALCULATE(
        DISTINCTCOUNT(fact_production[user_id]),
        dim_employees[role] = "Agent"
    ) *
    CALCULATE(
        DISTINCTCOUNT(fact_production[task_date]),
        dim_employees[role] = "Agent"
    )
30. Auditor Available Hours = 8 *
    CALCULATE(
        DISTINCTCOUNT(fact_production[user_id]),
        dim_employees[role] = "Auditor"
    ) *
    CALCULATE(
        DISTINCTCOUNT(fact_production[task_date]),
        dim_employees[role] = "Auditor"
    )
31. Agent Productive Hours = DIVIDE(
    CALCULATE(
        SUM(fact_production[duration_seconds]),
        dim_employees[role] = "Agent"
    ), 
    3600
    )
32. Auditor Productive Hours = DIVIDE(
    CALCULATE(
        SUM(fact_production[duration_seconds]),
        FILTER(dim_employees, dim_employees[role] = "Auditor")
    ), 
    3600
    )
33. Agent Utilization % = DIVIDE([Agent Productive Hours], [Agent Available Hours])
34. 