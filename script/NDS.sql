USE master;
GO

-- Xóa và Tạo lại Database NDS
IF EXISTS (SELECT name FROM sys.databases WHERE name = N'FlightDW_NDS')
BEGIN
    ALTER DATABASE FlightDW_NDS SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE FlightDW_NDS;
END
GO

CREATE DATABASE FlightDW_NDS;
GO

USE FlightDW_NDS;
GO

IF OBJECT_ID('NDS_Airline', 'U') IS NOT NULL DROP TABLE NDS_Airline;
CREATE TABLE NDS_Airline (
    Airline_Key INT PRIMARY KEY IDENTITY(1,1), 
    Airline_NK VARCHAR(2) NOT NULL, 
    Airline_Name VARCHAR(100) NULL, 
    
    Is_Current BIT DEFAULT 1, 
    Effective_From_Date DATETIME DEFAULT GETDATE(),
    Effective_To_Date DATETIME NULL,
    CreateDate DATETIME DEFAULT GETDATE(),
    UpdateDate DATETIME NULL
);
GO

IF OBJECT_ID('NDS_Airport', 'U') IS NOT NULL DROP TABLE NDS_Airport;
CREATE TABLE NDS_Airport (
    Airport_Key INT PRIMARY KEY IDENTITY(1,1), 
    Airport_NK VARCHAR(5) NOT NULL, 
    Airport_Name VARCHAR(255) NULL, 
    
    Is_Current BIT DEFAULT 1, 
    Effective_From_Date DATETIME DEFAULT GETDATE(),
    Effective_To_Date DATETIME NULL,
    CreateDate DATETIME DEFAULT GETDATE(),
    UpdateDate DATETIME NULL
);
GO

IF OBJECT_ID('NDS_Aircraft', 'U') IS NOT NULL DROP TABLE NDS_Aircraft;
CREATE TABLE NDS_Aircraft (
    Aircraft_Key INT PRIMARY KEY IDENTITY(1,1), 
    Tail_Number VARCHAR(20), -- Số hiệu đuôi (N407AS...)
    
    Is_Current BIT DEFAULT 1, 
    Effective_From_Date DATETIME DEFAULT GETDATE(),
    Effective_To_Date DATETIME NULL,
    CreateDate DATETIME DEFAULT GETDATE(),
    UpdateDate DATETIME NULL
);
GO

IF OBJECT_ID('NDS_Flight_Event', 'U') IS NOT NULL DROP TABLE NDS_Flight_Event;
CREATE TABLE NDS_Flight_Event (
    Flight_Event_ID BIGINT PRIMARY KEY IDENTITY(1,1), 
    
   
    Airline_Key INT NOT NULL,      
    Origin_Airport_Key INT NOT NULL,
    Dest_Airport_Key INT NOT NULL,  
    Aircraft_Key INT NULL,         
    
    Flight_Number VARCHAR(10) NULL,
    
    [Year] INT NOT NULL,            
    [Month] INT NOT NULL,          
    [Day] INT NOT NULL,            
    Day_Of_Week INT NOT NULL,      
    
   
    Flight_Date DATE NULL,          
    

    Scheduled_Departure INT NULL,   -- 0005
    Departure_Time INT NULL,        -- 2354
    Taxi_Out INT NULL,              -- 21
    Wheels_Off INT NULL,            -- 0015
    Wheels_On INT NULL,             -- 0404
    Taxi_In INT NULL,               -- 4
    Scheduled_Arrival INT NULL,     -- 0430
    Arrival_Time INT NULL,          -- 0408
    
    Departure_Delay INT NULL,       -- -11 (Số âm là đi sớm)
    Scheduled_Time INT NULL,        -- 205 (phút)
    Elapsed_Time INT NULL,          -- 194 (phút)
    Air_Time INT NULL,              -- 169 (phút)
    Distance INT NULL,              -- 1448 (dặm)
    Arrival_Delay INT NULL,         -- -22
    
    Diverted BIT DEFAULT 0,         -- 0
    Cancelled BIT DEFAULT 0,        -- 0
    Cancellation_Reason VARCHAR(5) NULL, -- NULL hoặc 'B'
    
    Air_System_Delay INT NULL,
    Security_Delay INT NULL,
    Airline_Delay INT NULL,
    Late_Aircraft_Delay INT NULL,
    Weather_Delay INT NULL,
    

    Source_Created_At DATETIME NULL,    -- '2015-01-01 01:28:20'
    Source_Modified_At DATETIME NULL,   -- NULL hoặc '2015-01-27...'
    
    Load_Date DATETIME DEFAULT GETDATE() -- Thời điểm SSIS nạp dòng này vào
);
GO

