CREATE TABLE SEASON(
  SeasonYear  INT  NOT NULL,
  TotalRounds INT NOT NULL ,
  RegulationEra VARCHAR(80) NOT NULL ,
  StartDate DATE  NOT NULL,
  EndDate DATE NOT NULL ,
  BudgetCapUSD INT NOT NULL ,
  CONSTRAINT SEASON_ssnpk PRIMARY KEY(SeasonYear),
  CONSTRAINT SEASON_posit_totalrnds CHECK(TotalRounds > 0) ,
  CONSTRAINT SEASON_posit_budget CHECK(BudgetCapUSD > 0),
  CONSTRAINT SEASON_ssndate CHECK(DATEDIFF(day , StartDate , EndDate) >= 60 AND DATEDIFF(day , StartDate , EndDate) <=365) ,
  CONSTRAINT SEASON_year_match CHECK(YEAR(StartDate) = SeasonYear AND YEAR(EndDate) = SeasonYear)
);

CREATE TABLE CIRCUIT(
  CircuitID INT IDENTITY NOT NULL,
  Circuit_Name NVARCHAR(60) NOT NULL,
  Country NVARCHAR(40) NOT NULL ,
  City NVARCHAR(40) NOT NULL ,
  LengthKm FLOAT NOT NULL ,
  Latitude FLOAT NOT NULL ,
  Longitude FLOAT NOT NULL ,

  CONSTRAINT CIRCUIT_circPK PRIMARY KEY(CircuitID) ,
  CONSTRAINT CIRCUIT_latit_check CHECK (Latitude between -90 AND 90) ,
  CONSTRAINT CIRCUIT_longit_check CHECK (Longitude between -180 AND 180) ,
  CONSTRAINT CIRCUIT_length_check CHECK (LengthKm > 0) ,
  CONSTRAINT CIRCUIT_unique_name UNIQUE(Circuit_Name)
);

CREATE TABLE GRAND_PRIX(
  GPID INT IDENTITY NOT NULL ,
  GP_Name NVARCHAR(50) NOT NULL ,
  RoundNO INT NOT NULL  ,
  StartDate DATE NOT NULL ,
  RaceDate DATE NOT NULL ,
  SeasonYear INT NOT NULL ,
  CircuitID INT NOT NULL ,

  CONSTRAINT GRANDPRIX_PK PRIMARY KEY(GPID) ,
  CONSTRAINT GRANDPRIX_UNIQ_SSN_ROUND UNIQUE(SeasonYear , RoundNO) ,
  CONSTRAINT GRANDPRIX_POS_ROUND CHECK(RoundNO > 0),
  CONSTRAINT GRANDPRIX_GPDATE CHECK(DATEDIFF(day , StartDate , RaceDate) >= 1 AND DATEDIFF(day , StartDate , RaceDate) <= 4 ) ,
  CONSTRAINT GRANDPRIX_ssnFK FOREIGN KEY (SeasonYear) REFERENCES SEASON (SeasonYear) ,
  CONSTRAINT GRANDPRIX_circuitFK FOREIGN KEY (CircuitID) REFERENCES CIRCUIT (CircuitID)
);

CREATE TABLE WEEKEND_SESSION(
  SessionID INT IDENTITY NOT NULL ,
  SessionType VARCHAR(15) NOT NULL ,
  StartDateTime DATETIME2 NOT NULL ,
  EndDateTime DATETIME2 NOT NULL ,
  TrackCondition VARCHAR(15) NOT NULL ,
  WeatherCondition VARCHAR(15) NOT NULL ,
  GPID INT NOT NULL ,

  CONSTRAINT WEEKEND_sesspk PRIMARY KEY(SessionID) ,
  CONSTRAINT WEEKEND_gpidFK FOREIGN KEY (GPID) REFERENCES GRAND_PRIX (GPID) ,
  CONSTRAINT WEEKEND_sesstype CHECK(SessionType IN('Qualifying' , 'Practice' , 'Sprint' , 'Race')) ,
  CONSTRAINT WEEKEND_sessDate CHECK(DATEDIFF(minute,StartDateTime , EndDateTime) >= 1 AND DATEDIFF(minute,StartDateTime , EndDateTime) <=245 )
);

CREATE TABLE PRACTICE(
  SessionID INT NOT NULL ,
  PracticeNo INT NOT NULL ,

  CONSTRAINT PRACTICE_sessPK PRIMARY KEY(SessionID) ,
  CONSTRAINT PRACTICE_sessFK FOREIGN KEY(SessionID) REFERENCES WEEKEND_SESSION(SessionID) ,
  CONSTRAINT PRACTICE_practNO CHECK(PracticeNo BETWEEN 1 AND 3)
);

CREATE TABLE QUALIFYING(
 SessionID INT NOT NULL ,
 QualifyingFormat VARCHAR(20) NOT NULL,

 CONSTRAINT QUALIFYING_sessqualPK PRIMARY KEY(SessionID) ,
 CONSTRAINT QUALIFYING_sessqualFK FOREIGN KEY(SessionID) REFERENCES WEEKEND_SESSION(SessionID) ,
 CONSTRAINT QUALIFYING_qualform CHECK(QualifyingFormat in ('Standard' , 'Sprint'))
);

CREATE TABLE SPRINT(
 SessionID INT NOT NULL ,

 CONSTRAINT SPRINT_sprsessPK PRIMARY KEY(SessionID) ,
 CONSTRAINT SPRINT_sprsessFK FOREIGN KEY(SessionID)  REFERENCES WEEKEND_SESSION(SessionID)
);

CREATE TABLE RACE(
 SessionID INT NOT NULL ,
 ScheduledLaps INT NOT NULL ,
 IsHalfPoints BIT NOT NULL ,

 CONSTRAINT RACE_RsessPK PRIMARY KEY(SessionID) ,
 CONSTRAINT RACE_RsessFK FOREIGN KEY(SessionID) REFERENCES WEEKEND_SESSION(SessionID) ,
 CONSTRAINT RACE_posit_laps CHECK(ScheduledLaps > 0)
);

CREATE TABLE GRAND_PRIX_AUDIT
(
    GPID        INT,
    GP_Name     NVARCHAR(50),
    Audit_msg   VARCHAR(50),
    Audit_date  DATETIME
);

CREATE TABLE NATIONALITY
(
    Nationality  VARCHAR(50) NOT NULL,
    CONSTRAINT NATIONALITY_natPK PRIMARY KEY (Nationality)
);

CREATE TABLE CONSTRUCTOR
(
    ConstructorID     INT IDENTITY,
    Constructor_Name  VARCHAR(100) NOT NULL,
    BaseCountry       VARCHAR(50),
    FoundedYear       INT,
    HeadquartersCity  VARCHAR(50),
    TeamColorHex      CHAR(7),
    CONSTRAINT CONSTRUCTOR_ctrPK     PRIMARY KEY (ConstructorID),
    CONSTRAINT CONSTRUCTOR_ctrNameUQ UNIQUE (Constructor_Name),
    CONSTRAINT CONSTRUCTOR_ctrYearCK CHECK (FoundedYear BETWEEN 1900 AND 2100),
    CONSTRAINT CONSTRUCTOR_ctrColorCK CHECK (TeamColorHex LIKE
        '#[0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f][0-9A-Fa-f]')
);

CREATE TABLE DRIVER
(
    DriverID     INT IDENTITY,
    Code         CHAR(3)     NOT NULL,
    FirstName    VARCHAR(50) NOT NULL,
    LastName     VARCHAR(50) NOT NULL,
    DateOfBirth  DATE,
    CONSTRAINT DRIVER_drvPK     PRIMARY KEY (DriverID),
    CONSTRAINT DRIVER_drvCodeUQ UNIQUE (Code),
    CONSTRAINT DRIVER_drvCodeCK CHECK (Code NOT LIKE '%[^A-Za-z]%'),
    CONSTRAINT DRIVER_drvDobCK  CHECK (DateOfBirth >= '1900-01-01'
                                       AND DateOfBirth <= CAST(GETDATE() AS DATE))
);

CREATE TABLE DRIVER_NATIONALITY
(
    DriverID     INT         NOT NULL,
    Nationality  VARCHAR(50) NOT NULL,
    CONSTRAINT DRIVER_NATIONALITY_dnPK PRIMARY KEY (DriverID, Nationality)
);

CREATE TABLE STAFF
(
    StaffID        INT IDENTITY,
    StaffName      VARCHAR(100) NOT NULL,
    StaffType      VARCHAR(30)  NOT NULL,
    DateOfBirth    DATE,
    ContactEmail   VARCHAR(100),
    ConstructorID  INT          NOT NULL,
    CONSTRAINT STAFF_stfPK PRIMARY KEY (StaffID),
    CONSTRAINT STAFF_stfTypeCK CHECK (StaffType COLLATE Latin1_General_CS_AS
        IN ('Team Principal', 'Race Engineer', 'Mechanic', 'Strategist', 'Other')),
    CONSTRAINT STAFF_stfDobCK CHECK (DateOfBirth >= '1900-01-01'
                                     AND DateOfBirth <= CAST(GETDATE() AS DATE))
);

CREATE TABLE STAFF_NATIONALITY
(
    StaffID      INT         NOT NULL,
    Nationality  VARCHAR(50) NOT NULL,
    CONSTRAINT STAFF_NATIONALITY_snPK PRIMARY KEY (StaffID, Nationality)
);

CREATE TABLE TEAM_PRINCIPAL
(
    StaffID        INT     NOT NULL,
    IsOwner        BIT     NOT NULL,
    AppointedDate  DATE,
    CONSTRAINT TEAM_PRINCIPAL_tpPK PRIMARY KEY (StaffID)
);

CREATE TABLE RACE_ENGINEER
(
    StaffID       INT NOT NULL,
    Specialty     VARCHAR(50),
    LicenceLevel  VARCHAR(30),
    CONSTRAINT RACE_ENGINEER_rePK PRIMARY KEY (StaffID)
);

CREATE TABLE CONTRACT
(
    ConstructorID  INT  NOT NULL,
    DriverID       INT  NOT NULL,
    StartDate      DATE NOT NULL,
    EndDate        DATE,
    Role           VARCHAR(30),
    CarNumber      INT,
    ContractType   VARCHAR(30),
    SalaryUSD      INT,
    CONSTRAINT CONTRACT_conPK PRIMARY KEY (ConstructorID, DriverID, StartDate),
    CONSTRAINT CONTRACT_conEndCK    CHECK (EndDate IS NULL OR EndDate >= StartDate),
    CONSTRAINT CONTRACT_conCarCK    CHECK (CarNumber BETWEEN 1 AND 99),
    CONSTRAINT CONTRACT_conSalaryCK CHECK (SalaryUSD >= 0),
    CONSTRAINT CONTRACT_conRoleCK   CHECK (Role COLLATE Latin1_General_CS_AS
        IN ('Race Driver', 'Reserve Driver', 'Test Driver')),
    CONSTRAINT CONTRACT_conTypeCK   CHECK (ContractType COLLATE Latin1_General_CS_AS
        IN ('Permanent', 'Fixed Term', 'Per Race'))
);

CREATE TABLE CONTRACT_AUDIT
(
    ConstructorID  INT,
    DriverID       INT,
    StartDate      DATE,
    Audit_msg      VARCHAR(50),
    Audit_date     DATETIME2 NOT NULL
        CONSTRAINT CONTRACT_AUDIT_dateDF DEFAULT SYSDATETIME(),
    CONSTRAINT CONTRACT_AUDIT_msgCK CHECK (Audit_msg IN
        ('Insert trigger executed', 'Update trigger executed', 'Delete trigger executed'))
);

CREATE TABLE ENGINE_SUPPLIER (
    SupplierID        INT           NOT NULL,
    Supplier_Name     VARCHAR(100)  NOT NULL,
    Country           VARCHAR(50)   NOT NULL,
    FoundedYear       INT,
    HeadquartersCity  VARCHAR(50),
    EngineModel       VARCHAR(50),
    CONSTRAINT ENGINE_SUPPLIER_supPK      PRIMARY KEY (SupplierID),
    CONSTRAINT ENGINE_SUPPLIER_nameUQ     UNIQUE (Supplier_Name),
    CONSTRAINT ENGINE_SUPPLIER_yearCK     CHECK (FoundedYear IS NULL OR FoundedYear BETWEEN 1800 AND 2100)
);

