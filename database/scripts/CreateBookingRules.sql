USE HotelManagement;
GO

CREATE OR ALTER TRIGGER dbo.TR_Bookings_Validate
ON dbo.Bookings
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.Bookings AS b WITH
        (
            UPDLOCK,
            HOLDLOCK,
            INDEX(IX_Bookings_Room_Period)
        )
            ON b.RoomId = i.RoomId
            AND b.BookingId <> i.BookingId
            AND i.CheckInDate < b.CheckOutDate
            AND i.CheckOutDate > b.CheckInDate
        WHERE i.BookingStatus NOT IN (N'Cancelled', N'NoShow')
            AND b.BookingStatus NOT IN (N'Cancelled', N'NoShow')
    )
        THROW 51101, N'Booking dates overlap.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.Rooms AS r
            ON r.RoomId = i.RoomId
        JOIN dbo.RoomTypes AS rt
            ON rt.RoomTypeId = r.RoomTypeId
        WHERE i.GuestCount > rt.Capacity
    )
        THROW 51102, N'Room capacity exceeded.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.Rooms AS r
            ON r.RoomId = i.RoomId
        LEFT JOIN deleted AS d
            ON d.BookingId = i.BookingId
        WHERE i.BookingStatus IN
            (N'Created', N'Confirmed', N'CheckedIn')
            AND r.TechnicalStatus <> N'Available'
            AND
            (
                d.BookingId IS NULL
                OR d.RoomId <> i.RoomId
                OR d.BookingStatus IN
                    (N'Cancelled', N'NoShow', N'Completed')
            )
    )
        THROW 51103, N'Room is unavailable.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.BookingCancellations AS c
            ON c.BookingId = i.BookingId
        WHERE i.BookingStatus <> N'Cancelled'
    )
        THROW 51104, N'Booking is cancelled.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.CheckIns AS c
            ON c.BookingId = i.BookingId
        WHERE i.BookingStatus IN (N'Cancelled', N'NoShow')
    )
        THROW 51105, N'Booking has a check-in.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN deleted AS d
            ON d.BookingId = i.BookingId
        WHERE i.RoomId <> d.RoomId
            AND
            (
                EXISTS
                (
                    SELECT 1
                    FROM dbo.CheckIns AS c
                    WHERE c.BookingId = i.BookingId
                )
                OR EXISTS
                (
                    SELECT 1
                    FROM dbo.BookingActions AS a
                    WHERE a.BookingId = i.BookingId
                )
                OR EXISTS
                (
                    SELECT 1
                    FROM dbo.OrderedServices AS s
                    WHERE s.BookingId = i.BookingId
                )
            )
    )
        THROW 51106, N'Booking room has history.', 1;
END;
GO

SELECT
    name AS TriggerName,
    OBJECT_NAME(parent_id) AS TableName,
    is_disabled AS IsDisabled
FROM sys.triggers
WHERE parent_id = OBJECT_ID(N'dbo.Bookings')
    AND name = N'TR_Bookings_Validate';