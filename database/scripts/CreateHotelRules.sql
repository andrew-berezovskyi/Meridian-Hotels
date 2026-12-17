USE HotelManagement;
GO

CREATE OR ALTER TRIGGER dbo.TR_OrderedServices_Hotel
ON dbo.OrderedServices
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.Bookings AS b
            ON b.BookingId = i.BookingId
        JOIN dbo.Rooms AS r
            ON r.RoomId = b.RoomId
        JOIN dbo.RoomTypes AS rt
            ON rt.RoomTypeId = r.RoomTypeId
        JOIN dbo.Services AS s
            ON s.ServiceId = i.ServiceId
        WHERE s.HotelId <> rt.HotelId
    )
        THROW 51123, N'Service hotel mismatch.', 1;
END;
GO

CREATE OR ALTER TRIGGER dbo.TR_Employees_ProtectHotel
ON dbo.Employees
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN deleted AS d
            ON d.EmployeeId = i.EmployeeId
        WHERE i.HotelId <> d.HotelId
            AND
            (
                EXISTS
                (
                    SELECT 1
                    FROM dbo.BookingActions AS a
                    WHERE a.EmployeeId = i.EmployeeId
                )
                OR EXISTS
                (
                    SELECT 1
                    FROM dbo.CheckIns AS c
                    WHERE c.EmployeeId = i.EmployeeId
                )
            )
    )
        THROW 51124, N'Employee has hotel history.', 1;
END;
GO

CREATE OR ALTER TRIGGER dbo.TR_Services_ProtectHotel
ON dbo.Services
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN deleted AS d
            ON d.ServiceId = i.ServiceId
        WHERE i.HotelId <> d.HotelId
            AND EXISTS
            (
                SELECT 1
                FROM dbo.OrderedServices AS s
                WHERE s.ServiceId = i.ServiceId
            )
    )
        THROW 51125, N'Service has order history.', 1;
END;
GO

SELECT
    tr.name AS TriggerName,
    t.name AS TableName,
    tr.is_disabled AS IsDisabled
FROM sys.triggers AS tr
JOIN sys.tables AS t
    ON t.object_id = tr.parent_id
WHERE t.schema_id = SCHEMA_ID(N'dbo')
ORDER BY TableName, TriggerName;