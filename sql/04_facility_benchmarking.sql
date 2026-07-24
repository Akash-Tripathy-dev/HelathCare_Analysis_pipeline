    -- Overview Metrices by Facility
    Select
		facid as facility_id,
        count(eid) as total_admissions,
        Round(COUNT(eid) * 100 /(Select count(*) from patient_encounters),2) as pct_total_volume,
        ROUND(AVG(lengthofstay), 2) as avg_length_of_stay,
        Round(AVG(rcount), 2) as avg_readmissions,
        ROUND(AVG(is_high_complexity) * 100, 2) as pct_high_complexity_patients,
        ROUND(AVG(is_anemic) * 100 , 2) as pct_anemic_patients
	From patient_encounters
    group by facid
    order by total_admissions DESC
    
    -- Facilities with higher-then Average Readmission Rate
    select 
		facid as facility_id,
        count(eid) as  toal_admissions,
        Round(AVG(rcount) , 2) as facility_avg_readmission,
        Round(AVG(lengthofstay), 2) as facility_avg_los
	From patient_encounters
    group by facid
    having AVG(rcount) > (select AVG(rcount) from patient_encounters)
    order by facility_avg_readmission DESC

    -- Complexity Breakdown by Facility
    select
		facid as facility_id,
        SUM(case when is_high_complexity = 1 then 1 else 0 end) as high_complexity_cases,
        SUM(case when is_high_complexity = 0 then 1 else 0 end) as standard_complexity_cases,
        ROUND(
			SUM(case when is_high_complexity = 1 then 1 else 0 end) * 100 / count(eid) ,2
            ) as high_complexity_share_pct
	from patient_encounters
    group by facid
    order by facid ASC