IF OBJECT_ID('ETL_Process_Log', 'U') IS NOT NULL DROP TABLE NDS_Flight_Event;

CREATE TABLE ETL_Process_Log (
    Log_ID INT PRIMARY KEY IDENTITY(1,1),
    Process_Name VARCHAR(50) NOT NULL, 
    Start_Time DATETIME NOT NULL,
    End_Time DATETIME,
    Status VARCHAR(20) NOT NULL, 
    Rows_Processed INT,
    Error_Message VARCHAR(MAX)
);
GO

IF OBJECT_ID('NDS_DQ_ERROR_LOG', 'U') IS NOT NULL DROP TABLE NDS_Flight_Event;

CREATE TABLE NDS_DQ_ERROR_LOG (
    Error_ID BIGINT PRIMARY KEY IDENTITY(1,1),
    Job_ID INT NOT NULL, 
    Source_Row_Data VARCHAR(MAX), 
    Table_Name VARCHAR(50), 
    Column_Name VARCHAR(50),
    Error_Rule VARCHAR(100), 
    Error_Time DATETIME NOT NULL,
    FOREIGN KEY (Job_ID) REFERENCES ETL_Process_Log(Log_ID)
);
GO

IF OBJECT_ID('NDS_Location', 'U') IS NOT NULL DROP TABLE NDS_Flight_Event;

CREATE TABLE NDS_Location (
    Location_Key INT PRIMARY KEY IDENTITY(1,1), 
    City_Name VARCHAR(100) NULL,
    State_Code VARCHAR(10) NULL,
    Country_Name VARCHAR(50) NULL,
    Latitude FLOAT NULL,
    Longitude FLOAT NULL,
    
    -- TRƯỜNG SCD
    Is_Current BIT NOT NULL DEFAULT 1, 
    Effective_From_Date DATETIME NOT NULL,
    Effective_To_Date DATETIME NULL,
    
    -- TRƯỜNG AUDIT
    CreateDate DATETIME DEFAULT GETDATE(), 
    UpdateDate DATETIME NULL 
);
GO

USE FlightDW_NDS;
GO

ALTER TABLE NDS_Flight_Event
ADD CONSTRAINT FK_Flight_Airline
FOREIGN KEY (Airline_Key) REFERENCES NDS_Airline(Airline_Key);
GO

ALTER TABLE NDS_Flight_Event
ADD CONSTRAINT FK_Flight_OriginAirport
FOREIGN KEY (Origin_Airport_Key) REFERENCES NDS_Airport(Airport_Key);
GO

ALTER TABLE NDS_Flight_Event
ADD CONSTRAINT FK_Flight_DestAirport
FOREIGN KEY (Dest_Airport_Key) REFERENCES NDS_Airport(Airport_Key);
GO

ALTER TABLE NDS_Flight_Event
ADD CONSTRAINT FK_Flight_Aircraft
FOREIGN KEY (Aircraft_Key) REFERENCES NDS_Aircraft(Aircraft_Key);
GO


USE FlightDW_NDS;
GO

IF NOT EXISTS(SELECT * FROM sys.columns WHERE Name = N'Location_Key' AND Object_ID = Object_ID(N'NDS_Airport'))
BEGIN
    ALTER TABLE NDS_Airport 
    ADD Location_Key INT NULL;
END
GO

ALTER TABLE NDS_Airport
WITH CHECK ADD CONSTRAINT [FK_NDS_Airport_NDS_Location] 
FOREIGN KEY([Location_Key])
REFERENCES [dbo].[NDS_Location] ([Location_Key]);
GO