CREATE TABLE POWER_UNIT_COMPONENT (
    ComponentID      INT           NOT NULL,
    SerialNo         VARCHAR(50)   NOT NULL,
    ComponentType    VARCHAR(10)   NOT NULL,
    MileageKm        DECIMAL(10,2) NOT NULL DEFAULT 0,
    ManufactureDate  DATE,
    Status           VARCHAR(20),
    SupplierID       INT           NOT NULL,
    CONSTRAINT POWER_UNIT_COMPONENT_pucPK     PRIMARY KEY (ComponentID),
    CONSTRAINT POWER_UNIT_COMPONENT_serialUQ  UNIQUE (SerialNo),
    CONSTRAINT POWER_UNIT_COMPONENT_supFK     FOREIGN KEY (SupplierID)
        REFERENCES ENGINE_SUPPLIER (SupplierID),
    CONSTRAINT POWER_UNIT_COMPONENT_typeCK    CHECK (ComponentType IN ('ICE','TC','MGU-H','MGU-K','ES','CE','EX')),
    CONSTRAINT POWER_UNIT_COMPONENT_mileCK    CHECK (MileageKm >= 0),
    CONSTRAINT POWER_UNIT_COMPONENT_statusCK  CHECK (Status IS NULL OR Status IN ('Active','Spare','Retired'))
);

CREATE TABLE CAR (
    CarID          INT           NOT NULL,
    LaunchDate     DATE,
    WeightKg       DECIMAL(6,1),
    ChassisName    VARCHAR(30)   NOT NULL,
    CarModel       VARCHAR(60),
    WheelbaseMm    INT,
    SeasonYear     INT           NOT NULL,
    ConstructorID  INT           NOT NULL,
    CONSTRAINT CAR_carPK         PRIMARY KEY (CarID),
    CONSTRAINT CAR_ssnFK         FOREIGN KEY (SeasonYear)
        REFERENCES SEASON (SeasonYear),
    CONSTRAINT CAR_chassisUQ     UNIQUE (SeasonYear, ChassisName),
    CONSTRAINT CAR_ssnConUQ      UNIQUE (SeasonYear, ConstructorID),
    CONSTRAINT CAR_weightCK      CHECK (WeightKg IS NULL OR WeightKg > 0),
    CONSTRAINT CAR_wheelbaseCK   CHECK (WheelbaseMm IS NULL OR WheelbaseMm > 0),
    CONSTRAINT CAR_launchCK      CHECK (LaunchDate IS NULL OR YEAR(LaunchDate) BETWEEN SeasonYear - 1 AND SeasonYear)
);

CREATE TABLE ALLOCATION_LIMIT (
    SeasonYear            INT           NOT NULL,
    ComponentType         VARCHAR(10)   NOT NULL,
    RegulationArticle     VARCHAR(50),
    FirstExcessPenalty    INT,
    FurtherExcessPenalty  INT,
    MaxPerDriver          INT           NOT NULL,
    EffectiveFromRound    INT           DEFAULT 1,
    Description           VARCHAR(255),
    CONSTRAINT ALLOCATION_LIMIT_alPK       PRIMARY KEY (SeasonYear, ComponentType),
    CONSTRAINT ALLOCATION_LIMIT_ssnFK      FOREIGN KEY (SeasonYear)
        REFERENCES SEASON (SeasonYear),
    CONSTRAINT ALLOCATION_LIMIT_typeCK     CHECK (ComponentType IN ('ICE','TC','MGU-H','MGU-K','ES','CE','EX')),
    CONSTRAINT ALLOCATION_LIMIT_maxCK      CHECK (MaxPerDriver > 0),
    CONSTRAINT ALLOCATION_LIMIT_firstCK    CHECK (FirstExcessPenalty IS NULL OR FirstExcessPenalty >= 0),
    CONSTRAINT ALLOCATION_LIMIT_furtherCK  CHECK (FurtherExcessPenalty IS NULL OR FurtherExcessPenalty >= 0),
    CONSTRAINT ALLOCATION_LIMIT_roundCK    CHECK (EffectiveFromRound IS NULL OR EffectiveFromRound >= 1)
);

CREATE TABLE COMPONENT_ALLOCATION (
    AllocationID    INT   NOT NULL,
    AllocationDate  DATE  NOT NULL,
    RemovedDate     DATE,
    SeasonYear      INT   NOT NULL,
    ComponentID     INT   NOT NULL,
    DriverID        INT   NOT NULL,
    CONSTRAINT COMPONENT_ALLOCATION_alcPK     PRIMARY KEY (AllocationID),
    CONSTRAINT COMPONENT_ALLOCATION_compFK    FOREIGN KEY (ComponentID)
        REFERENCES POWER_UNIT_COMPONENT (ComponentID),
    CONSTRAINT COMPONENT_ALLOCATION_ssnFK     FOREIGN KEY (SeasonYear)
        REFERENCES SEASON (SeasonYear),
    CONSTRAINT COMPONENT_ALLOCATION_compDtUQ  UNIQUE (ComponentID, AllocationDate),
    CONSTRAINT COMPONENT_ALLOCATION_ssnCK     CHECK (YEAR(AllocationDate) = SeasonYear),
    CONSTRAINT COMPONENT_ALLOCATION_removeCK  CHECK (RemovedDate IS NULL OR RemovedDate >= AllocationDate)
);

CREATE TABLE Scoring_Rule(
    SeasonYear INT NOT NULL,
    SessionType VARCHAR(15) NOT NULL,
    FastestLapBonus TINYINT NOT NULL,

    CONSTRAINT pk_scoring_rule
        PRIMARY KEY (SeasonYear, SessionType),

    CONSTRAINT chk_scoring_year
        CHECK (SeasonYear >= 1950),

    CONSTRAINT chk_scoring_session_type
        CHECK (SessionType IN ('Race', 'Sprint')),

    CONSTRAINT chk_fastest_lap_bonus
        CHECK (FastestLapBonus >= 0)
);

CREATE TABLE Point_Scheme(
    SeasonYear INT NOT NULL,
    SessionType VARCHAR(15) NOT NULL,
    Position TINYINT NOT NULL,
    Points DECIMAL(4,1) NOT NULL,
    PointsDescription VARCHAR(100) NOT NULL,

    CONSTRAINT pk_point_scheme
        PRIMARY KEY (SeasonYear, SessionType, Position),

    CONSTRAINT fk_point_scheme_rule
        FOREIGN KEY (SeasonYear, SessionType)
        REFERENCES Scoring_Rule (SeasonYear, SessionType)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT chk_point_position
        CHECK (Position >= 1),

    CONSTRAINT chk_points_non_negative
        CHECK (Points >= 0)
);

CREATE TABLE Result(
    ResultID INT NOT NULL,
    FinishPos TINYINT NULL,
    PointsAwarded DECIMAL(4,1) NOT NULL,
    LapsCompleted SMALLINT NOT NULL,
    GridPos TINYINT NOT NULL,
    ResultStatus VARCHAR(20) NOT NULL,
    SessionID INT NOT NULL,
    DriverID INT NOT NULL,

    CONSTRAINT pk_ResultID
        PRIMARY KEY (ResultID),

    CONSTRAINT uq_SD_ID
        UNIQUE (SessionID, DriverID),

    CONSTRAINT chk_FinishPos
        CHECK (FinishPos >= 1),

    CONSTRAINT chk_points_awarded
        CHECK (PointsAwarded >= 0),

    CONSTRAINT chk_laps_completed
        CHECK (LapsCompleted >= 0),

    CONSTRAINT chk_Grid_position
        CHECK (GridPos >= 0),

    CONSTRAINT chk_restrict_results
        CHECK (ResultStatus IN ('Finished','Lapped','DNF','DNS','DSQ')),

    CONSTRAINT chk_coupling_RS_finishpos
        CHECK (
            (ResultStatus IN ('Finished','Lapped') AND FinishPos IS NOT NULL)
            OR
            (ResultStatus IN ('DNF','DNS','DSQ') AND FinishPos IS NULL)
        )
);

CREATE TABLE Penalty(
    PenaltyID INT NOT NULL,
    PenaltyType VARCHAR(30) NOT NULL,
    GridPlaces TINYINT NULL,
    Seconds DECIMAL(5,2) NULL,
    Reason VARCHAR(200) NOT NULL,
    IssuedLap SMALLINT NULL,
    ResultID INT NOT NULL,

    CONSTRAINT pk_penalty
        PRIMARY KEY (PenaltyID),

    CONSTRAINT fk_resultID
        FOREIGN KEY (ResultID)
        REFERENCES Result (ResultID)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT chk_penaltype
        CHECK (PenaltyType IN ('Time Penalty', 'Drive-Through','Stop-Go','Grid Penalty','Reprimand','Disqualification')),

    CONSTRAINT chk_grid_places
        CHECK (GridPlaces >= 1),

    CONSTRAINT chk_seconds
        CHECK (Seconds > 0),

    CONSTRAINT chk_issued_lap
        CHECK (IssuedLap >= 1),

    CONSTRAINT chk_coupling_PT_Sec_Gp
        CHECK (
            (PenaltyType = 'Time Penalty' AND Seconds IS NOT NULL AND GridPlaces IS NULL)
            OR
            (PenaltyType = 'Grid Penalty' AND GridPlaces IS NOT NULL AND Seconds IS NULL)
            OR
            (PenaltyType IN ('Drive-Through','Stop-Go','Reprimand','Disqualification') AND Seconds IS NULL AND GridPlaces IS NULL)
        )
);

CREATE TABLE Lap_time(
    ResultID INT NOT NULL,
    LapNo SMALLINT NOT NULL,
    Sector1Ms INT NOT NULL,
    Sector2Ms INT NOT NULL,
    Sector3Ms INT NOT NULL,
    IsPersonalBest BIT NOT NULL,

    CONSTRAINT pk_Lap_time
        PRIMARY KEY (ResultID, LapNo),

    CONSTRAINT fk_result_ID
        FOREIGN KEY (ResultID)
        REFERENCES Result (ResultID)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT chk_lap_no
        CHECK (LapNo >= 1),

    CONSTRAINT chk_sector_value
        CHECK (
            Sector1Ms BETWEEN 1 AND 600000
            AND
            Sector2Ms BETWEEN 1 AND 600000
            AND
            Sector3Ms BETWEEN 1 AND 600000
        )
);

CREATE TABLE TYRE_COMPOUND (
    CompoundID    INT           NOT NULL,
    CompoundName  VARCHAR(20)   NOT NULL,
    Hardness      INT,
    CONSTRAINT TYRE_COMPOUND_tcPK     PRIMARY KEY (CompoundID),
    CONSTRAINT TYRE_COMPOUND_nameUQ   UNIQUE (CompoundName),
    CONSTRAINT TYRE_COMPOUND_nameCK   CHECK (CompoundName IN ('C1','C2','C3','C4','C5','Intermediate','Wet')),
    CONSTRAINT TYRE_COMPOUND_hardCK   CHECK (
           (CompoundName IN ('C1','C2','C3','C4','C5') AND Hardness BETWEEN 1 AND 5)
        OR (CompoundName IN ('Intermediate','Wet')     AND Hardness IS NULL))
);

CREATE TABLE GP_TYRE_ALLOCATION (
    GPID        INT           NOT NULL,
    CompoundID  INT           NOT NULL,
    TyreLabel   VARCHAR(20)   NOT NULL,
    CONSTRAINT GP_TYRE_ALLOCATION_gaPK      PRIMARY KEY (GPID, CompoundID),
    CONSTRAINT GP_TYRE_ALLOCATION_labelUQ   UNIQUE (GPID, TyreLabel),
    CONSTRAINT GP_TYRE_ALLOCATION_cmpFK     FOREIGN KEY (CompoundID)
        REFERENCES TYRE_COMPOUND (CompoundID),
    CONSTRAINT GP_TYRE_ALLOCATION_labelCK   CHECK (TyreLabel IN ('Hard','Medium','Soft','Intermediate','Wet'))
);

