CREATE DATABASE FlightDW_DDS;
GO
USE FlightDW_DDS;
GO

CREATE TABLE [dbo].[Dim_Date]
(
    [Date_Key] INT PRIMARY KEY, 
    [Date] DATETIME,
    [Full_Date] CHAR(10),
    [DayOfMonth] VARCHAR(2),
    [DayName] VARCHAR(9),
    [DayOfWeek] CHAR(1),
    [DayOfWeekInMonth] VARCHAR(2),
    [DayOfWeekInYear] VARCHAR(2),
    [DayOfQuarter] VARCHAR(3),
    [DayOfYear] VARCHAR(3),
    [WeekOfMonth] VARCHAR(1),
    [WeekOfQuarter] VARCHAR(2),
    [WeekOfYear] VARCHAR(2),
    [Month] VARCHAR(2),
    [MonthName] VARCHAR(9),
    [MonthOfQuarter] VARCHAR(2),
    [Quarter] CHAR(1),
    [QuarterName] VARCHAR(9),
    [Year] CHAR(4),
    [YearName] CHAR(7),
    [MonthYear] CHAR(10),
    [MMYYYY] CHAR(6),
    [FirstDayOfMonth] DATE,
    [LastDayOfMonth] DATE,
    [FirstDayOfQuarter] DATE,
    [LastDayOfQuarter] DATE,
    [FirstDayOfYear] DATE,
    [LastDayOfYear] DATE
);
GO

DECLARE @StartDate DATE = '2010-01-01';
DECLARE @EndDate DATE = '2021-01-01';

DECLARE 
    @DayOfWeekInMonth INT,
    @DayOfWeekInYear INT,
    @DayOfQuarter INT,
    @CurrentYear INT,
    @CurrentMonth INT,
    @CurrentQuarter INT;

DECLARE @DayOfWeek TABLE (DOW INT PRIMARY KEY, MonthCount INT, QuarterCount INT, YearCount INT);
INSERT INTO @DayOfWeek VALUES (1,0,0,0),(2,0,0,0),(3,0,0,0),(4,0,0,0),(5,0,0,0),(6,0,0,0),(7,0,0,0);

DECLARE @CurrentDate DATE = @StartDate;
SET @CurrentMonth = MONTH(@CurrentDate);
SET @CurrentYear = YEAR(@CurrentDate);
SET @CurrentQuarter = DATEPART(QUARTER, @CurrentDate);

WHILE @CurrentDate < @EndDate
BEGIN
    DECLARE @DOW INT = DATEPART(WEEKDAY, @CurrentDate);

    IF @CurrentMonth != MONTH(@CurrentDate)
    BEGIN
        UPDATE @DayOfWeek SET MonthCount = 0;
        SET @CurrentMonth = MONTH(@CurrentDate);
    END

    IF @CurrentQuarter != DATEPART(QUARTER, @CurrentDate)
    BEGIN
        UPDATE @DayOfWeek SET QuarterCount = 0;
        SET @CurrentQuarter = DATEPART(QUARTER, @CurrentDate);
    END

    IF @CurrentYear != YEAR(@CurrentDate)
    BEGIN
        UPDATE @DayOfWeek SET YearCount = 0;
        SET @CurrentYear = YEAR(@CurrentDate);
    END

    UPDATE @DayOfWeek
    SET 
        MonthCount = MonthCount + 1,
        QuarterCount = QuarterCount + 1,
        YearCount = YearCount + 1
    WHERE DOW = @DOW;

    SELECT
        @DayOfWeekInMonth = MonthCount,
        @DayOfQuarter = QuarterCount,
        @DayOfWeekInYear = YearCount
    FROM @DayOfWeek
    WHERE DOW = @DOW;

    INSERT INTO dbo.Dim_Date
    SELECT
        CONVERT(CHAR(8), @CurrentDate, 112),
        @CurrentDate,
        CONVERT(CHAR(10), @CurrentDate, 110),
        DAY(@CurrentDate),
        DATENAME(WEEKDAY, @CurrentDate),
        DATEPART(WEEKDAY, @CurrentDate),
        @DayOfWeekInMonth,
        @DayOfWeekInYear,
        @DayOfQuarter,
        DATEPART(DAYOFYEAR, @CurrentDate),
        (DATEPART(WEEK, @CurrentDate) - DATEPART(WEEK, DATEFROMPARTS(YEAR(@CurrentDate), MONTH(@CurrentDate), 1)) + 1),
        (DATEDIFF(DAY, DATEADD(QUARTER, DATEDIFF(QUARTER, 0, @CurrentDate), 0), @CurrentDate) / 7) + 1,
        DATEPART(WEEK, @CurrentDate),
        RIGHT('0' + CAST(MONTH(@CurrentDate) AS VARCHAR(2)),2),
        DATENAME(MONTH, @CurrentDate),
        CASE
            WHEN MONTH(@CurrentDate) IN (1,4,7,10) THEN '1'
            WHEN MONTH(@CurrentDate) IN (2,5,8,11) THEN '2'
            WHEN MONTH(@CurrentDate) IN (3,6,9,12) THEN '3'
        END,
        DATEPART(QUARTER, @CurrentDate),
        CASE DATEPART(QUARTER, @CurrentDate)
            WHEN 1 THEN 'First'
            WHEN 2 THEN 'Second'
            WHEN 3 THEN 'Third'
            WHEN 4 THEN 'Fourth'
        END,
        YEAR(@CurrentDate),
        'CY ' + CAST(YEAR(@CurrentDate) AS VARCHAR(4)),
        LEFT(DATENAME(MONTH, @CurrentDate), 3) + '-' + CAST(YEAR(@CurrentDate) AS VARCHAR(4)),
        RIGHT('0' + CAST(MONTH(@CurrentDate) AS VARCHAR(2)), 2) + CAST(YEAR(@CurrentDate) AS VARCHAR(4)),
        DATEFROMPARTS(YEAR(@CurrentDate), MONTH(@CurrentDate), 1),
        EOMONTH(@CurrentDate),
        DATEADD(QUARTER, DATEDIFF(QUARTER, 0, @CurrentDate), 0),
        DATEADD(DAY, -1, DATEADD(QUARTER, DATEDIFF(QUARTER, 0, @CurrentDate) + 1, 0)),
        DATEFROMPARTS(YEAR(@CurrentDate), 1, 1),
        DATEFROMPARTS(YEAR(@CurrentDate), 12, 31);

    SET @CurrentDate = DATEADD(DAY, 1, @CurrentDate);
