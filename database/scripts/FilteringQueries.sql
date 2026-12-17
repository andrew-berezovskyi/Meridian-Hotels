USE HotelManagement;
GO

SELECT
    RoomTypeId,
    TypeName,
    Capacity,
    BasePrice
FROM dbo.RoomTypes
WHERE BasePrice > 2000
ORDER BY BasePrice, RoomTypeId;

SELECT
    BookingId,
    CheckInDate,
    CheckOutDate,
    GuestCount,
    BookingStatus
FROM dbo.Bookings
WHERE BookingStatus = N'Confirmed'
    AND GuestCount >= 2
ORDER BY BookingId;

SELECT
    ClientId,
    FullName,
    Email
FROM dbo.Clients
WHERE FullName LIKE N'К%'
ORDER BY FullName, ClientId;

SELECT
    ServiceId,
    ServiceName,
    CurrentPrice
FROM dbo.Services
WHERE ServiceName LIKE N'%ран%'
ORDER BY ServiceId;

SELECT
    PaymentId,
    Amount,
    PaymentMethod,
    PaymentStatus
FROM dbo.Payments
WHERE Amount BETWEEN 1000 AND 3000
ORDER BY Amount, PaymentId;

SELECT
    BookingId,
    CheckInDate,
    CheckOutDate,
    BookingStatus
FROM dbo.Bookings
WHERE CheckInDate BETWEEN '20261101' AND '20261105'
ORDER BY CheckInDate, BookingId;

SELECT
    RoomId,
    RoomNumber,
    TechnicalStatus
FROM dbo.Rooms
WHERE TechnicalStatus <> N'Available'
ORDER BY RoomId;

SELECT
    CheckInId,
    BookingId,
    ActualCheckInAt,
    ActualCheckOutAt
FROM dbo.CheckIns
WHERE ActualCheckOutAt IS NULL
ORDER BY CheckInId;