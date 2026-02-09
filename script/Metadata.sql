CREATE DATABASE Metadata;
GO
USE Metadata;
GO
CREATE TABLE Data_flow (
    id INT IDENTITY(1,1) PRIMARY KEY,     -- Mã định danh cho mỗi lần ETL
    Name NVARCHAR(30) NOT NULL,      
    LSET DATETIME NULL,			-- LSET - Thời điểm trích xuất thành công lần cuối.
    CET DATETIME NULL,                   -- CET - Thời điểm trích xuất hiện tại.
);
GO

CREATE TRIGGER trg_insert_dataflow ON Data_flow AFTER INSERT AS
BEGIN
    UPDATE Data_flow
    SET 
        LSET = GETDATE(),
        CET = GETDATE()
    WHERE id IN (SELECT DISTINCT id FROM Inserted);
END;
GO

insert into Data_flow (Name, LSET, cet) values ('Airlines', null, null);
insert into Data_flow (Name, LSET, cet) values ('Airports', null, null);
insert into Data_flow (Name, LSET, cet) values ('Flights', null, null);

INSERT INTO Data_flow (Name, LSET, CET) VALUES ('NDS_Aircraft', NULL, NULL);
INSERT INTO Data_flow (Name, LSET, CET) VALUES ('NDS_Location', NULL, NULL);
INSERT INTO Data_flow (Name, LSET, CET) VALUES ('NDS_Airport', NULL, NULL);
INSERT INTO Data_flow (Name, LSET, CET) VALUES ('NDS_Airline', NULL, NULL);
INSERT INTO Data_flow (Name, LSET, CET) VALUES ('NDS_Flight_Event', NULL, NULL);

insert into Data_flow (Name, LSET, cet) values ('Dim_Date', null, null);
insert into Data_flow (Name, LSET, cet) values ('Dim_Airline', null, null);
insert into Data_flow (Name, LSET, cet) values ('Dim_Airport', null, null);
insert into Data_flow (Name, LSET, cet) values ('Dim_Location', null, null);
insert into Data_flow (Name, LSET, cet) values ('Dim_Aircraft', null, null);
insert into Data_flow (Name, LSET, cet) values ('Dim_Cancellation_Reason', null, null);
insert into Data_flow (Name, LSET, cet) values ('Fact_Flight', null, null);