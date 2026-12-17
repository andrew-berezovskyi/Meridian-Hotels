USE HotelManagement;
GO

CREATE OR ALTER TRIGGER dbo.TR_Rooms_Validate
ON dbo.Rooms
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.RoomTypes AS ti
            ON ti.RoomTypeId = i.RoomTypeId
        JOIN dbo.RoomTypes AS rt
            ON rt.HotelId = ti.HotelId
        JOIN dbo.Rooms AS r WITH (UPDLOCK, HOLDLOCK)
            ON r.RoomTypeId = rt.RoomTypeId
            AND r.RoomNumber = i.RoomNumber
            AND r.RoomId <> i.RoomId
    )
        THROW 51110, N'Room number already exists.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN deleted AS d
            ON d.RoomId = i.RoomId
        WHERE i.RoomTypeId <> d.RoomTypeId
            AND EXISTS
            (
                SELECT 1
                FROM dbo.Bookings AS b
                WHERE b.RoomId = i.RoomId
            )
    )
        THROW 51111, N'Room type has booking history.', 1;
END;
GO

CREATE OR ALTER TRIGGER dbo.TR_RoomTypes_Protect
ON dbo.RoomTypes
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN deleted AS d
            ON d.RoomTypeId = i.RoomTypeId
        WHERE i.HotelId <> d.HotelId
            AND EXISTS
            (
                SELECT 1
                FROM dbo.Rooms AS r
                WHERE r.RoomTypeId = i.RoomTypeId
            )
    )
        THROW 51112, N'Room type has rooms.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.Rooms AS r
            ON r.RoomTypeId = i.RoomTypeId
        JOIN dbo.Bookings AS b
            ON b.RoomId = r.RoomId
        WHERE b.GuestCount > i.Capacity
    )
        THROW 51113, N'Capacity conflicts with bookings.', 1;
END;
GO

SELECT
    name AS TriggerName,
    OBJECT_NAME(parent_id) AS TableName,
    is_disabled AS IsDisabled
FROM sys.triggers
WHERE name IN
(
    N'TR_Rooms_Validate',
    N'TR_RoomTypes_Protect'
)
ORDER BY TableName;