USE HotelManagement;
GO

SELECT
    COUNT(*) AS PaymentCount,
    SUM(Amount) AS TotalAmount,
    AVG(Amount) AS AverageAmount,
    MIN(Amount) AS MinimumAmount,
    MAX(Amount) AS MaximumAmount
FROM dbo.Payments
WHERE PaymentStatus = N'Succeeded';


SELECT
    BookingStatus,
    COUNT(*) AS BookingCount
FROM dbo.Bookings
GROUP BY BookingStatus
ORDER BY BookingStatus;


SELECT
    c.ClientId,
    c.FullName AS ClientName,
    COUNT(b.BookingId) AS BookingCount
FROM dbo.Clients AS c
LEFT JOIN dbo.Bookings AS b ON b.ClientId = c.ClientId
GROUP BY c.ClientId, c.FullName
ORDER BY c.ClientId;


SELECT
    c.ClientId,
    c.FullName AS ClientName,
    COUNT(b.BookingId) AS BookingCount
FROM dbo.Clients AS c
INNER JOIN dbo.Bookings AS b ON b.ClientId = c.ClientId
GROUP BY c.ClientId, c.FullName
HAVING COUNT(b.BookingId) >= 2
ORDER BY c.ClientId;


SELECT
    h.HotelId,
    h.HotelName,
    COUNT(e.EmployeeId) AS EmployeeCount,
    AVG(e.ActualSalary) AS AverageSalary,
    MIN(e.ActualSalary) AS MinimumSalary,
    MAX(e.ActualSalary) AS MaximumSalary,
    SUM(e.ActualSalary) AS TotalSalary
FROM dbo.Hotels AS h
INNER JOIN dbo.Employees AS e ON e.HotelId = h.HotelId
GROUP BY h.HotelId, h.HotelName
ORDER BY h.HotelId;


SELECT
    b.BookingId,
    c.FullName AS ClientName,
    SUM(p.Amount) AS TotalPaid
FROM dbo.Bookings AS b
INNER JOIN dbo.Clients AS c ON c.ClientId = b.ClientId
INNER JOIN dbo.Payments AS p ON p.BookingId = b.BookingId
WHERE p.PaymentStatus = N'Succeeded'
GROUP BY b.BookingId, c.FullName
HAVING SUM(p.Amount) > 2000
ORDER BY TotalPaid DESC, b.BookingId;


SELECT
    h.HotelId,
    h.HotelName,
    s.ServiceId,
    s.ServiceName,
    SUM(os.Quantity) AS TotalQuantity,
    SUM(os.Quantity * os.UnitPrice) AS TotalCost
FROM dbo.OrderedServices AS os
INNER JOIN dbo.Services AS s ON s.ServiceId = os.ServiceId
INNER JOIN dbo.Hotels AS h ON h.HotelId = s.HotelId
WHERE os.OrderStatus <> N'Cancelled'
GROUP BY
    h.HotelId,
    h.HotelName,
    s.ServiceId,
    s.ServiceName
ORDER BY h.HotelId, s.ServiceId;