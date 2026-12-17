USE HotelManagement;
GO

SELECT c.ClientId, c.FullName
FROM dbo.Clients AS c
INNER JOIN dbo.Bookings AS b ON b.ClientId = c.ClientId
INNER JOIN dbo.Rooms AS r ON r.RoomId = b.RoomId
INNER JOIN dbo.RoomTypes AS rt ON rt.RoomTypeId = r.RoomTypeId
INNER JOIN dbo.Hotels AS h ON h.HotelId = rt.HotelId
WHERE h.Email = N'kyiv@example.com'

UNION

SELECT c.ClientId, c.FullName
FROM dbo.Clients AS c
INNER JOIN dbo.Bookings AS b ON b.ClientId = c.ClientId
INNER JOIN dbo.Rooms AS r ON r.RoomId = b.RoomId
INNER JOIN dbo.RoomTypes AS rt ON rt.RoomTypeId = r.RoomTypeId
INNER JOIN dbo.Hotels AS h ON h.HotelId = rt.HotelId
WHERE h.Email = N'lviv@example.com'
ORDER BY ClientId;


SELECT c.ClientId, c.FullName
FROM dbo.Clients AS c
INNER JOIN dbo.Bookings AS b ON b.ClientId = c.ClientId
INNER JOIN dbo.Rooms AS r ON r.RoomId = b.RoomId
INNER JOIN dbo.RoomTypes AS rt ON rt.RoomTypeId = r.RoomTypeId
INNER JOIN dbo.Hotels AS h ON h.HotelId = rt.HotelId
WHERE h.Email = N'kyiv@example.com'

EXCEPT

SELECT c.ClientId, c.FullName
FROM dbo.Clients AS c
INNER JOIN dbo.Bookings AS b ON b.ClientId = c.ClientId
INNER JOIN dbo.Rooms AS r ON r.RoomId = b.RoomId
INNER JOIN dbo.RoomTypes AS rt ON rt.RoomTypeId = r.RoomTypeId
INNER JOIN dbo.Hotels AS h ON h.HotelId = rt.HotelId
WHERE h.Email = N'lviv@example.com'
ORDER BY ClientId;


SELECT c.ClientId, c.FullName
FROM dbo.Clients AS c
INNER JOIN dbo.Bookings AS b ON b.ClientId = c.ClientId
INNER JOIN dbo.Rooms AS r ON r.RoomId = b.RoomId
INNER JOIN dbo.RoomTypes AS rt ON rt.RoomTypeId = r.RoomTypeId
INNER JOIN dbo.Hotels AS h ON h.HotelId = rt.HotelId
WHERE h.Email = N'kyiv@example.com'

INTERSECT

SELECT c.ClientId, c.FullName
FROM dbo.Clients AS c
INNER JOIN dbo.Bookings AS b ON b.ClientId = c.ClientId
INNER JOIN dbo.Rooms AS r ON r.RoomId = b.RoomId
INNER JOIN dbo.RoomTypes AS rt ON rt.RoomTypeId = r.RoomTypeId
INNER JOIN dbo.Hotels AS h ON h.HotelId = rt.HotelId
WHERE h.Email = N'lviv@example.com'
ORDER BY ClientId;