CREATE TABLE TYRE_SET (
    TyreSetID   INT           IDENTITY NOT NULL,
    SerialNo    VARCHAR(30)   NOT NULL,
    GPID        INT           NOT NULL,
    CompoundID  INT           NOT NULL,
    CONSTRAINT TYRE_SET_tsPK        PRIMARY KEY (TyreSetID),
    CONSTRAINT TYRE_SET_serialUQ    UNIQUE (SerialNo),
    CONSTRAINT TYRE_SET_allocFK     FOREIGN KEY (GPID, CompoundID)
        REFERENCES GP_TYRE_ALLOCATION (GPID, CompoundID)
);

CREATE TABLE STINT (
    StintID          INT            IDENTITY NOT NULL,
    StintNo          INT            NOT NULL,
    StartLap         INT            NOT NULL,
    EndLap           INT,
    TyreAgeAtStart   INT            NOT NULL DEFAULT 0,
    FuelLoadStartKg  DECIMAL(5,1),
    TyreSetID        INT            NOT NULL,
    ResultID         INT            NOT NULL,
    CONSTRAINT STINT_stPK         PRIMARY KEY (StintID),
    CONSTRAINT STINT_tsFK         FOREIGN KEY (TyreSetID)
        REFERENCES TYRE_SET (TyreSetID),
    CONSTRAINT STINT_resNoUQ      UNIQUE (ResultID, StintNo),
    CONSTRAINT STINT_noCK         CHECK (StintNo >= 1),
    CONSTRAINT STINT_startCK      CHECK (StartLap >= 1),
    CONSTRAINT STINT_endCK        CHECK (EndLap IS NULL OR EndLap >= StartLap),
    CONSTRAINT STINT_ageCK        CHECK (TyreAgeAtStart >= 0),
    CONSTRAINT STINT_fuelCK       CHECK (FuelLoadStartKg IS NULL OR FuelLoadStartKg >= 0)
);

CREATE TABLE PITSTOP (
    ResultID          INT           NOT NULL,
    StopNo            INT           NOT NULL,
    Lap               INT           NOT NULL,
    DurationMs        INT,
    StationaryTimeMs  INT,
    IsUnderSafetyCar  BIT           NOT NULL DEFAULT 0,
    StopReason        VARCHAR(30)   NOT NULL,
    CONSTRAINT PITSTOP_psPK          PRIMARY KEY (ResultID, StopNo),
    CONSTRAINT PITSTOP_noCK          CHECK (StopNo >= 1),
    CONSTRAINT PITSTOP_lapCK         CHECK (Lap >= 1),
    CONSTRAINT PITSTOP_durCK         CHECK (DurationMs IS NULL OR DurationMs > 0),
    CONSTRAINT PITSTOP_statCK        CHECK (StationaryTimeMs IS NULL OR StationaryTimeMs > 0),
    CONSTRAINT PITSTOP_orderCK       CHECK (DurationMs IS NULL OR StationaryTimeMs IS NULL
                                            OR StationaryTimeMs <= DurationMs),
    CONSTRAINT PITSTOP_reasonCK      CHECK (StopReason IN ('Tyre change','Damage repair','Penalty served','Other'))
);

ALTER TABLE CIRCUIT
ADD NumberOfTurns INT NULL;
GO

ALTER TABLE CIRCUIT
ADD CONSTRAINT CIRCUIT_turnsPOSIT CHECK(NumberOfTurns > 0);

ALTER TABLE WEEKEND_SESSION
ADD CONSTRAINT WEEKEND_track_def_value DEFAULT 'Dry' FOR TrackCondition;

ALTER TABLE WEEKEND_SESSION
ALTER COLUMN WeatherCondition VARCHAR(30) NOT NULL;

ALTER TABLE CIRCUIT
DROP CONSTRAINT CIRCUIT_turnsPOSIT;

ALTER TABLE CIRCUIT
DROP COLUMN NumberOfTurns;
GO

ALTER TABLE DRIVER_NATIONALITY
ADD CONSTRAINT DRIVER_NATIONALITY_dnDrvFK
FOREIGN KEY (DriverID) REFERENCES DRIVER (DriverID)
ON DELETE CASCADE;

ALTER TABLE DRIVER_NATIONALITY
ADD CONSTRAINT DRIVER_NATIONALITY_dnNatFK
FOREIGN KEY (Nationality) REFERENCES NATIONALITY (Nationality)
ON UPDATE CASCADE;

ALTER TABLE STAFF
ADD CONSTRAINT STAFF_stfCtrFK
FOREIGN KEY (ConstructorID) REFERENCES CONSTRUCTOR (ConstructorID);

ALTER TABLE STAFF_NATIONALITY
ADD CONSTRAINT STAFF_NATIONALITY_snStfFK
FOREIGN KEY (StaffID) REFERENCES STAFF (StaffID)
ON DELETE CASCADE;

ALTER TABLE STAFF_NATIONALITY
ADD CONSTRAINT STAFF_NATIONALITY_snNatFK
FOREIGN KEY (Nationality) REFERENCES NATIONALITY (Nationality)
ON UPDATE CASCADE;

ALTER TABLE TEAM_PRINCIPAL
ADD CONSTRAINT TEAM_PRINCIPAL_tpStfFK
FOREIGN KEY (StaffID) REFERENCES STAFF (StaffID)
ON DELETE CASCADE;

ALTER TABLE RACE_ENGINEER
ADD CONSTRAINT RACE_ENGINEER_reStfFK
FOREIGN KEY (StaffID) REFERENCES STAFF (StaffID)
ON DELETE CASCADE;

ALTER TABLE CONTRACT
ADD CONSTRAINT CONTRACT_conCtrFK
FOREIGN KEY (ConstructorID) REFERENCES CONSTRUCTOR (ConstructorID);

ALTER TABLE CONTRACT
ADD CONSTRAINT CONTRACT_conDrvFK
FOREIGN KEY (DriverID) REFERENCES DRIVER (DriverID);

ALTER TABLE CAR
ADD CONSTRAINT CAR_ctrFK
FOREIGN KEY (ConstructorID) REFERENCES CONSTRUCTOR (ConstructorID);

ALTER TABLE COMPONENT_ALLOCATION
ADD CONSTRAINT COMPONENT_ALLOCATION_drvFK
FOREIGN KEY (DriverID) REFERENCES DRIVER (DriverID);

ALTER TABLE Scoring_Rule
ADD CONSTRAINT fk_scoring_rule_season
FOREIGN KEY (SeasonYear) REFERENCES SEASON (SeasonYear);

ALTER TABLE Result
ADD CONSTRAINT fk_session_result
FOREIGN KEY (SessionID) REFERENCES WEEKEND_SESSION (SessionID);

ALTER TABLE Result
ADD CONSTRAINT fk_result_driver
FOREIGN KEY (DriverID) REFERENCES DRIVER (DriverID);

ALTER TABLE GP_TYRE_ALLOCATION
ADD CONSTRAINT GP_TYRE_ALLOCATION_gpFK
FOREIGN KEY (GPID) REFERENCES GRAND_PRIX (GPID);

ALTER TABLE STINT
ADD CONSTRAINT STINT_resFK
FOREIGN KEY (ResultID) REFERENCES Result (ResultID);

ALTER TABLE PITSTOP
ADD CONSTRAINT PITSTOP_resFK
FOREIGN KEY (ResultID) REFERENCES Result (ResultID);

INSERT INTO SEASON (SeasonYear, TotalRounds, RegulationEra, StartDate, EndDate, BudgetCapUSD)
VALUES (2025, 24, 'Ground Effect Era', '2025-03-16', '2025-12-07', 135000000);

INSERT INTO CIRCUIT (Circuit_Name, Country, City, LengthKm, Latitude, Longitude) VALUES
('Albert Park Grand Prix Circuit', 'Australia', 'Melbourne', 5.278, -37.8497, 144.968),
('Shanghai International Circuit', 'China', 'Shanghai', 5.451, 31.3389, 121.22),
('Suzuka Circuit', 'Japan', 'Suzuka', 5.807, 34.8431, 136.541),
('Miami International Autodrome', 'USA', 'Miami', 5.412, 25.9581, -80.2389),
('Circuit de Spa-Francorchamps', 'Belgium', 'Spa', 7.004, 50.4372, 5.97139),
('Circuit of the Americas', 'USA', 'Austin', 5.513, 30.1328, -97.6411),
(N'Autódromo José Carlos Pace', 'Brazil', N'São Paulo', 4.309, -23.7036, -46.6997);

INSERT INTO GRAND_PRIX (GP_Name, RoundNO, StartDate, RaceDate, SeasonYear, CircuitID) VALUES
('Australian Grand Prix', 1, '2025-03-14', '2025-03-16', 2025, 1),
('Chinese Grand Prix', 2, '2025-03-21', '2025-03-23', 2025, 2),
('Japanese Grand Prix', 3, '2025-04-04', '2025-04-06', 2025, 3),
('Miami Grand Prix', 6, '2025-05-02', '2025-05-04', 2025, 4),
('Belgian Grand Prix', 13, '2025-07-25', '2025-07-27', 2025, 5),
('United States Grand Prix', 19, '2025-10-17', '2025-10-19', 2025, 6),
(N'São Paulo Grand Prix', 21, '2025-11-07', '2025-11-09', 2025, 7);

INSERT INTO WEEKEND_SESSION (SessionType, StartDateTime, EndDateTime, TrackCondition, WeatherCondition, GPID) VALUES
('Practice',   '2025-03-14 01:30:00', '2025-03-14 02:30:00', 'Dry', 'Sunny', 1),
('Qualifying', '2025-03-15 05:00:00', '2025-03-15 06:00:00', 'Dry', 'Sunny', 1),
('Race',       '2025-03-16 04:00:00', '2025-03-16 06:00:00', 'Wet', 'Rainy', 1),
('Practice',   '2025-03-21 03:30:00', '2025-03-21 04:30:00', 'Dry', 'Sunny', 2),
('Qualifying', '2025-03-22 07:00:00', '2025-03-22 08:00:00', 'Dry', 'Sunny', 2),
('Race',       '2025-03-23 07:00:00', '2025-03-23 09:00:00', 'Dry', 'Sunny', 2),
('Practice',   '2025-04-04 02:30:00', '2025-04-04 03:30:00', 'Dry', 'Sunny', 3),
('Qualifying', '2025-04-05 06:00:00', '2025-04-05 07:00:00', 'Dry', 'Sunny', 3),
('Race',       '2025-04-06 05:00:00', '2025-04-06 07:00:00', 'Dry', 'Sunny', 3),
('Practice',   '2025-05-02 16:30:00', '2025-05-02 17:30:00', 'Dry', 'Sunny', 4),
('Qualifying', '2025-05-03 20:00:00', '2025-05-03 21:00:00', 'Dry', 'Sunny', 4),
('Race',       '2025-05-04 20:00:00', '2025-05-04 22:00:00', 'Dry', 'Sunny', 4),
('Practice',   '2025-07-25 10:30:00', '2025-07-25 11:30:00', 'Dry', 'Cloudy', 5),
('Qualifying', '2025-07-26 14:00:00', '2025-07-26 15:00:00', 'Dry', 'Cloudy', 5),
('Race',       '2025-07-27 13:00:00', '2025-07-27 15:00:00', 'Wet', 'Rainy', 5);

INSERT INTO PRACTICE (SessionID, PracticeNo) VALUES (1,1),(4,1),(7,1),(10,1),(13,1);
INSERT INTO QUALIFYING (SessionID, QualifyingFormat) VALUES
(2,'Standard'),(5,'Standard'),(8,'Standard'),(11,'Standard'),(14,'Standard');
INSERT INTO RACE (SessionID, ScheduledLaps, IsHalfPoints) VALUES
(3,58,0),(6,56,0),(9,53,0),(12,57,0),(15,44,0);

