-- Load Many-to-Many Relationships Between Crime Facts and MO Codes
INSERT INTO dbo.bridge_factCrime_dimMocode (dr_no, mo_id)
SELECT 
    ci.dr_no, 
    dm.mo_id
FROM dbo.crime_import ci
CROSS APPLY STRING_SPLIT(ci.mocodes, ' ') AS s
JOIN dbo.dimMocode dm 
    ON dm.mo_code = s.value;


-- Load Many-to-Many Relationships Between Crime Facts and Secondary Crime Codes
INSERT INTO dbo.bridge_factCrime_dimSecondaryCrime (dr_no, secondary_crime_id)
SELECT 
    ci.dr_no, 
    dsc.secondary_crime_id
FROM dbo.crime_import ci
JOIN dbo.dimSecondaryCrime dsc
    ON dsc.crm_cd IN (ci.crm_cd_2, ci.crm_cd_3, ci.crm_cd_4);