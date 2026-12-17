USE HotelManagement;
GO

SELECT
    b.BookingId,
    c.FullName AS ClientName,
    h.HotelName,
    r.RoomNumber,
    b.CheckInDate,
    b.CheckOutDate,
    b.BookingStatus
FROM dbo.Bookings AS b
INNER JOIN dbo.Clients AS c ON c.ClientId = b.ClientId
INNER JOIN dbo.Rooms AS r ON r.RoomId = b.RoomId
INNER JOIN dbo.RoomTypes AS rt ON rt.RoomTypeId = r.RoomTypeId
INNER JOIN dbo.Hotels AS h ON h.HotelId = rt.HotelId
ORDER BY b.BookingId;


SELECT
    c.ClientId,
    c.FullName AS ClientName,
    b.BookingId,
    b.CheckInDate,
    b.BookingStatus
FROM dbo.Clients AS c
LEFT JOIN dbo.Bookings AS b ON b.ClientId = c.ClientId
ORDER BY c.ClientId, b.BookingId;


SELECT
    p.PositionName,
    e.FullName AS EmployeeName,
    e.ActualSalary
FROM dbo.Employees AS e
RIGHT JOIN dbo.Positions AS p ON p.PositionId = e.PositionId
ORDER BY p.PositionId, e.EmployeeId;


SELECT
    c.ClientId,
    c.FullName AS ClientName,
    e.EmployeeId,
    e.FullName AS EmployeeName,
    e.Email
FROM dbo.Clients AS c
FULL JOIN dbo.Employees AS e ON e.Email = c.Email
ORDER BY c.ClientId, e.EmployeeId;


SELECT
    h.HotelName,
    p.PositionName
FROM dbo.Hotels AS h
CROSS JOIN dbo.Positions AS p
ORDER BY h.HotelId, p.PositionId;