USE HotelManagement;
GO

SELECT
    c.ClientId,
    c.FullName
FROM dbo.Clients AS c
WHERE EXISTS (
    SELECT 1
    FROM dbo.Bookings AS b
    WHERE b.ClientId = c.ClientId
)
ORDER BY c.ClientId;


SELECT
    c.ClientId,
    c.FullName
FROM dbo.Clients AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Bookings AS b
    WHERE b.ClientId = c.ClientId
)
ORDER BY c.ClientId;


SELECT
    c.ClientId,
    c.FullName
FROM dbo.Clients AS c
WHERE c.ClientId IN (
    SELECT b.ClientId
    FROM dbo.Bookings AS b
    WHERE b.BookingStatus = N'Confirmed'
)
ORDER BY c.ClientId;


SELECT
    rt.RoomTypeId,
    rt.TypeName,
    rt.BasePrice
FROM dbo.RoomTypes AS rt
WHERE rt.BasePrice > (
    SELECT AVG(BasePrice)
    FROM dbo.RoomTypes
)
ORDER BY rt.BasePrice DESC, rt.RoomTypeId;


SELECT
    e.EmployeeId,
    e.FullName,
    e.ActualSalary
FROM dbo.Employees AS e
WHERE e.ActualSalary > ANY (
    SELECT other.ActualSalary
    FROM dbo.Employees AS other
    INNER JOIN dbo.Hotels AS h ON h.HotelId = other.HotelId
    WHERE h.Email = N'lviv@example.com'
)
ORDER BY e.ActualSalary DESC, e.EmployeeId;


SELECT
    e.EmployeeId,
    e.FullName,
    e.ActualSalary
FROM dbo.Employees AS e
WHERE e.ActualSalary > ALL (
    SELECT other.ActualSalary
    FROM dbo.Employees AS other
    INNER JOIN dbo.Hotels AS h ON h.HotelId = other.HotelId
    WHERE h.Email = N'lviv@example.com'
)
ORDER BY e.ActualSalary DESC, e.EmployeeId;