USE HotelManagement;
GO
SET NOCOUNT ON;

-- Assertions for a freshly installed demo database. These do not rely on identity order.
IF (SELECT COUNT(*) FROM sys.tables WHERE schema_id = SCHEMA_ID(N'dbo')) <> 13
    THROW 51601, N'Expected 13 application tables.', 1;
IF (SELECT COUNT(*) FROM dbo.Hotels) <> 2
    THROW 51602, N'Expected two hotels.', 1;
IF (SELECT COUNT(*) FROM dbo.Rooms) <> 20
    THROW 51603, N'Expected 20 rooms.', 1;
IF (SELECT COUNT(*) FROM dbo.Services) <> 6
    THROW 51604, N'Expected six services.', 1;
IF (SELECT COUNT(*) FROM dbo.Bookings) <> 12
    THROW 51605, N'Expected 12 bookings.', 1;
IF (SELECT COUNT(*) FROM dbo.Payments) <> 9
    THROW 51606, N'Expected nine payments.', 1;
IF (SELECT COUNT(*) FROM dbo.OrderedServices) <> 8
    THROW 51607, N'Expected eight ordered services.', 1;
IF (SELECT SUM(Amount) FROM dbo.Payments WHERE PaymentStatus = N'Succeeded') <> 19050.00
    THROW 51608, N'Unexpected successful payment total.', 1;
IF (SELECT COUNT(*) FROM dbo.Bookings WHERE BookingStatus = N'Completed') <> 2
    OR (SELECT COUNT(*) FROM dbo.Bookings WHERE BookingStatus = N'CheckedIn') <> 1
    THROW 51609, N'Stay triggers did not synchronize booking statuses.', 1;

DECLARE @BookingId int =
(
    SELECT b.BookingId
    FROM dbo.Bookings AS b
    JOIN dbo.Clients AS c ON c.ClientId = b.ClientId
    WHERE c.LoginName = N'kovalenko' AND b.CheckInDate = '20261001'
);
DECLARE @Count int, @Total decimal(38, 2);
EXEC dbo.usp_GetBookingPaymentSummary
    @BookingId = @BookingId, @PaymentCount = @Count OUTPUT, @TotalPaid = @Total OUTPUT;
IF @Count <> 2 OR @Total <> 4200.00
    THROW 51610, N'Payment summary output parameters do not match demo data.', 1;

-- First UPDATE succeeds; the invalid second UPDATE must cause a complete rollback.
DECLARE @FirstId int = (SELECT MIN(ServiceId) FROM dbo.Services);
DECLARE @SecondId int = (SELECT MAX(ServiceId) FROM dbo.Services);
DECLARE @Original decimal(12, 2) =
    (SELECT CurrentPrice FROM dbo.Services WHERE ServiceId = @FirstId);
DECLARE @Rejected bit = 0;
BEGIN TRY
    BEGIN TRANSACTION;
    UPDATE dbo.Services SET CurrentPrice = @Original + 1 WHERE ServiceId = @FirstId;
    UPDATE dbo.Services SET CurrentPrice = -1 WHERE ServiceId = @SecondId;
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF ERROR_NUMBER() = 547 AND ERROR_MESSAGE() LIKE N'%CK_Services_Price%'
        SET @Rejected = 1;
    ELSE
        THROW;
END CATCH;
IF @Rejected = 0
    THROW 51611, N'Negative prices were not rejected.', 1;
IF (SELECT CurrentPrice FROM dbo.Services WHERE ServiceId = @FirstId) <> @Original
    THROW 51612, N'Rollback did not restore the first price.', 1;

PRINT N'PASS: schema, demo data, stay triggers, payment procedure, CHECK and rollback.';
GO
