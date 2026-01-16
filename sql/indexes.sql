-- Nonclustered Index for Faster Lookup on Administrative Area Dimension
CREATE NONCLUSTERED INDEX idx_dimAdminArea
ON dbo.dimAdminArea(area, area_name, rpt_dist_no);


-- Nonclustered Index for Physical Location Dimension (Coordinates and Streets)
CREATE NONCLUSTERED INDEX idx_dimPhysicalLocation
ON dbo.dimPhysicalLocation(location, cross_street, lat, lon);


-- Nonclustered Index for Main Crime Classification Dimension
CREATE NONCLUSTERED INDEX idx_dimMainCrime
ON dbo.dimMainCrime(part_1_2, crm_cd, crm_cd_desc);


-- Nonclustered Index for Premise Type Dimension
CREATE NONCLUSTERED INDEX idx_dimPremise
ON dbo.dimPremise(premis_cd, premis_desc);


-- Nonclustered Index for Victim Demographics Dimension
CREATE NONCLUSTERED INDEX idx_dimVictim
ON dbo.dimVictim(vict_age, vict_sex, vict_descent);


-- Nonclustered Index for Weapon Type Dimension
CREATE NONCLUSTERED INDEX idx_dimWeapon
ON dbo.dimWeapon(weapon_used_cd, weapon_desc);


-- Nonclustered Index for Case Status Dimension
CREATE NONCLUSTERED INDEX idx_dimStatus
ON dbo.dimStatus(status, status_desc);


-- Nonclustered Index for Date Dimension (Role-Playing Dates)
CREATE NONCLUSTERED INDEX idx_dimDate
ON dbo.dimDate(date_name);


-- Nonclustered Index for Time Dimension (Time of Day)
CREATE NONCLUSTERED INDEX idx_dimTime
ON dbo.dimTime(time_name);