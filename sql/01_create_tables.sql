create database if not exists healthcare_analytics_39cols
use healthcare_analytics_39cols

Drop table if exists patient_encounters

create table patient_encounters(
	-- Unique Identifier
	eid int primary key,
    
    -- Timestamps & Categorical Date
    vdate Datetime Not null,
    discharged varchar(50),
    admission_year int,
    admission_month varchar(20),
    admission_day_name varchar(20),
    is_weekend tinyint,
    
    -- Demographics & Facility IDs
    gender varchar(50),
    facid varchar(20),
    
    -- Hospital Saty Metrics
    lengthofstay int,
    los_quartile varchar(30),
    rcount int,
    
    -- Clinical conditions & Binary Medical Flags
    dialysisrenalendstage TINYINT,
    asthma TINYINT,
    irondef TINYINT,
    pneum TINYINT,
    substancedependence TINYINT,
    psychologicaldisordermajor TINYINT,
    depress TINYINT,
    psychother TINYINT,
    fibrosisandother TINYINT,
    malnutrition TINYINT,
    hemo TINYINT,
    secondarydiagnosisnonicd9 TINYINT,
    comorbidity_count INT,
    is_high_complexity TINYINT,
    is_anemic TINYINT,
    -- Lab Measures & Vitals
    `hematocrit` DECIMAL(8, 2),
    `neutrophils` DECIMAL(8, 2),
    `sodium` DECIMAL(8, 2),
    `glucose` DECIMAL(8, 2),
    `bloodureanitro` DECIMAL(8, 2),
    `creatinine` DECIMAL(8, 2),
    `bmi` DECIMAL(8, 2),
    `pulse` INT,
    `respiration` DECIMAL(8, 2),
    
    -- Advanced Engineered Ratios & Baseline Deviations
    `bun_creatinine_ratio` DECIMAL(10, 4),
    `gender_avg_los` DECIMAL(8, 2),
    `los_diff_from_gender_avg` DECIMAL(8, 2)
    );