INSERT INTO WEEKEND_SESSION (SessionType, StartDateTime, EndDateTime, TrackCondition, WeatherCondition, GPID) VALUES
('Sprint', '2025-03-22 03:00:00', '2025-03-22 03:30:00', 'Dry', 'Sunny', 2),
('Sprint', '2025-05-03 16:00:00', '2025-05-03 16:30:00', 'Dry', 'Sunny', 4),
('Sprint', '2025-07-26 10:00:00', '2025-07-26 10:30:00', 'Dry', 'Cloudy', 5),
('Sprint', '2025-10-18 17:00:00', '2025-10-18 17:30:00', 'Dry', 'Sunny', 6),
('Sprint', '2025-11-08 14:00:00', '2025-11-08 14:30:00', 'Dry', 'Sunny', 7);
INSERT INTO SPRINT (SessionID)
SELECT SessionID FROM WEEKEND_SESSION WHERE SessionType = 'Sprint';

INSERT INTO NATIONALITY VALUES ('British');
INSERT INTO NATIONALITY VALUES ('German');
INSERT INTO NATIONALITY VALUES ('Dutch');

INSERT INTO CONSTRUCTOR (Constructor_Name, BaseCountry, FoundedYear, HeadquartersCity, TeamColorHex)
VALUES
('Mercedes',       'United Kingdom', 1954, 'Brackley',      '#27F4D2'),
('McLaren',        'United Kingdom', 1963, 'Woking',        '#FF8000'),
('Red Bull Racing','United Kingdom', 2005, 'Milton Keynes', '#3671C6'),
('Ferrari',        'Italy',          1929, 'Maranello',     '#E8002D'),
('Aston Martin',   'United Kingdom', 2021, 'Silverstone',   '#229971'),
('Williams',       'United Kingdom', 1977, 'Grove',         '#64C4FF'),
('Haas',           'United States',  2016, 'Kannapolis',    '#B6BABD');

INSERT INTO DRIVER (Code, FirstName, LastName, DateOfBirth)
VALUES
('HAM', 'Lewis',    'Hamilton',   '1985-01-07'),
('NOR', 'Lando',    'Norris',     '1999-11-13'),
('RUS', 'George',   'Russell',    '1998-02-15'),
('VER', 'Max',      'Verstappen', '1997-09-30'),
('HUL', 'Nico',     'Hulkenberg', '1987-08-19'),
('MSC', 'Mick',     'Schumacher', '1999-03-22'),
('DEV', 'Nyck',     'de Vries',   '1995-02-06');

INSERT INTO DRIVER_NATIONALITY (DriverID, Nationality)
VALUES
(1, 'British'),
(2, 'British'),
(3, 'British'),
(4, 'Dutch'),
(5, 'German'),
(6, 'German'),
(7, 'Dutch');

INSERT INTO STAFF (StaffName, StaffType, DateOfBirth, ContactEmail, ConstructorID)
VALUES
('James Whitfield', 'Team Principal', '1972-03-14', 'j.whitfield@example.com', 1),
('Klaus Brandt',    'Team Principal', '1968-07-22', 'k.brandt@example.com',    2),
('Pieter de Wit',   'Team Principal', '1975-11-02', 'p.dewit@example.com',     3),
('Oliver Hartley',  'Team Principal', '1970-05-30', 'o.hartley@example.com',   4),
('Stefan Keller',   'Team Principal', '1966-09-18', 's.keller@example.com',    5),
('Emma Clarke',     'Race Engineer',  '1985-01-25', 'e.clarke@example.com',    1),
('Lena Fischer',    'Race Engineer',  '1988-06-09', 'l.fischer@example.com',   2),
('Daan Visser',     'Race Engineer',  '1990-12-12', 'd.visser@example.com',    3),
('Thomas Becker',   'Race Engineer',  '1983-04-04', 't.becker@example.com',    4),
('Harry Preston',   'Race Engineer',  '1987-08-27', 'h.preston@example.com',   5);

INSERT INTO STAFF_NATIONALITY (StaffID, Nationality)
VALUES
(1,  'British'),
(2,  'German'),
(3,  'Dutch'),
(4,  'British'),
(5,  'German'),
(6,  'British'),
(7,  'German'),
(8,  'Dutch'),
(9,  'German'),
(10, 'British');

INSERT INTO TEAM_PRINCIPAL (StaffID, IsOwner, AppointedDate)
VALUES
(1, 1, '2019-01-15'),
(2, 0, '2021-03-01'),
(3, 0, '2018-06-10'),
(4, 0, '2022-01-01'),
(5, 1, '2020-02-20');

INSERT INTO RACE_ENGINEER (StaffID, Specialty, LicenceLevel)
VALUES
(6,  'Aerodynamics',     'Level 3'),
(7,  'Powertrain',       'Level 2'),
(8,  'Vehicle Dynamics', 'Level 3'),
(9,  'Strategy',         'Level 2'),
(10, 'Data Analysis',    'Level 1');

INSERT INTO CONTRACT (ConstructorID, DriverID, StartDate, EndDate, Role, CarNumber, ContractType, SalaryUSD)
VALUES
(1, 1, '2023-01-01', '2024-12-31', 'Race Driver', 44, 'Fixed Term', 35000000),
(1, 3, '2022-01-01', NULL,         'Race Driver', 63, 'Permanent',  15000000),
(2, 2, '2023-01-01', NULL,         'Race Driver',  4, 'Permanent',  12000000),
(3, 4, '2021-01-01', '2028-12-31', 'Race Driver',  1, 'Fixed Term', 55000000),
(7, 5, '2023-01-01', '2024-12-31', 'Race Driver', 27, 'Fixed Term',  5000000),
(7, 6, '2021-01-01', '2022-12-31', 'Race Driver', 47, 'Fixed Term',  1000000),
(6, 7, '2022-09-02', '2022-09-11', 'Race Driver', 45, 'Per Race',     200000);

INSERT INTO ENGINE_SUPPLIER (SupplierID, Supplier_Name, Country, FoundedYear, HeadquartersCity, EngineModel) VALUES (1, 'Mercedes-AMG High Performance Powertrains', 'United Kingdom', 1995, 'Brixworth', 'M16 E Performance');
INSERT INTO ENGINE_SUPPLIER (SupplierID, Supplier_Name, Country, FoundedYear, HeadquartersCity, EngineModel) VALUES (2, 'Ferrari', 'Italy', 1947, 'Maranello', '066/12');
INSERT INTO ENGINE_SUPPLIER (SupplierID, Supplier_Name, Country, FoundedYear, HeadquartersCity, EngineModel) VALUES (3, 'Honda RBPT', 'Japan', 1948, 'Tokyo', 'RBPTH002');
INSERT INTO ENGINE_SUPPLIER (SupplierID, Supplier_Name, Country, FoundedYear, HeadquartersCity, EngineModel) VALUES (4, 'Renault', 'France', 1899, 'Viry-Chatillon', 'E-Tech RE25');

INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (1, 'MERC-ICE-2025', 'ICE', 'Active', 1);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (2, 'MERC-TC-2025', 'TC', 'Active', 1);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (3, 'MERC-MGU-H-2025', 'MGU-H', 'Active', 1);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (4, 'MERC-MGU-K-2025', 'MGU-K', 'Active', 1);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (5, 'MERC-ES-2025', 'ES', 'Active', 1);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (6, 'MERC-CE-2025', 'CE', 'Active', 1);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (7, 'MERC-EX-2025', 'EX', 'Active', 1);

INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (8, 'FERR-ICE-2025', 'ICE', 'Active', 2);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (9, 'FERR-TC-2025', 'TC', 'Active', 2);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (10, 'FERR-MGU-H-2025', 'MGU-H', 'Active', 2);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (11, 'FERR-MGU-K-2025', 'MGU-K', 'Active', 2);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (12, 'FERR-ES-2025', 'ES', 'Active', 2);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (13, 'FERR-CE-2025', 'CE', 'Active', 2);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (14, 'FERR-EX-2025', 'EX', 'Active', 2);

INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (15, 'HRBPT-ICE-2025', 'ICE', 'Active', 3);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (16, 'HRBPT-TC-2025', 'TC', 'Active', 3);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (17, 'HRBPT-MGU-H-2025', 'MGU-H', 'Active', 3);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (18, 'HRBPT-MGU-K-2025', 'MGU-K', 'Active', 3);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (19, 'HRBPT-ES-2025', 'ES', 'Active', 3);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (20, 'HRBPT-CE-2025', 'CE', 'Active', 3);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (21, 'HRBPT-EX-2025', 'EX', 'Active', 3);

INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (22, 'RENA-ICE-2025', 'ICE', 'Active', 4);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (23, 'RENA-TC-2025', 'TC', 'Active', 4);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (24, 'RENA-MGU-H-2025', 'MGU-H', 'Active', 4);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (25, 'RENA-MGU-K-2025', 'MGU-K', 'Active', 4);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (26, 'RENA-ES-2025', 'ES', 'Active', 4);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (27, 'RENA-CE-2025', 'CE', 'Active', 4);
INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID) VALUES (28, 'RENA-EX-2025', 'EX', 'Active', 4);

INSERT INTO ALLOCATION_LIMIT (SeasonYear, ComponentType, RegulationArticle, FirstExcessPenalty, FurtherExcessPenalty, MaxPerDriver, EffectiveFromRound, Description) VALUES (2025, 'ICE', NULL, 10, 5, 4, 1, 'Internal Combustion Engine');
INSERT INTO ALLOCATION_LIMIT (SeasonYear, ComponentType, RegulationArticle, FirstExcessPenalty, FurtherExcessPenalty, MaxPerDriver, EffectiveFromRound, Description) VALUES (2025, 'TC', NULL, 10, 5, 4, 1, 'Turbocharger');
INSERT INTO ALLOCATION_LIMIT (SeasonYear, ComponentType, RegulationArticle, FirstExcessPenalty, FurtherExcessPenalty, MaxPerDriver, EffectiveFromRound, Description) VALUES (2025, 'MGU-H', NULL, 10, 5, 4, 1, 'Motor Generator Unit-Heat');
INSERT INTO ALLOCATION_LIMIT (SeasonYear, ComponentType, RegulationArticle, FirstExcessPenalty, FurtherExcessPenalty, MaxPerDriver, EffectiveFromRound, Description) VALUES (2025, 'MGU-K', NULL, 10, 5, 4, 1, 'Motor Generator Unit-Kinetic');
INSERT INTO ALLOCATION_LIMIT (SeasonYear, ComponentType, RegulationArticle, FirstExcessPenalty, FurtherExcessPenalty, MaxPerDriver, EffectiveFromRound, Description) VALUES (2025, 'ES', NULL, 10, 5, 2, 1, 'Energy Store');
INSERT INTO ALLOCATION_LIMIT (SeasonYear, ComponentType, RegulationArticle, FirstExcessPenalty, FurtherExcessPenalty, MaxPerDriver, EffectiveFromRound, Description) VALUES (2025, 'CE', NULL, 10, 5, 2, 1, 'Control Electronics');
INSERT INTO ALLOCATION_LIMIT (SeasonYear, ComponentType, RegulationArticle, FirstExcessPenalty, FurtherExcessPenalty, MaxPerDriver, EffectiveFromRound, Description) VALUES (2025, 'EX', NULL, 10, 5, 8, 1, 'Exhaust system');