END
GO

CREATE TABLE Dim_Airline (
    Airline_Key INT IDENTITY(1,1) PRIMARY KEY,   -- Surrogate Key
    Airline_NK VARCHAR(2) NOT NULL,              -- Natural Key (AS, HA�)
    Airline_Name VARCHAR(100),

    Is_Current BIT,
    Effective_From_Date DATETIME,
    Effective_To_Date DATETIME
);

CREATE TABLE Dim_Airport (
    Airport_Key INT IDENTITY(1,1) PRIMARY KEY,   -- Surrogate Key
    Airport_NK VARCHAR(5) NOT NULL,              -- ANC, SEA�
    Airport_Name VARCHAR(255),
    Location_Key INT NULL,

    Is_Current BIT DEFAULT 1,
    Effective_From_Date DATETIME,
    Effective_To_Date DATETIME
);


CREATE TABLE Dim_Location (
    Location_Key INT IDENTITY(1,1) PRIMARY KEY,
    City_Name VARCHAR(100),
    State_Code VARCHAR(10),
    Country_Name VARCHAR(50)
);


CREATE TABLE Dim_Aircraft (
    Aircraft_Key INT IDENTITY(1,1) PRIMARY KEY,
    Tail_Number VARCHAR(20)
);


CREATE TABLE Dim_Cancellation_Reason (
    Cancel_Code VARCHAR(5) PRIMARY KEY,
    Cancel_Description VARCHAR(255)
);

CREATE TABLE Fact_Flight (
    Flight_Event_ID BIGINT PRIMARY KEY,

    Airline_Key INT NOT NULL,
    Origin_Airport_Key INT NOT NULL,
    Dest_Airport_Key INT NOT NULL,
    Aircraft_Key INT NULL,
    Date_Key INT NULL,

    Scheduled_Departure INT NULL,
    Departure_Time INT NULL,
    Arrival_Time INT NULL,

    Cancel_Code VARCHAR(5) NULL,

    Count_Flight INT DEFAULT 1,
    Distance INT,
    Taxi_Out INT,
    Taxi_In INT,
    Air_Time INT,
    Scheduled_Time INT,
    Elapsed_Time INT,
    Departure_Delay INT,
    Arrival_Delay INT,

    Air_System_Delay INT,
    Security_Delay INT,
    Airline_Delay INT,
    Late_Aircraft_Delay INT,
    Weather_Delay INT,

    Cancelled BIT,
    Diverted BIT,

    Load_Date DATETIME DEFAULT GETDATE()
);


ALTER TABLE Fact_Flight ADD 
    CONSTRAINT FK_Fact_Airline FOREIGN KEY (Airline_Key) 
        REFERENCES Dim_Airline(Airline_Key),

    CONSTRAINT FK_Fact_OriginAirport FOREIGN KEY (Origin_Airport_Key) 
        REFERENCES Dim_Airport(Airport_Key),

    CONSTRAINT FK_Fact_DestAirport FOREIGN KEY (Dest_Airport_Key) 
        REFERENCES Dim_Airport(Airport_Key),

    CONSTRAINT FK_Fact_Aircraft FOREIGN KEY (Aircraft_Key) 
        REFERENCES Dim_Aircraft(Aircraft_Key),

    CONSTRAINT FK_Fact_Date FOREIGN KEY (Date_Key) 
        REFERENCES Dim_Date(Date_Key),

    CONSTRAINT FK_Fact_CancelReason FOREIGN KEY (Cancel_Code) 
        REFERENCES Dim_Cancellation_Reason(Cancel_Code);


Alter table Fact_Fligt add column Is_Delay_15 int;
update table Fact_Flight set Is_Delay_15 = case when Departure_Delay > 15 then 1 else 0 end;
