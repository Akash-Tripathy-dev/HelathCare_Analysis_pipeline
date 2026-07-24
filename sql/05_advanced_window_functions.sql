-- Rank Facilities by Volume and Length of Stay
    select 
		facid as facility_id,
        count(eid) as total_admissions,
        DENSE_RANK() OVER (order by Count(eid) DESC) as volume_rank,
        ROUND(AVG(lengthofstay) ,2) as avg_los,
        DENSE_RANK() OVER (order by AVG(lengthofstay) DESC) as los_rank
	From patient_encounters
    group by facid
    
    -- Individual Patient Stay VS Facility Average Stay
    select
		eid,
        facid as facility_id,
        lengthofstay,
        ROUND(AVG(lengthofstay) over (PARTITION BY facid),2) as facility_avg_los,
        ROUND(lengthofstay - AVG(lengthofstay) over (partition by facid),2) as variance_from_facility_avg,
        is_high_complexity
	From patient_encounters
    LIMIT 20;

-- Top Readmission Percentiles by facility
with ranked_patients as(
	select 
		eid,
        facid as facility_id,
        rcount,
        lengthofstay,
        PERCENT_RANK() over (partition by facid order by rcount ASC) as readmission_percentile
	From patient_encounters
    )
    Select 
		facility_id,
        count(eid) as high_utilizer_count,
        ROUND(AVG(lengthofstay), 2) AS avg_stay_of_high_utilizers
	from ranked_patients
    where readmission_percentile >=0.90 
    group by facility_id
    order by facility_id