INSERT INTO CAR (CarID, LaunchDate, WeightKg, ChassisName, CarModel, WheelbaseMm, SeasonYear, ConstructorID) VALUES (1, '2025-02-18', 800, 'MCL39', 'McLaren MCL39', NULL, 2025, (SELECT ConstructorID FROM CONSTRUCTOR WHERE Constructor_Name = 'McLaren'));
INSERT INTO CAR (CarID, LaunchDate, WeightKg, ChassisName, CarModel, WheelbaseMm, SeasonYear, ConstructorID) VALUES (2, '2025-02-18', 800, 'SF-25', 'Ferrari SF-25', NULL, 2025, (SELECT ConstructorID FROM CONSTRUCTOR WHERE Constructor_Name = 'Ferrari'));
INSERT INTO CAR (CarID, LaunchDate, WeightKg, ChassisName, CarModel, WheelbaseMm, SeasonYear, ConstructorID) VALUES (3, '2025-02-18', 800, 'RB21', 'Red Bull RB21', NULL, 2025, (SELECT ConstructorID FROM CONSTRUCTOR WHERE Constructor_Name = 'Red Bull Racing'));
INSERT INTO CAR (CarID, LaunchDate, WeightKg, ChassisName, CarModel, WheelbaseMm, SeasonYear, ConstructorID) VALUES (4, '2025-02-18', 800, 'W16', 'Mercedes W16', NULL, 2025, (SELECT ConstructorID FROM CONSTRUCTOR WHERE Constructor_Name = 'Mercedes'));
INSERT INTO CAR (CarID, LaunchDate, WeightKg, ChassisName, CarModel, WheelbaseMm, SeasonYear, ConstructorID) VALUES (5, '2025-02-18', 800, 'AMR25', 'Aston Martin AMR25', NULL, 2025, (SELECT ConstructorID FROM CONSTRUCTOR WHERE Constructor_Name = 'Aston Martin'));
INSERT INTO CAR (CarID, LaunchDate, WeightKg, ChassisName, CarModel, WheelbaseMm, SeasonYear, ConstructorID) VALUES (7, '2025-02-18', 800, 'VF-25', 'Haas VF-25', NULL, 2025, (SELECT ConstructorID FROM CONSTRUCTOR WHERE Constructor_Name = 'Haas'));
INSERT INTO CAR (CarID, LaunchDate, WeightKg, ChassisName, CarModel, WheelbaseMm, SeasonYear, ConstructorID) VALUES (9, '2025-02-18', 800, 'FW47', 'Williams FW47', NULL, 2025, (SELECT ConstructorID FROM CONSTRUCTOR WHERE Constructor_Name = 'Williams'));

DECLARE @Drv TABLE (Code VARCHAR(10), SupplierID INT);
INSERT INTO @Drv (Code, SupplierID) VALUES
('NOR',1),('PIA',1),('RUS',1),('ANT',1),('ALO',1),('STR',1),('ALB',1),('SAI',1),
('LEC',2),('HAM',2),('OCO',2),('BEA',2),('HUL',2),('BOR',2),
('VER',3),('TSU',3),('LAW',3),('HAD',3),
('GAS',4),('COL',4);

DECLARE @Typ TABLE (ComponentType VARCHAR(10), Cnt INT);
INSERT INTO @Typ (ComponentType, Cnt) VALUES
('ICE',4),('TC',4),('MGU-H',4),('MGU-K',4),('ES',2),('CE',2),('EX',3);

SELECT
    100 + ROW_NUMBER() OVER (ORDER BY d.SupplierID, d.Code, t.ComponentType, n.N) AS ComponentID,
    CASE d.SupplierID WHEN 1 THEN 'MERC' WHEN 2 THEN 'FERR' WHEN 3 THEN 'HRBPT' ELSE 'RENA' END
        + '-' + t.ComponentType + '-2025-' + d.Code + '-' + CAST(n.N AS VARCHAR(2)) AS SerialNo,
    t.ComponentType,
    d.SupplierID,
    d.Code
INTO #Parts
FROM @Drv d
CROSS JOIN @Typ t
JOIN (VALUES (1),(2),(3),(4)) AS n(N) ON n.N <= t.Cnt;

INSERT INTO POWER_UNIT_COMPONENT (ComponentID, SerialNo, ComponentType, Status, SupplierID)
SELECT ComponentID, SerialNo, ComponentType, 'Active', SupplierID
FROM #Parts;

INSERT INTO COMPONENT_ALLOCATION (AllocationID, AllocationDate, SeasonYear, ComponentID, DriverID)
SELECT ROW_NUMBER() OVER (ORDER BY p.ComponentID), '2025-12-05', 2025, p.ComponentID, dr.DriverID
FROM #Parts p
JOIN DRIVER dr ON dr.Code = p.Code;

DROP TABLE #Parts;

INSERT INTO Scoring_Rule (SeasonYear, SessionType, FastestLapBonus)
VALUES
    (2025, 'Race', 0),
    (2025, 'Sprint', 0);

INSERT INTO Point_Scheme (SeasonYear, SessionType, Position, Points, PointsDescription)
VALUES
    (2025, 'Race', 1,  25.0, '1st place - Grand Prix Race'),
    (2025, 'Race', 2,  18.0, '2nd place - Grand Prix Race'),
    (2025, 'Race', 3,  15.0, '3rd place - Grand Prix Race'),
    (2025, 'Race', 4,  12.0, '4th place - Grand Prix Race'),
    (2025, 'Race', 5,  10.0, '5th place - Grand Prix Race'),
    (2025, 'Race', 6,   8.0, '6th place - Grand Prix Race'),
    (2025, 'Race', 7,   6.0, '7th place - Grand Prix Race'),
    (2025, 'Race', 8,   4.0, '8th place - Grand Prix Race'),
    (2025, 'Race', 9,   2.0, '9th place - Grand Prix Race'),
    (2025, 'Race', 10,  1.0, '10th place - Grand Prix Race'),
    (2025, 'Sprint', 1, 8.0, '1st place - Sprint Race'),
    (2025, 'Sprint', 2, 7.0, '2nd place - Sprint Race'),
    (2025, 'Sprint', 3, 6.0, '3rd place - Sprint Race'),
    (2025, 'Sprint', 4, 5.0, '4th place - Sprint Race'),
    (2025, 'Sprint', 5, 4.0, '5th place - Sprint Race'),
    (2025, 'Sprint', 6, 3.0, '6th place - Sprint Race'),
    (2025, 'Sprint', 7, 2.0, '7th place - Sprint Race'),
    (2025, 'Sprint', 8, 1.0, '8th place - Sprint Race');

INSERT INTO Result
    (ResultID, FinishPos, PointsAwarded, LapsCompleted, GridPos, ResultStatus, SessionID, DriverID)
VALUES
    (1, 1,    25.0, 57, 2,  'Finished', 12, 1),
    (2, 2,    18.0, 57, 1,  'Finished', 12, 2),
    (3, 12,   0.0,  56, 0,  'Lapped',   12, 3),
    (4, NULL, 0.0,  34, 6,  'DNF',      12, 4),
    (5, NULL, 0.0,  0,  14, 'DNS',      12, 5),
    (6, NULL, 0.0,  57, 5,  'DSQ',      12, 6),
    (7, 1,    8.0,  19, 1,  'Finished', 17, 1);

INSERT INTO Penalty
    (PenaltyID, PenaltyType, GridPlaces, Seconds, Reason, IssuedLap, ResultID)
VALUES
    (1, 'Time Penalty',     NULL, 5.00,  'Leaving the track and gaining an advantage at Turn 4', 18,   2),
    (2, 'Reprimand',        NULL, NULL,  'Impeding another driver during qualifying',            NULL, 2),
    (3, 'Time Penalty',     NULL, 10.00, 'Causing a collision at Turn 1',                        22,   4),
    (4, 'Grid Penalty',     5,    NULL,  'Unscheduled gearbox component replacement',            NULL, 5),
    (5, 'Disqualification', NULL, NULL,  'Excessive plank skid-block wear in scrutineering',     NULL, 6),
    (6, 'Drive-Through',    NULL, NULL,  'Speeding in the pit lane during safety car period',    31,   3);

INSERT INTO Lap_time
    (ResultID, LapNo, Sector1Ms, Sector2Ms, Sector3Ms, IsPersonalBest)
VALUES
    (1, 1,  29850, 39420, 23810, 0),
    (1, 45, 28910, 38120, 22940, 1),
    (2, 1,  29980, 39610, 23950, 0),
    (2, 48, 29040, 38290, 23050, 1),
    (3, 30, 30420, 40180, 24310, 1),
    (4, 20, 29650, 39110, 23620, 1),
    (7, 15, 29120, 38450, 23180, 1);

INSERT INTO TYRE_COMPOUND (CompoundID, CompoundName, Hardness) VALUES (1, 'C1',           1);
INSERT INTO TYRE_COMPOUND (CompoundID, CompoundName, Hardness) VALUES (2, 'C2',           2);
INSERT INTO TYRE_COMPOUND (CompoundID, CompoundName, Hardness) VALUES (3, 'C3',           3);
INSERT INTO TYRE_COMPOUND (CompoundID, CompoundName, Hardness) VALUES (4, 'C4',           4);
INSERT INTO TYRE_COMPOUND (CompoundID, CompoundName, Hardness) VALUES (5, 'C5',           5);
INSERT INTO TYRE_COMPOUND (CompoundID, CompoundName, Hardness) VALUES (6, 'Intermediate', NULL);
INSERT INTO TYRE_COMPOUND (CompoundID, CompoundName, Hardness) VALUES (7, 'Wet',          NULL);

INSERT INTO GP_TYRE_ALLOCATION (GPID, CompoundID, TyreLabel) VALUES (1, 3, 'Hard');
INSERT INTO GP_TYRE_ALLOCATION (GPID, CompoundID, TyreLabel) VALUES (1, 4, 'Medium');
INSERT INTO GP_TYRE_ALLOCATION (GPID, CompoundID, TyreLabel) VALUES (1, 5, 'Soft');
INSERT INTO GP_TYRE_ALLOCATION (GPID, CompoundID, TyreLabel) VALUES (1, 6, 'Intermediate');
INSERT INTO GP_TYRE_ALLOCATION (GPID, CompoundID, TyreLabel) VALUES (1, 7, 'Wet');

INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-01', 1, 6);
INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-02', 1, 6);
INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-03', 1, 6);
INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-04', 1, 6);
INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-05', 1, 6);
INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-06', 1, 6);
INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-07', 1, 6);

INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-08', 1, 4);
INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-09', 1, 4);
INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-10', 1, 4);
INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-11', 1, 4);
INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-12', 1, 4);
INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-13', 1, 4);
INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-14', 1, 4);

INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-15', 1, 6);
INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-16', 1, 6);
INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-17', 1, 6);
INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-18', 1, 6);
INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-19', 1, 6);
INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-20', 1, 6);
INSERT INTO TYRE_SET (SerialNo, GPID, CompoundID) VALUES ('AUS25-SET-21', 1, 6);

INSERT INTO STINT (StintNo, StartLap, EndLap, TyreAgeAtStart, FuelLoadStartKg, TyreSetID, ResultID) VALUES (1, 1, 4,  0, NULL, 1, 1);
INSERT INTO STINT (StintNo, StartLap, EndLap, TyreAgeAtStart, FuelLoadStartKg, TyreSetID, ResultID) VALUES (1, 1, 4,  0, NULL, 2, 2);
INSERT INTO STINT (StintNo, StartLap, EndLap, TyreAgeAtStart, FuelLoadStartKg, TyreSetID, ResultID) VALUES (1, 1, 4,  0, NULL, 3, 3);
INSERT INTO STINT (StintNo, StartLap, EndLap, TyreAgeAtStart, FuelLoadStartKg, TyreSetID, ResultID) VALUES (1, 1, 4,  0, NULL, 4, 4);
INSERT INTO STINT (StintNo, StartLap, EndLap, TyreAgeAtStart, FuelLoadStartKg, TyreSetID, ResultID) VALUES (1, 1, 4,  0, NULL, 5, 5);
INSERT INTO STINT (StintNo, StartLap, EndLap, TyreAgeAtStart, FuelLoadStartKg, TyreSetID, ResultID) VALUES (1, 1, 33, 0, NULL, 6, 6);
INSERT INTO STINT (StintNo, StartLap, EndLap, TyreAgeAtStart, FuelLoadStartKg, TyreSetID, ResultID) VALUES (1, 1, 33, 0, NULL, 7, 7);

