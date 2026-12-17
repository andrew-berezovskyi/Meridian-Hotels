	USE HotelManagement;
GO

SELECT
    FullName,
    Email
FROM dbo.Clients
ORDER BY ClientId;

SELECT DISTINCT
    BookingMethod
FROM dbo.Bookings
ORDER BY BookingMethod;

SELECT TOP (3)
    RoomTypeId,
    TypeName,
    BasePrice
FROM dbo.RoomTypes
ORDER BY BasePrice DESC, RoomTypeId;

SELECT
    FullName AS ClientName,
    Email AS EmailAddress,
    Phone AS PhoneNumber
FROM dbo.Clients
ORDER BY ClientId;

SELECT
    ServiceId,
    ServiceName,
    CurrentPrice
FROM dbo.Services
ORDER BY CurrentPrice ASC, ServiceId;

SELECT
    EmployeeId,
    FullName,
    ActualSalary
FROM dbo.Employees
ORDER BY ActualSalary DESC, EmployeeId;

SELECT
    ClientId,
    FullName,
    Email
FROM dbo.Clients
ORDER BY ClientId
OFFSET 0 ROWS
FETCH NEXT 3 ROWS ONLY;

SELECT
    ClientId,
    FullName,
    Email
FROM dbo.Clients
ORDER BY ClientId
OFFSET 3 ROWS
FETCH NEXT 3 ROWS ONLY;