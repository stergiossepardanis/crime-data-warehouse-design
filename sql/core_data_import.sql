-- Load cleaned CSV data into staging table (crime_import)
BULK INSERT dbo.crime_import
FROM 'D:\Other Programs\Master\Project\crime_in_la_cleaned.csv'
WITH (
    ROWTERMINATOR = '\n',
    FIELDTERMINATOR = ';',
    FIRSTROW = 2,
    CODEPAGE = 65001,
    TABLOCK
);


-- Populate Administrative Area Dimension (dimAdminArea)
INSERT INTO dbo.dimAdminArea (area, area_name, rpt_dist_no)
SELECT DISTINCT
    area,
    area_name,
    rpt_dist_no
FROM dbo.crime_import;


-- Populate Physical Location Dimension (dimPhysicalLocation)
INSERT INTO dbo.dimPhysicalLocation (location, cross_street, lat, lon)
SELECT DISTINCT
    location,
    cross_street,
    lat,
    lon
FROM dbo.crime_import;


-- Populate Main Crime Dimension (dimMainCrime)
INSERT INTO dbo.dimMainCrime (part_1_2, crm_cd, crm_cd_desc)
SELECT DISTINCT
    part_1_2,
    crm_cd,
    crm_cd_desc
FROM dbo.crime_import;


-- Populate Secondary Crime Codes Dimension (dimSecondaryCrime)
INSERT INTO dbo.dimSecondaryCrime (crm_cd)
SELECT DISTINCT crm_cd_2 FROM dbo.crime_import WHERE crm_cd_2 IS NOT NULL
UNION
SELECT DISTINCT crm_cd_3 FROM dbo.crime_import WHERE crm_cd_3 IS NOT NULL
UNION
SELECT DISTINCT crm_cd_4 FROM dbo.crime_import WHERE crm_cd_4 IS NOT NULL;


-- Populate Modus Operandi (MO) Codes Dimension (dimMocode)
INSERT INTO dbo.dimMocode (mo_code)
SELECT DISTINCT value
FROM dbo.crime_import
CROSS APPLY STRING_SPLIT(mocodes, ' ')
WHERE mocodes IS NOT NULL;


-- Populate Premise Type Dimension (dimPremise)
INSERT INTO dbo.dimPremise (premis_cd, premis_desc)
SELECT DISTINCT
    premis_cd,
    premis_desc
FROM dbo.crime_import;


-- Populate Victim Demographics Dimension (dimVictim)
INSERT INTO dbo.dimVictim (vict_age, vict_sex, vict_descent)
SELECT DISTINCT
    vict_age,
    vict_sex,
    vict_descent
FROM dbo.crime_import;


-- Populate Weapon Type Dimension (dimWeapon)
INSERT INTO dbo.dimWeapon (weapon_used_cd, weapon_desc)
SELECT DISTINCT
    weapon_used_cd,
    weapon_desc
FROM dbo.crime_import;


-- Populate Case Status Dimension (dimStatus)
INSERT INTO dbo.dimStatus (status, status_desc)
SELECT DISTINCT
    status,
    status_desc
FROM dbo.crime_import;


-- Populate Date Dimension (dimDate) for Report & Occurrence Dates
INSERT INTO dbo.dimDate (date_name, day_num, month_num, year_num)
SELECT DISTINCT
    d,
    DAY(d),
    MONTH(d),
    YEAR(d)
FROM (
    SELECT date_occ AS d FROM dbo.crime_import
    UNION
    SELECT date_rptd FROM dbo.crime_import
) AS x;


-- Populate Time Dimension (dimTime) with Time Buckets
INSERT INTO dbo.dimTime (time_name, time_bucket)
SELECT DISTINCT
    time_occ,
    CASE
        WHEN DATEPART(HOUR, time_occ) >= 0  AND DATEPART(HOUR, time_occ) < 6  THEN 'Night (00:00–05:59)'
        WHEN DATEPART(HOUR, time_occ) >= 6  AND DATEPART(HOUR, time_occ) < 12 THEN 'Morning (06:00–11:59)'
        WHEN DATEPART(HOUR, time_occ) >= 12 AND DATEPART(HOUR, time_occ) < 18 THEN 'Afternoon (12:00–17:59)'
        WHEN DATEPART(HOUR, time_occ) >= 18 AND DATEPART(HOUR, time_occ) <= 23 THEN 'Evening (18:00–23:59)'
    END AS time_bucket
FROM dbo.crime_import;

-- Populate Crime Fact Table (factCrime) with Dimension Keys
INSERT INTO dbo.factCrime (
    dr_no,
    report_date_id,
    occurrence_date_id,
    time_id,
    admin_area_id,
    location_id,
    main_crime_id,
    premis_id,
    vict_id,
    weapon_id,
    status_id
)
SELECT
    ci.dr_no,
    dd_dr.date_id,
    dd_do.date_id,
    dt.time_id,
    daa.admin_area_id,
    dpl.location_id,
    dmc.main_crime_id,
    dp.premis_id,
    dv.vict_id,
    dw.weapon_id,
    ds.status_id
FROM dbo.crime_import ci

-- Role-playing date joins
JOIN dbo.dimDate dd_dr
    ON dd_dr.date_name = ci.date_rptd
JOIN dbo.DimDate dd_do
    ON dd_do.date_name = ci.date_occ

-- Time dimension
JOIN dbo.dimTime dt
    ON dt.time_name = ci.time_occ

-- AdminArea dimension
JOIN dbo.dimAdminArea daa
    ON daa.area = ci.area
    AND daa.area_name = ci.area_name
    AND daa.rpt_dist_no = ci.rpt_dist_no

-- PhysicalLocation dimension
JOIN dbo.dimPhysicalLocation dpl
    ON dpl.location = ci.location
    AND ISNULL(dpl.cross_street,'') = ISNULL(ci.cross_street,'')
    AND dpl.lat = ci.lat
    AND dpl.lon = ci.lon

-- MainCrime dimension
JOIN dbo.dimMainCrime dmc
    ON dmc.part_1_2 = ci.part_1_2
    AND dmc.crm_cd = ci.crm_cd
    AND dmc.crm_cd_desc = ci.crm_cd_desc

-- Victim dimension
JOIN dbo.dimVictim dv
    ON dv.vict_age = ci.vict_age
    AND dv.vict_sex = ci.vict_sex
    AND dv.vict_descent = ci.vict_descent

-- Weapon dimension (optional)
JOIN dbo.dimWeapon dw
    ON ISNULL(dw.weapon_used_cd,0) = ISNULL(ci.weapon_used_cd,0)
    AND ISNULL(dw.weapon_desc,'') = ISNULL(ci.weapon_desc,'')

-- Premise dimension (optional)
JOIN dbo.dimPremise dp
    ON ISNULL(dp.premis_cd,0) = ISNULL(ci.premis_cd,0)
    AND dp.premis_desc = ci.premis_desc

-- Status dimension
JOIN dbo.dimStatus ds
    ON ds.status = ci.status
    AND ds.status_desc = ci.status_desc

-- Avoid duplicate facts
WHERE NOT EXISTS (
    SELECT 1 
    FROM dbo.FactCrime fc 
    WHERE fc.dr_no = ci.dr_no
);