INSERT INTO STINT (StintNo, StartLap, EndLap, TyreAgeAtStart, FuelLoadStartKg, TyreSetID, ResultID) VALUES (2, 5,  34, 0, NULL, 8,  1);
INSERT INTO STINT (StintNo, StartLap, EndLap, TyreAgeAtStart, FuelLoadStartKg, TyreSetID, ResultID) VALUES (2, 5,  57, 0, NULL, 9,  2);
INSERT INTO STINT (StintNo, StartLap, EndLap, TyreAgeAtStart, FuelLoadStartKg, TyreSetID, ResultID) VALUES (2, 5,  34, 0, NULL, 10, 3);
INSERT INTO STINT (StintNo, StartLap, EndLap, TyreAgeAtStart, FuelLoadStartKg, TyreSetID, ResultID) VALUES (2, 5,  57, 0, NULL, 11, 4);
INSERT INTO STINT (StintNo, StartLap, EndLap, TyreAgeAtStart, FuelLoadStartKg, TyreSetID, ResultID) VALUES (2, 5,  57, 0, NULL, 12, 5);
INSERT INTO STINT (StintNo, StartLap, EndLap, TyreAgeAtStart, FuelLoadStartKg, TyreSetID, ResultID) VALUES (2, 34, 57, 0, NULL, 13, 6);
INSERT INTO STINT (StintNo, StartLap, EndLap, TyreAgeAtStart, FuelLoadStartKg, TyreSetID, ResultID) VALUES (2, 34, 57, 0, NULL, 14, 7);

INSERT INTO STINT (StintNo, StartLap, EndLap, TyreAgeAtStart, FuelLoadStartKg, TyreSetID, ResultID) VALUES (3, 35, 57, 0, NULL, 15, 1);
INSERT INTO STINT (StintNo, StartLap, EndLap, TyreAgeAtStart, FuelLoadStartKg, TyreSetID, ResultID) VALUES (3, 35, 57, 0, NULL, 16, 3);

INSERT INTO PITSTOP (ResultID, StopNo, Lap, DurationMs, StationaryTimeMs, IsUnderSafetyCar, StopReason) VALUES (1, 1, 4,  12804, NULL, 1, 'Tyre change');
INSERT INTO PITSTOP (ResultID, StopNo, Lap, DurationMs, StationaryTimeMs, IsUnderSafetyCar, StopReason) VALUES (2, 1, 4,  12938, NULL, 1, 'Tyre change');
INSERT INTO PITSTOP (ResultID, StopNo, Lap, DurationMs, StationaryTimeMs, IsUnderSafetyCar, StopReason) VALUES (3, 1, 4,  12816, NULL, 1, 'Tyre change');
INSERT INTO PITSTOP (ResultID, StopNo, Lap, DurationMs, StationaryTimeMs, IsUnderSafetyCar, StopReason) VALUES (4, 1, 4,  13696, NULL, 1, 'Tyre change');
INSERT INTO PITSTOP (ResultID, StopNo, Lap, DurationMs, StationaryTimeMs, IsUnderSafetyCar, StopReason) VALUES (5, 1, 4,  14129, NULL, 1, 'Tyre change');
INSERT INTO PITSTOP (ResultID, StopNo, Lap, DurationMs, StationaryTimeMs, IsUnderSafetyCar, StopReason) VALUES (6, 1, 33, 18997, NULL, 0, 'Tyre change');
INSERT INTO PITSTOP (ResultID, StopNo, Lap, DurationMs, StationaryTimeMs, IsUnderSafetyCar, StopReason) VALUES (7, 1, 33, 18573, NULL, 0, 'Tyre change');

INSERT INTO PITSTOP (ResultID, StopNo, Lap, DurationMs, StationaryTimeMs, IsUnderSafetyCar, StopReason) VALUES (1, 2, 34, 18464, NULL, 1, 'Tyre change');
INSERT INTO PITSTOP (ResultID, StopNo, Lap, DurationMs, StationaryTimeMs, IsUnderSafetyCar, StopReason) VALUES (3, 2, 34, NULL,  NULL, 1, 'Tyre change');
GO

CREATE TRIGGER GRAND_PRIX_insertTR
ON GRAND_PRIX
FOR INSERT
AS
declare @gpid INT;
declare @gpname NVARCHAR(50);
declare @gaudit VARCHAR(50);

select @gpid = i.GPID from inserted i;
select @gpname = i.GP_Name from inserted i;
select @gaudit = 'Insert trigger executed';

INSERT INTO GRAND_PRIX_AUDIT
VALUES (@gpid,@gpname,@gaudit,getdate());
PRINT 'Trigger successfully executed'
GO

CREATE TRIGGER GRAND_PRIX_updateTR
ON GRAND_PRIX
FOR UPDATE
AS
declare @gpid INT;
declare @gpname NVARCHAR(50);
declare @gaudit VARCHAR(50);

select @gpid = i.GPID from inserted i;
select @gpname = i.GP_Name from inserted i;
select @gaudit = 'Update trigger executed';

INSERT INTO GRAND_PRIX_AUDIT
VALUES (@gpid,@gpname,@gaudit,getdate());
PRINT 'Trigger successfully executed'
GO

CREATE TRIGGER GRAND_PRIX_deleteTR
ON GRAND_PRIX
FOR DELETE
AS
declare @gpid INT;
declare @gpname NVARCHAR(50);
declare @gaudit VARCHAR(50);

select @gpid = d.GPID from deleted d;
select @gpname = d.GP_Name from deleted d;
select @gaudit = 'Delete trigger executed';

INSERT INTO GRAND_PRIX_AUDIT
VALUES (@gpid,@gpname,@gaudit,getdate());
PRINT 'Trigger successfully executed'
GO

CREATE TRIGGER TRG_PRACTICE_TypeCheck
ON PRACTICE
FOR INSERT, UPDATE
AS
declare @sid INT;
declare @stype VARCHAR(15);

select @sid = i.SessionID from inserted i;
select @stype = SessionType from WEEKEND_SESSION where SessionID = @sid;

if @stype <> 'Practice'
begin
    RAISERROR('A PRACTICE row must point to a session of type Practice.', 16, 1);
    ROLLBACK TRANSACTION;
end
GO

CREATE TRIGGER TRG_QUALIFYING_TypeCheck
ON QUALIFYING
FOR INSERT, UPDATE
AS
declare @sid INT;
declare @stype VARCHAR(15);

select @sid = i.SessionID from inserted i;
select @stype = SessionType from WEEKEND_SESSION where SessionID = @sid;

if @stype <> 'Qualifying'
begin
    RAISERROR('A QUALIFYING row must point to a session of type Qualifying.', 16, 1);
    ROLLBACK TRANSACTION;
end
GO

CREATE TRIGGER TRG_SPRINT_TypeCheck
ON SPRINT
FOR INSERT, UPDATE
AS
declare @sid INT;
declare @stype VARCHAR(15);

select @sid = i.SessionID from inserted i;
select @stype = SessionType from WEEKEND_SESSION where SessionID = @sid;

if @stype <> 'Sprint'
begin
    RAISERROR('A SPRINT row must point to a session of type Sprint.', 16, 1);
    ROLLBACK TRANSACTION;
end
GO

CREATE TRIGGER TRG_RACE_TypeCheck
ON RACE
FOR INSERT, UPDATE
AS
declare @sid INT;
declare @stype VARCHAR(15);

select @sid = i.SessionID from inserted i;
select @stype = SessionType from WEEKEND_SESSION where SessionID = @sid;

if @stype <> 'Race'
begin
    RAISERROR('A RACE row must point to a session of type Race.', 16, 1);
    ROLLBACK TRANSACTION;
end
GO

CREATE TRIGGER TRG_WEEKEND_SESSION_TypeLock
ON WEEKEND_SESSION
FOR UPDATE
AS
declare @sid INT;
declare @stype VARCHAR(15);

select @sid = i.SessionID from inserted i;
select @stype = i.SessionType from inserted i;

if (@stype <> 'Practice'   and exists (select 1 from PRACTICE   where SessionID = @sid))
or (@stype <> 'Qualifying' and exists (select 1 from QUALIFYING where SessionID = @sid))
or (@stype <> 'Sprint'     and exists (select 1 from SPRINT     where SessionID = @sid))
or (@stype <> 'Race'       and exists (select 1 from RACE       where SessionID = @sid))
begin
    RAISERROR('SessionType cannot change while a subtype row exists for this session.', 16, 1);
    ROLLBACK TRANSACTION;
end
GO

CREATE TRIGGER TRG_WEEKEND_SESSION_WindowCheck
ON WEEKEND_SESSION
FOR INSERT, UPDATE
AS
declare @gp INT;
declare @start DATETIME2;
declare @gstart DATE;
declare @grace DATE;

select @gp = i.GPID from inserted i;
select @start = i.StartDateTime from inserted i;
select @gstart = StartDate from GRAND_PRIX where GPID = @gp;
select @grace = RaceDate from GRAND_PRIX where GPID = @gp;

if CAST(@start AS DATE) < @gstart or CAST(@start AS DATE) > @grace
begin
    RAISERROR('A session must start between the GP StartDate and RaceDate.', 16, 1);
    ROLLBACK TRANSACTION;
end
GO

CREATE TRIGGER TRG_GRAND_PRIX_SeasonCheck
ON GRAND_PRIX
FOR INSERT, UPDATE
AS
declare @round INT;
declare @race DATE;
declare @year INT;
declare @total INT;
declare @sstart DATE;
declare @send DATE;

select @round = i.RoundNO from inserted i;
select @race = i.RaceDate from inserted i;
select @year = i.SeasonYear from inserted i;
select @total = TotalRounds from SEASON where SeasonYear = @year;
select @sstart = StartDate from SEASON where SeasonYear = @year;
select @send = EndDate from SEASON where SeasonYear = @year;

if @round > @total or @race < @sstart or @race > @send
begin
    RAISERROR('RoundNO or RaceDate falls outside the season.', 16, 1);
    ROLLBACK TRANSACTION;
end
GO

CREATE TRIGGER WEEKEND_SESSION_deleteTR
ON WEEKEND_SESSION
INSTEAD OF DELETE
AS
declare @sid INT;

select @sid = d.SessionID from deleted d;

delete from PRACTICE   where SessionID = @sid;
delete from QUALIFYING where SessionID = @sid;
delete from SPRINT     where SessionID = @sid;
delete from RACE       where SessionID = @sid;
delete from WEEKEND_SESSION where SessionID = @sid;
PRINT 'Session and its subtype row deleted'
GO

CREATE TRIGGER CONTRACT_conInsertTR
ON CONTRACT
FOR INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO CONTRACT_AUDIT (ConstructorID, DriverID, StartDate, Audit_msg)
    SELECT i.ConstructorID, i.DriverID, i.StartDate, 'Insert trigger executed'
    FROM inserted i;

    IF @@ROWCOUNT > 0
        PRINT 'Trigger successfully executed';
END
GO

CREATE TRIGGER CONTRACT_conUpdateTR
ON CONTRACT
FOR UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO CONTRACT_AUDIT (ConstructorID, DriverID, StartDate, Audit_msg)
    SELECT i.ConstructorID, i.DriverID, i.StartDate, 'Update trigger executed'
    FROM inserted i;

    IF @@ROWCOUNT > 0
        PRINT 'Trigger successfully executed';
END
GO

CREATE TRIGGER CONTRACT_conDeleteTR
ON CONTRACT
FOR DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO CONTRACT_AUDIT (ConstructorID, DriverID, StartDate, Audit_msg)
    SELECT d.ConstructorID, d.DriverID, d.StartDate, 'Delete trigger executed'
    FROM deleted d;

    IF @@ROWCOUNT > 0
        PRINT 'Trigger successfully executed';
END
GO

CREATE TRIGGER CONTRACT_conOverlapTR
ON CONTRACT
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted i
        JOIN CONTRACT c
          ON c.DriverID = i.DriverID
         AND NOT (c.ConstructorID = i.ConstructorID AND c.StartDate = i.StartDate)
        WHERE i.StartDate <= ISNULL(c.EndDate, '9999-12-31')
          AND c.StartDate <= ISNULL(i.EndDate, '9999-12-31')
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50001, 'A driver cannot have overlapping contracts.', 1;
    END
END
GO

