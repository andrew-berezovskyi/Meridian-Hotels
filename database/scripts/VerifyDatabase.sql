USE HotelManagement;
GO

SELECT
    (
        SELECT COUNT(*)
        FROM sys.tables
        WHERE is_ms_shipped = 0
    ) AS TableCount,
    (
        SELECT COUNT(*)
        FROM sys.columns AS c
        INNER JOIN sys.tables AS t ON t.object_id = c.object_id
        WHERE t.is_ms_shipped = 0
    ) AS ColumnCount,
    (
        SELECT COUNT(*)
        FROM sys.foreign_keys
        WHERE is_ms_shipped = 0
    ) AS ForeignKeyCount,
    (
        SELECT COUNT(*)
        FROM sys.triggers
        WHERE parent_class = 1
          AND is_ms_shipped = 0
    ) AS TriggerCount;


SELECT N'Hotels' AS TableName, COUNT(*) AS RecordCount FROM dbo.Hotels
UNION ALL
SELECT N'RoomTypes', COUNT(*) FROM dbo.RoomTypes
UNION ALL
SELECT N'Rooms', COUNT(*) FROM dbo.Rooms
UNION ALL
SELECT N'Clients', COUNT(*) FROM dbo.Clients
UNION ALL
SELECT N'Positions', COUNT(*) FROM dbo.Positions
UNION ALL
SELECT N'Employees', COUNT(*) FROM dbo.Employees
UNION ALL
SELECT N'Bookings', COUNT(*) FROM dbo.Bookings
UNION ALL
SELECT N'BookingActions', COUNT(*) FROM dbo.BookingActions
UNION ALL
SELECT N'BookingCancellations', COUNT(*) FROM dbo.BookingCancellations
UNION ALL
SELECT N'Payments', COUNT(*) FROM dbo.Payments
UNION ALL
SELECT N'CheckIns', COUNT(*) FROM dbo.CheckIns
UNION ALL
SELECT N'Services', COUNT(*) FROM dbo.Services
UNION ALL
SELECT N'OrderedServices', COUNT(*) FROM dbo.OrderedServices
ORDER BY TableName;


SELECT
    N'Overlapping bookings' AS CheckName,
    COUNT(*) AS IssueCount
FROM dbo.Bookings AS a
INNER JOIN dbo.Bookings AS b
    ON b.RoomId = a.RoomId
   AND b.BookingId > a.BookingId
   AND a.CheckInDate < b.CheckOutDate
   AND b.CheckInDate < a.CheckOutDate
WHERE a.BookingStatus NOT IN (N'Cancelled', N'NoShow')
  AND b.BookingStatus NOT IN (N'Cancelled', N'NoShow')

UNION ALL

SELECT
    N'Room capacity exceeded',
    COUNT(*)
FROM dbo.Bookings AS b
INNER JOIN dbo.Rooms AS r ON r.RoomId = b.RoomId
INNER JOIN dbo.RoomTypes AS rt ON rt.RoomTypeId = r.RoomTypeId
WHERE b.GuestCount > rt.Capacity

UNION ALL

SELECT
    N'Hotels without employees',
    COUNT(*)
FROM dbo.Hotels AS h
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Employees AS e
    WHERE e.HotelId = h.HotelId
)

UNION ALL

SELECT
    N'Inconsistent check-in status',
    COUNT(*)
FROM dbo.CheckIns AS ci
INNER JOIN dbo.Bookings AS b ON b.BookingId = ci.BookingId
WHERE (ci.CheckInStatus = N'CheckedIn'
       AND b.BookingStatus <> N'CheckedIn')
   OR (ci.CheckInStatus = N'CheckedOut'
       AND b.BookingStatus <> N'Completed')

UNION ALL

SELECT
    N'Inconsistent cancellation status',
    COUNT(*)
FROM dbo.Bookings AS b
WHERE (
    b.BookingStatus = N'Cancelled'
    AND NOT EXISTS (
        SELECT 1
        FROM dbo.BookingCancellations AS bc
        WHERE bc.BookingId = b.BookingId
    )
)
OR (
    b.BookingStatus <> N'Cancelled'
    AND EXISTS (
        SELECT 1
        FROM dbo.BookingCancellations AS bc
        WHERE bc.BookingId = b.BookingId
    )
);


DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;