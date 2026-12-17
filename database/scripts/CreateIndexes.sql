USE HotelManagement;
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE UNIQUE INDEX UX_Payments_TransactionNumber
        ON dbo.Payments (TransactionNumber)
        WHERE TransactionNumber IS NOT NULL;

    CREATE INDEX IX_Bookings_Room_Period
        ON dbo.Bookings (RoomId, CheckInDate, CheckOutDate)
        INCLUDE (BookingStatus, GuestCount);

    CREATE INDEX IX_Bookings_Client
        ON dbo.Bookings (ClientId);

    CREATE INDEX IX_Rooms_Type_Number
        ON dbo.Rooms (RoomTypeId, RoomNumber);

    CREATE INDEX IX_Payments_Booking
        ON dbo.Payments (BookingId)
        INCLUDE (Amount, PaymentStatus);

    CREATE INDEX IX_OrderedServices_Booking
        ON dbo.OrderedServices (BookingId);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;

SELECT
    t.name AS TableName,
    i.name AS IndexName,
    i.is_unique AS IsUnique
FROM sys.indexes AS i
JOIN sys.tables AS t
    ON t.object_id = i.object_id
WHERE t.schema_id = SCHEMA_ID(N'dbo')
    AND i.is_primary_key = 0
    AND i.is_unique_constraint = 0
    AND i.name IS NOT NULL
ORDER BY TableName, IndexName;