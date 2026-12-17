USE HotelManagement;
GO

CREATE OR ALTER TRIGGER dbo.TR_Bookings_CheckOverlap
ON dbo.Bookings
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS
    (
        SELECT 1
        FROM inserted AS i
        JOIN dbo.Bookings AS b
            ON b.RoomId = i.RoomId
            AND b.BookingId <> i.BookingId
        WHERE i.BookingStatus NOT IN (N'Cancelled', N'NoShow')
          AND b.BookingStatus NOT IN (N'Cancelled', N'NoShow')
          AND i.CheckInDate < b.CheckOutDate
          AND i.CheckOutDate > b.CheckInDate
    )
        THROW 51001, 'Room is already booked.', 1;
END;
GO

SELECT BookingId, RoomId, CheckInDate, CheckOutDate
FROM dbo.Bookings
WHERE RoomId = 1
  AND BookingStatus NOT IN (N'Cancelled', N'NoShow')
  AND CheckInDate < '20261005'
  AND CheckOutDate > '20261002';