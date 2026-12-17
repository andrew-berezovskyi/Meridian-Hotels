USE HotelManagement;
GO

CREATE OR ALTER FUNCTION dbo.fn_GetClientBookings
(
    @ClientId int
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        b.BookingId,
        r.HotelName,
        r.RoomNumber,
        b.CheckInDate,
        b.CheckOutDate,
        b.BookingStatus
    FROM dbo.Bookings AS b
    INNER JOIN dbo.vw_RoomCatalog AS r
        ON r.RoomId = b.RoomId
    WHERE b.ClientId = @ClientId
);
GO

SELECT
    BookingId,
    HotelName,
    RoomNumber,
    CheckInDate,
    CheckOutDate,
    BookingStatus
FROM dbo.fn_GetClientBookings(1)
ORDER BY CheckInDate, BookingId;