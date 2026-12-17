USE HotelManagement;
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    ALTER TABLE dbo.RoomTypes
    ADD CONSTRAINT FK_RoomTypes_Hotels
        FOREIGN KEY (HotelId)
        REFERENCES dbo.Hotels (HotelId);

    ALTER TABLE dbo.Rooms
    ADD CONSTRAINT FK_Rooms_RoomTypes
        FOREIGN KEY (RoomTypeId)
        REFERENCES dbo.RoomTypes (RoomTypeId);

    ALTER TABLE dbo.Employees
    ADD CONSTRAINT FK_Employees_Hotels
        FOREIGN KEY (HotelId)
        REFERENCES dbo.Hotels (HotelId);

    ALTER TABLE dbo.Employees
    ADD CONSTRAINT FK_Employees_Positions
        FOREIGN KEY (PositionId)
        REFERENCES dbo.Positions (PositionId);

    ALTER TABLE dbo.Bookings
    ADD CONSTRAINT FK_Bookings_Clients
        FOREIGN KEY (ClientId)
        REFERENCES dbo.Clients (ClientId);

    ALTER TABLE dbo.Bookings
    ADD CONSTRAINT FK_Bookings_Rooms
        FOREIGN KEY (RoomId)
        REFERENCES dbo.Rooms (RoomId);

    ALTER TABLE dbo.BookingActions
    ADD CONSTRAINT FK_BookingActions_Bookings
        FOREIGN KEY (BookingId)
        REFERENCES dbo.Bookings (BookingId);

    ALTER TABLE dbo.BookingActions
    ADD CONSTRAINT FK_BookingActions_Employees
        FOREIGN KEY (EmployeeId)
        REFERENCES dbo.Employees (EmployeeId);

    ALTER TABLE dbo.BookingCancellations
    ADD CONSTRAINT FK_Cancellations_Bookings
        FOREIGN KEY (BookingId)
        REFERENCES dbo.Bookings (BookingId);

    ALTER TABLE dbo.Payments
    ADD CONSTRAINT FK_Payments_Bookings
        FOREIGN KEY (BookingId)
        REFERENCES dbo.Bookings (BookingId);

    ALTER TABLE dbo.CheckIns
    ADD CONSTRAINT FK_CheckIns_Bookings
        FOREIGN KEY (BookingId)
        REFERENCES dbo.Bookings (BookingId);

    ALTER TABLE dbo.CheckIns
    ADD CONSTRAINT FK_CheckIns_Employees
        FOREIGN KEY (EmployeeId)
        REFERENCES dbo.Employees (EmployeeId);

    ALTER TABLE dbo.Services
    ADD CONSTRAINT FK_Services_Hotels
        FOREIGN KEY (HotelId)
        REFERENCES dbo.Hotels (HotelId);

    ALTER TABLE dbo.OrderedServices
    ADD CONSTRAINT FK_OrderedServices_Bookings
        FOREIGN KEY (BookingId)
        REFERENCES dbo.Bookings (BookingId);

    ALTER TABLE dbo.OrderedServices
    ADD CONSTRAINT FK_OrderedServices_Services
        FOREIGN KEY (ServiceId)
        REFERENCES dbo.Services (ServiceId);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;

SELECT
    fk.name AS ForeignKeyName,
    OBJECT_NAME(fk.parent_object_id) AS ChildTable,
    OBJECT_NAME(fk.referenced_object_id) AS ParentTable
FROM sys.foreign_keys AS fk
WHERE fk.schema_id = SCHEMA_ID(N'dbo')
ORDER BY ChildTable, ForeignKeyName;