CREATE TRIGGER TEAM_PRINCIPAL_tpTypeTR
ON TEAM_PRINCIPAL
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted i
        JOIN STAFF s ON s.StaffID = i.StaffID
        WHERE s.StaffType COLLATE Latin1_General_CS_AS <> 'Team Principal'
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50002, 'Staff member is not of type Team Principal.', 1;
    END

    IF EXISTS
    (
        SELECT 1
        FROM inserted i
        JOIN RACE_ENGINEER re ON re.StaffID = i.StaffID
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50003, 'Staff member is already a Race Engineer.', 1;
    END
END
GO

CREATE TRIGGER RACE_ENGINEER_reTypeTR
ON RACE_ENGINEER
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted i
        JOIN STAFF s ON s.StaffID = i.StaffID
        WHERE s.StaffType COLLATE Latin1_General_CS_AS <> 'Race Engineer'
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50004, 'Staff member is not of type Race Engineer.', 1;
    END

    IF EXISTS
    (
        SELECT 1
        FROM inserted i
        JOIN TEAM_PRINCIPAL tp ON tp.StaffID = i.StaffID
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50005, 'Staff member is already a Team Principal.', 1;
    END
END
GO

CREATE TRIGGER TEAM_PRINCIPAL_tpOneTR
ON TEAM_PRINCIPAL
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM STAFF s
        JOIN TEAM_PRINCIPAL tp ON tp.StaffID = s.StaffID
        WHERE s.ConstructorID IN
              (SELECT s2.ConstructorID
               FROM inserted i
               JOIN STAFF s2 ON s2.StaffID = i.StaffID)
        GROUP BY s.ConstructorID
        HAVING COUNT(*) > 1
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50006, 'A team can have only one principal.', 1;
    END
END
GO

CREATE VIEW Driver_contracts (Driver_name, Constructor_name, Start_date, End_date, Car_number, Salary)
AS
SELECT FirstName + ' ' + LastName, Constructor_Name, StartDate, EndDate, CarNumber, SalaryUSD
FROM DRIVER JOIN CONTRACT
ON DRIVER.DriverID = CONTRACT.DriverID
JOIN CONSTRUCTOR
ON CONTRACT.ConstructorID = CONSTRUCTOR.ConstructorID;
GO

CREATE VIEW Constructor_payroll (Constructor_ID, Constructor_name, No_of_contracts, Total_salary)
AS
SELECT k.ConstructorID, k.Constructor_Name, COUNT(*), SUM(c.SalaryUSD)
FROM CONSTRUCTOR k JOIN CONTRACT c
ON k.ConstructorID = c.ConstructorID
GROUP BY k.ConstructorID, k.Constructor_Name;
GO

CREATE VIEW DRIVER_COMPONENT_USAGE AS
SELECT
    a.DriverID,
    a.SeasonYear,
    c.ComponentType,
    COUNT(DISTINCT a.ComponentID) AS PartsUsed,
    l.MaxPerDriver,
    CASE WHEN COUNT(DISTINCT a.ComponentID) > l.MaxPerDriver THEN 'Over Limit' ELSE 'Within Limit' END AS AllocationStatus
FROM COMPONENT_ALLOCATION a
JOIN POWER_UNIT_COMPONENT c ON c.ComponentID = a.ComponentID
JOIN ALLOCATION_LIMIT l ON l.SeasonYear = a.SeasonYear AND l.ComponentType = c.ComponentType
GROUP BY a.DriverID, a.SeasonYear, c.ComponentType, l.MaxPerDriver;
GO

CREATE TRIGGER TRG_COMPONENT_ALLOCATION_DateCheck
ON COMPONENT_ALLOCATION
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN POWER_UNIT_COMPONENT c ON c.ComponentID = i.ComponentID
        WHERE c.ManufactureDate IS NOT NULL
          AND i.AllocationDate < c.ManufactureDate
    )
    BEGIN
        RAISERROR('AllocationDate cannot be before the component ManufactureDate.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

CREATE TRIGGER trg_validate_penalty_lap
ON Penalty
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        INNER JOIN Result r
            ON i.ResultID = r.ResultID
        WHERE i.IssuedLap IS NOT NULL
          AND i.IssuedLap > r.LapsCompleted
    )
    BEGIN
        RAISERROR ('IssuedLap cannot exceed LapsCompleted for the associated Result.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO

CREATE VIEW VW_TYRE_SET_USAGE AS
SELECT  ts.TyreSetID,
        ts.SerialNo,
        ts.GPID,
        ts.CompoundID,
        COUNT(s.StintID)                                   AS StintCount,
        COALESCE(SUM(s.EndLap - s.StartLap + 1), 0)        AS LapsInStints,
        COALESCE(MIN(s.TyreAgeAtStart), 0)
          + COALESCE(SUM(s.EndLap - s.StartLap + 1), 0)    AS TotalLapsRun,
        CASE WHEN MIN(s.TyreAgeAtStart) > 0 THEN 0 ELSE 1 END AS IsNew,
        CASE WHEN COUNT(s.StintID) = 0 THEN 'Allocated' ELSE 'Used' END AS Status
FROM TYRE_SET ts
LEFT JOIN STINT s ON s.TyreSetID = ts.TyreSetID
GROUP BY ts.TyreSetID, ts.SerialNo, ts.GPID, ts.CompoundID;
GO

CREATE VIEW VW_STINT_DETAIL AS
SELECT  s.StintID,
        s.ResultID,
        s.StintNo,
        s.StartLap,
        s.EndLap,
        s.EndLap - s.StartLap + 1 AS StintLaps,
        ts.SerialNo,
        c.CompoundName,
        CASE WHEN c.CompoundName IN ('Intermediate','Wet') THEN c.CompoundName ELSE 'Dry' END AS CompoundType,
        a.TyreLabel,
        CASE a.TyreLabel
             WHEN 'Hard'         THEN 'White'
             WHEN 'Medium'       THEN 'Yellow'
             WHEN 'Soft'         THEN 'Red'
             WHEN 'Intermediate' THEN 'Green'
             WHEN 'Wet'          THEN 'Blue'
        END AS ColorCode
FROM STINT s
JOIN TYRE_SET ts           ON ts.TyreSetID = s.TyreSetID
JOIN TYRE_COMPOUND c       ON c.CompoundID = ts.CompoundID
JOIN GP_TYRE_ALLOCATION a  ON a.GPID = ts.GPID AND a.CompoundID = ts.CompoundID;
GO

CREATE VIEW VW_STINT_ORDER_PROBLEMS AS
SELECT *
FROM (
    SELECT  ResultID, StintNo, StartLap, EndLap,
            LAG(StintNo) OVER (PARTITION BY ResultID ORDER BY StintNo) AS PrevStintNo,
            LAG(EndLap)  OVER (PARTITION BY ResultID ORDER BY StintNo) AS PrevEndLap
    FROM STINT
) x
WHERE (StintNo = 1 AND StartLap <> 1)
   OR (StintNo > 1 AND (   PrevStintNo <> StintNo - 1
                        OR PrevEndLap IS NULL
                        OR StartLap <> PrevEndLap + 1));
GO

CREATE TRIGGER TRG_STINT_ONE_RESULT_PER_SET
ON STINT
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM STINT s
        WHERE s.TyreSetID IN (SELECT TyreSetID FROM inserted)
        GROUP BY s.TyreSetID
        HAVING COUNT(DISTINCT s.ResultID) > 1
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50001, 'A tyre set can only be used by one result.', 1;
    END
END;
GO

CREATE TRIGGER TRG_STINT_ORDER
ON STINT
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM VW_STINT_ORDER_PROBLEMS
        WHERE ResultID IN (SELECT ResultID FROM inserted
                           UNION
                           SELECT ResultID FROM deleted)
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50006, 'Stints must run in order: stint 1 starts on lap 1 and each stint starts on the lap after the previous one ends.', 1;
    END
END;
GO

CREATE TRIGGER TRG_PITSTOP_MATCH_STINT
ON PITSTOP
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM inserted i
        WHERE i.StopReason = 'Tyre change'
          AND NOT EXISTS (
                SELECT 1
                FROM STINT a
                JOIN STINT b ON b.ResultID = a.ResultID
                            AND b.StintNo  = a.StintNo + 1
                WHERE a.ResultID = i.ResultID
                  AND a.StintNo  = i.StopNo
                  AND a.EndLap   = i.Lap
                  AND b.StartLap = i.Lap + 1)
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50002, 'A tyre change stop must be the end of stint N on that lap, with stint N+1 starting on the following lap. Insert the stints first.', 1;
    END
END;
GO

CREATE TRIGGER TRG_STINT_PROTECT_PITSTOP
ON STINT
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM PITSTOP p
        WHERE p.StopReason = 'Tyre change'
          AND p.ResultID IN (SELECT ResultID FROM deleted)
          AND NOT EXISTS (
                SELECT 1
                FROM STINT a
                JOIN STINT b ON b.ResultID = a.ResultID
                            AND b.StintNo  = a.StintNo + 1
                WHERE a.ResultID = p.ResultID
                  AND a.StintNo  = p.StopNo
                  AND a.EndLap   = p.Lap
                  AND b.StartLap = p.Lap + 1)
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50003, 'This change would break a tyre change pit stop that depends on these stints.', 1;
    END
END;
GO

CREATE TRIGGER TRG_GP_TYRE_ALLOCATION_LABEL
ON GP_TYRE_ALLOCATION
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN TYRE_COMPOUND c ON c.CompoundID = i.CompoundID
        WHERE (i.TyreLabel IN ('Hard','Medium','Soft') AND c.Hardness IS NULL)
           OR (i.TyreLabel = 'Intermediate' AND c.CompoundName <> 'Intermediate')
           OR (i.TyreLabel = 'Wet'          AND c.CompoundName <> 'Wet')
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50004, 'The tyre label does not fit the compound.', 1;
    END

    IF EXISTS (
        SELECT 1
        FROM GP_TYRE_ALLOCATION a1
        JOIN TYRE_COMPOUND c1       ON c1.CompoundID = a1.CompoundID
        JOIN GP_TYRE_ALLOCATION a2  ON a2.GPID = a1.GPID
        JOIN TYRE_COMPOUND c2       ON c2.CompoundID = a2.CompoundID
        WHERE a1.GPID IN (SELECT GPID FROM inserted)
          AND (   (a1.TyreLabel = 'Hard'   AND a2.TyreLabel IN ('Medium','Soft') AND c1.Hardness >= c2.Hardness)
               OR (a1.TyreLabel = 'Medium' AND a2.TyreLabel = 'Soft'             AND c1.Hardness >= c2.Hardness))
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50005, 'Hard must be a harder compound than Medium, and Medium harder than Soft.', 1;
    END
END;
GO

SELECT * FROM GRAND_PRIX
WHERE RoundNO < 10
ORDER BY RoundNO;

SELECT GP_Name, COUNT(*) AS TotalSessions
FROM GRAND_PRIX
INNER JOIN WEEKEND_SESSION ON WEEKEND_SESSION.GPID = GRAND_PRIX.GPID
GROUP BY GP_Name
HAVING COUNT(*) >= 3
ORDER BY TotalSessions DESC;

SELECT SessionType AS Session,
       COUNT(*) AS Total,
       AVG(DATEDIFF(minute, StartDateTime, EndDateTime)) AS Minutes
FROM WEEKEND_SESSION
GROUP BY SessionType;

SELECT RoundNO, GP_Name, Circuit_Name, Country, LengthKm
FROM GRAND_PRIX
INNER JOIN CIRCUIT ON GRAND_PRIX.CircuitID = CIRCUIT.CircuitID
ORDER BY RoundNO;

SELECT RoundNO, GP_Name, SessionID AS SprintSessionID, StartDateTime
FROM GRAND_PRIX
LEFT OUTER JOIN WEEKEND_SESSION
    ON WEEKEND_SESSION.GPID = GRAND_PRIX.GPID
   AND WEEKEND_SESSION.SessionType = 'Sprint'
ORDER BY RoundNO;

SELECT Circuit_Name, Country, LengthKm
FROM CIRCUIT
WHERE LengthKm = (SELECT MAX(LengthKm) FROM CIRCUIT);

SELECT Circuit_Name, Country
FROM CIRCUIT
WHERE CircuitID IN (
    SELECT CircuitID
    FROM GRAND_PRIX
    WHERE GPID IN (
        SELECT GPID
        FROM WEEKEND_SESSION
        WHERE SessionType = 'Sprint'
    )
);

SELECT RoundNO, GP_Name, COUNT(WEEKEND_SESSION.SessionID) AS TotalSessions
FROM WEEKEND_SESSION
RIGHT OUTER JOIN GRAND_PRIX ON WEEKEND_SESSION.GPID = GRAND_PRIX.GPID
GROUP BY RoundNO, GP_Name
ORDER BY RoundNO;

SELECT Circuit_Name, GP_Name
FROM CIRCUIT
FULL OUTER JOIN GRAND_PRIX ON CIRCUIT.CircuitID = GRAND_PRIX.CircuitID;

SELECT a.GP_Name AS Race,
       b.GP_Name AS NextRace,
       DATEDIFF(DAY, a.RaceDate, b.RaceDate) AS DaysBetween
FROM GRAND_PRIX a
INNER JOIN GRAND_PRIX b ON b.RoundNO = a.RoundNO + 1;

SELECT d1.FirstName + ' ' + d1.LastName AS 'Driver 1',
       d2.FirstName + ' ' + d2.LastName AS 'Driver 2',
       k.Constructor_Name               AS 'Team',
       c1.StartDate                     AS 'Driver 1 Start',
       c2.StartDate                     AS 'Driver 2 Start'
FROM CONTRACT c1 JOIN CONTRACT c2
ON c1.ConstructorID = c2.ConstructorID
AND c1.DriverID < c2.DriverID
JOIN DRIVER d1
ON d1.DriverID = c1.DriverID
JOIN DRIVER d2
ON d2.DriverID = c2.DriverID
JOIN CONSTRUCTOR k
ON k.ConstructorID = c1.ConstructorID
WHERE c1.Role = 'Race Driver'
  AND c2.Role = 'Race Driver'
  AND (c2.EndDate IS NULL OR c1.StartDate <= c2.EndDate)
  AND (c1.EndDate IS NULL OR c2.StartDate <= c1.EndDate)
ORDER BY k.Constructor_Name;

SELECT k.Constructor_Name AS 'Constructor',
       s.StaffName        AS 'Team Principal',
       sn.Nationality     AS 'Principal Nationality',
       tp.AppointedDate   AS 'Appointed'
FROM CONSTRUCTOR k JOIN STAFF s
ON s.ConstructorID = k.ConstructorID
JOIN TEAM_PRINCIPAL tp
ON tp.StaffID = s.StaffID
JOIN STAFF_NATIONALITY sn
ON sn.StaffID = s.StaffID
WHERE EXISTS (SELECT *
              FROM STAFF r JOIN RACE_ENGINEER re
              ON re.StaffID = r.StaffID
              WHERE r.ConstructorID = k.ConstructorID)
AND NOT EXISTS (SELECT *
                FROM CONTRACT c
                WHERE c.ConstructorID = k.ConstructorID);

SELECT cp.Constructor_name AS 'Constructor',
       cp.No_of_contracts  AS 'Number of Contracts',
       cp.Total_salary     AS 'Total Salary',
       s.StaffName         AS 'Team Principal'
FROM Constructor_payroll cp LEFT OUTER JOIN STAFF s
ON s.ConstructorID = cp.Constructor_ID
AND s.StaffType = 'Team Principal'
WHERE cp.Total_salary > (SELECT AVG(Total_salary)
                         FROM Constructor_payroll)
ORDER BY cp.Total_salary DESC;

SELECT c.CarID, k.Constructor_Name, c.ChassisName, c.CarModel, c.LaunchDate, c.WeightKg
FROM CAR c
JOIN CONSTRUCTOR k ON k.ConstructorID = c.ConstructorID
WHERE c.SeasonYear = 2025
ORDER BY k.Constructor_Name;

SELECT s.Supplier_Name, pu.ComponentType, COUNT(ca.AllocationID) AS TotalUsed
FROM COMPONENT_ALLOCATION ca
JOIN POWER_UNIT_COMPONENT pu ON pu.ComponentID = ca.ComponentID
JOIN ENGINE_SUPPLIER s       ON s.SupplierID = pu.SupplierID
GROUP BY s.Supplier_Name, pu.ComponentType
HAVING COUNT(ca.AllocationID) >= 4
ORDER BY s.Supplier_Name, TotalUsed DESC;

SELECT al.ComponentType,
       al.MaxPerDriver,
       COUNT(u.DriverID) AS DriversTracked,
       COALESCE(SUM(u.PartsUsed), 0) AS TotalPartsAllocated
FROM ALLOCATION_LIMIT al
LEFT JOIN DRIVER_COMPONENT_USAGE u
       ON u.ComponentType = al.ComponentType
      AND u.SeasonYear = al.SeasonYear
WHERE al.SeasonYear = 2025
GROUP BY al.ComponentType, al.MaxPerDriver
ORDER BY TotalPartsAllocated DESC, al.ComponentType;

SELECT Constructor_Name
FROM CONSTRUCTOR
WHERE ConstructorID IN (
      SELECT ct.ConstructorID
      FROM CONTRACT ct
      WHERE ct.DriverID IN (
            SELECT ca.DriverID
            FROM COMPONENT_ALLOCATION ca
            JOIN POWER_UNIT_COMPONENT pu ON pu.ComponentID = ca.ComponentID
            JOIN ENGINE_SUPPLIER s       ON s.SupplierID = pu.SupplierID
            WHERE s.Supplier_Name = 'Honda RBPT'))
ORDER BY Constructor_Name;

SELECT DISTINCT CONCAT(d.FirstName, ' ', d.LastName) AS Driver,
       k.Constructor_Name AS Team,
       c.ChassisName,
       s.Supplier_Name,
       s.EngineModel
FROM DRIVER d
JOIN CONTRACT ct             ON ct.DriverID = d.DriverID
JOIN CONSTRUCTOR k           ON k.ConstructorID = ct.ConstructorID
JOIN CAR c                   ON c.ConstructorID = k.ConstructorID AND c.SeasonYear = 2025
JOIN COMPONENT_ALLOCATION ca ON ca.DriverID = d.DriverID
JOIN POWER_UNIT_COMPONENT pu ON pu.ComponentID = ca.ComponentID
JOIN ENGINE_SUPPLIER s       ON s.SupplierID = pu.SupplierID
WHERE ct.StartDate = (SELECT MAX(c2.StartDate) FROM CONTRACT c2 WHERE c2.DriverID = d.DriverID)
ORDER BY Team, Driver;

SELECT Country AS CountryName, 'Engine supplier' AS Role FROM ENGINE_SUPPLIER
UNION
SELECT BaseCountry, 'Team base' FROM CONSTRUCTOR
ORDER BY CountryName, Role;

SELECT
    gp.GP_Name,
    ws.SessionType,
    r.DriverID,
    r.GridPos,
    r.FinishPos,
    CASE
        WHEN r.GridPos = 0 THEN NULL
        ELSE CAST(r.GridPos AS INT) - CAST(r.FinishPos AS INT)
    END AS PositionsGained,
    r.PointsAwarded,
    COALESCE(ps.Points, 0.0) AS OfficialSchemePoints
FROM Result r
INNER JOIN WEEKEND_SESSION ws
    ON r.SessionID = ws.SessionID
INNER JOIN GRAND_PRIX gp
    ON ws.GPID = gp.GPID
LEFT JOIN Point_Scheme ps
    ON gp.SeasonYear = ps.SeasonYear
   AND ws.SessionType = ps.SessionType
   AND r.FinishPos = ps.Position
WHERE r.ResultStatus IN ('Finished', 'Lapped')
ORDER BY ws.SessionType, r.FinishPos;

SELECT
    gp.GP_Name,
    ws.SessionType,
    r.ResultID,
    r.DriverID,
    r.FinishPos,
    r.PointsAwarded,
    r.LapsCompleted
FROM Result r
INNER JOIN WEEKEND_SESSION ws
    ON r.SessionID = ws.SessionID
INNER JOIN GRAND_PRIX gp
    ON ws.GPID = gp.GPID
LEFT JOIN Penalty p
    ON r.ResultID = p.ResultID
WHERE p.PenaltyID IS NULL
  AND r.ResultStatus IN ('Finished', 'Lapped')
ORDER BY r.PointsAwarded DESC;

SELECT
    r.DriverID,
    r.ResultStatus,
    COUNT(p.PenaltyID) AS TotalPenalties,
    COALESCE(SUM(p.Seconds), 0.00) AS TotalTimePenaltySec,
    COALESCE(SUM(p.GridPlaces), 0) AS TotalGridDropPlaces
FROM Result r
INNER JOIN Penalty p
    ON r.ResultID = p.ResultID
GROUP BY r.DriverID, r.ResultStatus
HAVING COUNT(p.PenaltyID) >= 2
    OR COALESCE(SUM(p.Seconds), 0.00) >= 10.00
ORDER BY TotalPenalties DESC, TotalTimePenaltySec DESC;

SELECT
    ps.Position,
    ps.Points AS SchemePoints,
    ps.PointsDescription,
    COUNT(r.ResultID) AS TimesAwarded,
    COALESCE(SUM(r.PointsAwarded), 0.0) AS TotalPointsDistributed
FROM Result r
INNER JOIN WEEKEND_SESSION ws
    ON r.SessionID = ws.SessionID
   AND ws.SessionType = 'Race'
RIGHT JOIN Point_Scheme ps
    ON r.FinishPos = ps.Position
   AND ws.SessionType = ps.SessionType
WHERE ps.SeasonYear = 2025
  AND ps.SessionType = 'Race'
GROUP BY ps.Position, ps.Points, ps.PointsDescription
ORDER BY ps.Position;

SELECT
    gp.GP_Name,
    ws.SessionType,
    r.DriverID,
    l.LapNo,
    (l.Sector1Ms + l.Sector2Ms + l.Sector3Ms) AS TotalLapMs,
    CAST((l.Sector1Ms + l.Sector2Ms + l.Sector3Ms) / 1000.0 AS DECIMAL(6,3)) AS TotalLapSec,
    l.IsPersonalBest
FROM Lap_time l
INNER JOIN Result r
    ON l.ResultID = r.ResultID
INNER JOIN WEEKEND_SESSION ws
    ON r.SessionID = ws.SessionID
INNER JOIN GRAND_PRIX gp
    ON ws.GPID = gp.GPID
WHERE (l.Sector1Ms + l.Sector2Ms + l.Sector3Ms) < (
    SELECT AVG(CAST(Sector1Ms + Sector2Ms + Sector3Ms AS FLOAT))
    FROM Lap_time
)
ORDER BY TotalLapMs ASC;

SELECT * FROM VW_TYRE_SET_USAGE
ORDER BY TyreSetID;

SELECT ResultID,
       StintNo,
       TyreLabel,
       CompoundName,
       ColorCode,
       StartLap,
       EndLap,
       StintLaps
FROM VW_STINT_DETAIL
ORDER BY ResultID, StintNo;

SELECT TyreLabel,
       CompoundName,
       COUNT(*)       AS TotalStints,
       SUM(StintLaps) AS TotalLapsRun,
       AVG(StintLaps) AS AvgStintLength
FROM VW_STINT_DETAIL
GROUP BY TyreLabel, CompoundName
ORDER BY TotalLapsRun DESC;

SELECT ResultID,
       StopNo,
       Lap,
       CAST(DurationMs / 1000.0 AS DECIMAL(6,3)) AS DurationSec,
       IsUnderSafetyCar,
       StopReason
FROM PITSTOP
WHERE DurationMs IS NOT NULL
ORDER BY DurationMs ASC;

SELECT CASE WHEN IsUnderSafetyCar = 1 THEN 'Safety Car' ELSE 'Green Flag' END AS TrackCondition,
       COUNT(*)                                                               AS TotalStops,
       CAST(AVG(DurationMs) / 1000.0 AS DECIMAL(6,3))                         AS AvgDurationSec,
       CAST(MIN(DurationMs) / 1000.0 AS DECIMAL(6,3))                         AS FastestStopSec
FROM PITSTOP
WHERE DurationMs IS NOT NULL
GROUP BY IsUnderSafetyCar;
