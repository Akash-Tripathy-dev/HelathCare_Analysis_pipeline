-- Executive Summary KPIs   
use healthcare_analytics_39cols
select 
	COUNT(eid) as total_admissions,
    Round(AVG(lengthofstay),2) as overall_avg_stays_days,
    MIN(lengthofstay) as min_stay_days,
    MAX(lengthofstay) as max_stay_days,
    Round(AVG(rcount) ,2) as avg_readmission_count,
    Round(AVG(is_high_complexity) *100 , 2) as high_complexity_patient_pct,
    Round(AVG(is_anemic)*100 , 2) as anemic_patient_pct
From patient_encounters;

-- Weekend vs Weekday Operational Analysis
select 
	case
		when is_weekend = 1 then 'Weekend'
        else 'Weekday'
	End as admission_type,
    COUNT(eid) as total_admissions,
    Round(COUNT(eid)*100.0 / (select count(*) frompatient_encounters),2) as pct_of_total_admissions,
    ROUND(AVG(lengthofstay),2) as avg_length_of_stay,
    Round(AVG(comorbidity_count),2) as avg_comrobidities
From patient_encounters
Group by is_weekend

-- Admissions by LOS Quartile Tiers
select 
	los_quartile,
    count(eid) as admission_count,
    ROUND(AVG(lengthofstay),2) as avg_days_in_hospital,
    ROUND(AVG(comorbidity_count),2) as avg_comorbidities,
    ROUND(AVG(bun_creatinine_ratio),2) as avg_bun_creatinine_ratio
From patient_encounters
group by los_quartile
order by avg_days_in_hospital ASC