USE HotelManagement;
GO

CREATE OR ALTER TRIGGER dbo.TR_BookingActions_Hotel
ON dbo.BookingActions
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
        JOIN dbo.Employees AS e
            ON e.EmployeeId = i.EmployeeId
        WHERE e.HotelId <> rt.HotelId
    )
        THROW 51120, N'Employee hotel mismatch.', 1;
END;
GO

CREATE OR ALTER TRIGGER dbo.TR_CheckIns_Validate
ON dbo.CheckIns
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.Bookings AS b WITH (UPDLOCK, HOLDLOCK)
            ON b.BookingId = i.BookingId
        JOIN dbo.Rooms AS r
            ON r.RoomId = b.RoomId
        JOIN dbo.RoomTypes AS rt
            ON rt.RoomTypeId = r.RoomTypeId
        JOIN dbo.Employees AS e
            ON e.EmployeeId = i.EmployeeId
        WHERE b.BookingStatus IN (N'Cancelled', N'NoShow')
            OR e.HotelId <> rt.HotelId
    )
        THROW 51121, N'Invalid check-in.', 1;

    UPDATE b
    SET BookingStatus =
        CASE
            WHEN i.CheckInStatus = N'CheckedOut'
                THEN N'Completed'
            ELSE N'CheckedIn'
        END
    FROM dbo.Bookings AS b
    JOIN inserted AS i
        ON i.BookingId = b.BookingId;
END;
GO

CREATE OR ALTER TRIGGER dbo.TR_Cancellations_Validate
ON dbo.BookingCancellations
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.Bookings AS b WITH (UPDLOCK, HOLDLOCK)
            ON b.BookingId = i.BookingId
        WHERE b.BookingStatus IN (N'CheckedIn', N'Completed')
            OR EXISTS
            (
                SELECT 1
                FROM dbo.CheckIns AS ci
                WHERE ci.BookingId = i.BookingId
            )
    )
        THROW 51122, N'Cannot cancel after check-in.', 1;

    UPDATE b
    SET BookingStatus = N'Cancelled'
    FROM dbo.Bookings AS b
    JOIN inserted AS i
        ON i.BookingId = b.BookingId;
END;
GO

SELECT
    name AS TriggerName,
    OBJECT_NAME(parent_id) AS TableName,
    is_disabled AS IsDisabled
FROM sys.triggers
WHERE name IN
(
    N'TR_BookingActions_Hotel',
    N'TR_CheckIns_Validate',
    N'TR_Cancellations_Validate'
)
ORDER BY TableName;