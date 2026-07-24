-- Impact of Comorbidity Load on LOS and Readmissions
select 
	comorbidity_count,
    count(eid) as total_patients,
    ROUND(COUNT(eid)*100.0/(select count(*) from patient_encounters) ,2) as pct_of_patients,
    ROUND(AVG(lengthofstay),2) as avg_length_of_stay,
    ROUND(AVG(rcount),2) as avg_readmission_count,
    ROUND(AVG(is_high_complexity)*100 ,2) as pct_high_complexity
From patient_encounters
group by comorbidity_count
order by comorbidity_count ASC

-- Individual Chronic Condition Impact Mateix
select 
	'End-Stage Renal (Dialysis)' as condition_name,
    COUNT(eid) as total_cases,
    Round(AVG(lengthofstay),2) as avg_stay_days,
    ROUND(AVG(rcount) , 2) as avg_readmissions
FROM patient_encounters where dialysisrenalendstage = 1

union all
select
	'Major Pschological Disorder',
    count(eid),
    Round(AVG(lengthofstay),2),
    Round(AVG(rcount),2)
From patient_encounters where psychologicaldisordermajor = 1

UNION ALL

Select 
	'Anemia',
    COUNT(eid),
    ROUND(AVG(lengthofstay), 2),
    ROUND(AVG(rcount), 2)
From patient_encounters where is_anemic = 1
order by avg_stay_days DESC

-- Lab Profiling Aggregations by Complexity Level
select 
	case 
    when is_high_complexity = 1 then 'High Complexity (>=2 Comorbidities)'
    else 'Standard Complexity (<2 Comorbidities)'
    END AS complexity_tier,
    count(eid) as patient_count,
    COUNT(eid) AS patient_count,
    ROUND(AVG(hematocrit), 2) AS avg_hematocrit,
    ROUND(AVG(glucose), 2) AS avg_glucose,
    ROUND(AVG(bloodureanitro), 2) AS avg_bun,
    ROUND(AVG(creatinine), 2) AS avg_creatinine,
    ROUND(AVG(bun_creatinine_ratio), 2) AS avg_bun_creatinine_ratio,
    ROUND(AVG(bmi), 2) AS avg_bmi
    From patient_encounters
    group by is_high_complexity