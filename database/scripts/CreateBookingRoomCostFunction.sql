USE HotelManagement;
GO

CREATE OR ALTER FUNCTION dbo.fn_GetBookingRoomCost
(
    @BookingId int
)
RETURNS decimal(22, 2)
AS
BEGIN
    DECLARE @RoomCost decimal(22, 2);

    SELECT @RoomCost =
        DATEDIFF(DAY, CheckInDate, CheckOutDate) * PricePerNight
    FROM dbo.Bookings
    WHERE BookingId = @BookingId;

    RETURN @RoomCost;
END;
GO

SELECT
    BookingId,
    CheckInDate,
    CheckOutDate,
    DATEDIFF(DAY, CheckInDate, CheckOutDate) AS Nights,
    PricePerNight,
    dbo.fn_GetBookingRoomCost(BookingId) AS RoomCost
FROM dbo.Bookings
WHERE BookingId = 1;