-- Bridge Table for Crime Facts and MO Codes (Many-to-Many)
CREATE TABLE dbo.bridge_factCrime_dimMocode (
    dr_no INT NOT NULL,
    mo_id INT NOT NULL,
    PRIMARY KEY (dr_no, mo_id),
    FOREIGN KEY (dr_no) REFERENCES dbo.factCrime(dr_no),
    FOREIGN KEY (mo_id) REFERENCES dbo.dimMocode(mo_id)
);


-- Bridge Table for Crime Facts and Secondary Crime Codes (Many-to-Many)
CREATE TABLE dbo.bridge_factCrime_dimSecondaryCrime (
    dr_no INT NOT NULL,
    secondary_crime_id INT NOT NULL,
    PRIMARY KEY (dr_no, secondary_crime_id),
    FOREIGN KEY (dr_no) REFERENCES dbo.factCrime(dr_no),
    FOREIGN KEY (secondary_crime_id) REFERENCES dbo.dimSecondaryCrime(secondary_crime_id)
);