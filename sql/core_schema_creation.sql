-- Cleaned data import table (post–Power Query)
CREATE TABLE dbo.crime_import (
    dr_no INT NOT NULL,
    date_rptd DATE NOT NULL,
    date_occ DATE NOT NULL,
    time_occ TIME NOT NULL,
    area INT NOT NULL,
    area_name VARCHAR(50) NOT NULL,
    rpt_dist_no INT NOT NULL,
    part_1_2 INT NOT NULL,
    crm_cd INT NOT NULL,
    crm_cd_desc VARCHAR(200) NOT NULL,
    mocodes VARCHAR(200) NULL,
    vict_age INT NOT NULL,
    vict_sex CHAR(1) NOT NULL,
    vict_descent CHAR(1) NOT NULL,
    premis_cd INT NULL,
    premis_desc VARCHAR(200) NOT NULL,
    weapon_used_cd INT NULL,
    weapon_desc VARCHAR(200) NULL,
    status CHAR(2) NOT NULL,
    status_desc VARCHAR(50) NOT NULL,
    crm_cd_1 INT NULL,
    crm_cd_2 INT NULL,
    crm_cd_3 INT NULL,
    crm_cd_4 INT NULL,
    location VARCHAR(100) NOT NULL,
    cross_street VARCHAR(100) NOT NULL,
    lat FLOAT NOT NULL,
    lon FLOAT NOT NULL
);


-- Administrative Area Dimension (Police Areas & Reporting Districts)
CREATE TABLE dbo.dimAdminArea (
    admin_area_id INT IDENTITY(1,1) PRIMARY KEY,
    area INT NOT NULL,
    area_name VARCHAR(50) NOT NULL,
    rpt_dist_no INT NOT NULL
);


-- Physical Location Dimension (Coordinates & Cross Streets)
CREATE TABLE dbo.dimPhysicalLocation (
    location_id INT IDENTITY(1,1) PRIMARY KEY,
    location VARCHAR(100) NOT NULL,
    cross_street VARCHAR(100) NULL,
    lat FLOAT NOT NULL,
    lon FLOAT NOT NULL
);


-- Main Crime Classification Dimension (Primary Offense Codes)
CREATE TABLE dbo.dimMainCrime (
    main_crime_id INT IDENTITY(1,1) PRIMARY KEY,
    part_1_2 INT NOT NULL,
    crm_cd INT NOT NULL,
    crm_cd_desc VARCHAR(200) NOT NULL
);


-- Secondary Crime Codes Dimension (Additional Offense Identifiers)
CREATE TABLE dbo.dimSecondaryCrime (
    secondary_crime_id INT IDENTITY(1,1) PRIMARY KEY,
    crm_cd INT NOT NULL UNIQUE
);


-- Modus Operandi (MO) Codes Dimension
CREATE TABLE dbo.dimMocode (
    mo_id INT IDENTITY(1,1) PRIMARY KEY,
    mo_code VARCHAR(50) NOT NULL UNIQUE
);


-- Premise Type Dimension (Location Type of Incident)
CREATE TABLE dbo.dimPremise (
    premis_id INT IDENTITY(1,1) PRIMARY KEY,
    premis_cd INT NULL,
    premis_desc VARCHAR(200) NOT NULL
);


-- Victim Demographics Dimension (Age, Sex, Descent)
CREATE TABLE dbo.dimVictim (
    vict_id INT IDENTITY(1,1) PRIMARY KEY,
    vict_age INT NOT NULL,
    vict_sex CHAR(1) NOT NULL,
    vict_descent CHAR(1) NOT NULL
);


-- Weapon Type Dimension (Used or Involved in Crime)
CREATE TABLE dbo.dimWeapon (
    weapon_id INT IDENTITY(1,1) PRIMARY KEY,
    weapon_used_cd INT NULL,
    weapon_desc VARCHAR(200) NULL
);


-- Case Status Dimension (Investigation / Clearance Codes)
CREATE TABLE dbo.dimStatus (
    status_id INT IDENTITY(1,1) PRIMARY KEY,
    status CHAR(2) NOT NULL,
    status_desc VARCHAR(50) NOT NULL
);

-- Date Dimension (Role‑Playing for Report & Occurrence Dates)
CREATE TABLE dbo.dimDate (
    date_id INT IDENTITY(1,1) PRIMARY KEY,
    date_name DATE NOT NULL,
    day_num TINYINT NOT NULL,
    month_num TINYINT NOT NULL,
    year_num SMALLINT NOT NULL
);


-- Time Dimension (Time of Day & Time Buckets)
CREATE TABLE dbo.dimTime (
    time_id INT IDENTITY(1,1) PRIMARY KEY,
    time_name TIME NOT NULL,
    time_bucket VARCHAR(23) NOT NULL
);

-- Crime Fact Table (Central Fact Table of the Star Schema)
CREATE TABLE dbo.factCrime (
    dr_no INT PRIMARY KEY,

	-- Role-playing dates
    report_date_id INT NOT NULL,
    occurrence_date_id INT NOT NULL,

	-- Foreign keys to other dimensions
    time_id INT NOT NULL,
	admin_area_id INT NOT NULL,          -- points to DimAdminArea
    location_id INT NOT NULL,            -- points to DimPhysicalLocation
    main_crime_id INT NOT NULL,
    premis_id INT NULL,
    vict_id INT NOT NULL,
    weapon_id INT NULL,
    status_id INT NOT NULL,

	-- Foreign key constraints
    FOREIGN KEY (report_date_id) REFERENCES dbo.DimDate(date_id),
    FOREIGN KEY (occurrence_date_id) REFERENCES dbo.DimDate(date_id),
    FOREIGN KEY (time_id) REFERENCES dbo.DimTime(time_id),
    FOREIGN KEY (admin_area_id) REFERENCES dbo.DimAdminArea(admin_area_id),
    FOREIGN KEY (location_id) REFERENCES dbo.DimPhysicalLocation(location_id),
    FOREIGN KEY (main_crime_id) REFERENCES dbo.DimMainCrime(main_crime_id),
    FOREIGN KEY (premis_id) REFERENCES dbo.dimPremise(premis_id),
    FOREIGN KEY (vict_id) REFERENCES dbo.dimVictim(vict_id),
    FOREIGN KEY (weapon_id) REFERENCES dbo.dimWeapon(weapon_id),
    FOREIGN KEY (status_id) REFERENCES dbo.dimStatus(status_id)
);