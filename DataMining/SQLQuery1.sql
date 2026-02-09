CREATE VIEW dbo.VW_Mining_FlightDelay AS
SELECT
    f.Flight_Event_ID,

    -- Label
    CASE WHEN f.Arrival_Delay > 15 THEN 1 ELSE 0 END AS IsDelay15,

    -- Time features
    d.[Year],
    d.[Quarter],
    d.[Month],
    d.DayOfWeek,
    d.MonthName,

    -- Airline
    al.Airline_NK,
    al.Airline_Name,

    -- Airports
    ao.Airport_NK  AS Origin_Airport,
    adp.Airport_NK AS Dest_Airport,

    -- Core numeric features (ưu tiên những cái không “leak”)
    f.Distance,
    f.Scheduled_Time,
    f.Scheduled_Departure

FROM Fact_Flight f
LEFT JOIN Dim_Date d ON f.Date_Key = d.Date_Key
LEFT JOIN Dim_Airline al ON f.Airline_Key = al.Airline_Key
LEFT JOIN Dim_Airport ao ON f.Origin_Airport_Key = ao.Airport_Key
LEFT JOIN Dim_Airport adp ON f.Dest_Airport_Key = adp.Airport_Key
WHERE f.Cancelled = 0;  -- thường loại cancelled khi học delay
