USE HotelManagement;
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    CREATE TABLE dbo.Hotels
    (
        HotelId int IDENTITY(1, 1)
            CONSTRAINT PK_Hotels PRIMARY KEY,
        HotelName nvarchar(100) NOT NULL,
        Address nvarchar(250) NOT NULL,
        Phone nvarchar(25) NOT NULL,
        Email nvarchar(254) NOT NULL,
        StandardCheckInTime time(0) NOT NULL
            CONSTRAINT DF_Hotels_CheckIn DEFAULT ('14:00'),
        StandardCheckOutTime time(0) NOT NULL
            CONSTRAINT DF_Hotels_CheckOut DEFAULT ('12:00')
    );

    CREATE TABLE dbo.RoomTypes
    (
        RoomTypeId int IDENTITY(1, 1)
            CONSTRAINT PK_RoomTypes PRIMARY KEY,
        HotelId int NOT NULL,
        TypeName nvarchar(80) NOT NULL,
        Description nvarchar(1000) NULL,
        Capacity smallint NOT NULL,
        BasePrice decimal(12, 2) NOT NULL,
        SleepingPlaces smallint NOT NULL,

        CONSTRAINT UQ_RoomTypes_Hotel_Name
            UNIQUE (HotelId, TypeName),
        CONSTRAINT CK_RoomTypes_Capacity
            CHECK (Capacity > 0),
        CONSTRAINT CK_RoomTypes_Price
            CHECK (BasePrice >= 0),
        CONSTRAINT CK_RoomTypes_SleepingPlaces
            CHECK (SleepingPlaces > 0)
    );

    CREATE TABLE dbo.Rooms
    (
        RoomId int IDENTITY(1, 1)
            CONSTRAINT PK_Rooms PRIMARY KEY,
        RoomTypeId int NOT NULL,
        RoomNumber nvarchar(15) NOT NULL,
        FloorNumber smallint NOT NULL,
        TechnicalStatus nvarchar(20) NOT NULL
            CONSTRAINT DF_Rooms_Status DEFAULT (N'Available'),
        ImagePath nvarchar(500) NULL,
        Notes nvarchar(1000) NULL,

        CONSTRAINT CK_Rooms_Status
            CHECK
            (
                TechnicalStatus IN
                (N'Available', N'Maintenance', N'OutOfService')
            )
    );

    CREATE TABLE dbo.Clients
    (
        ClientId int IDENTITY(1, 1)
            CONSTRAINT PK_Clients PRIMARY KEY,
        FullName nvarchar(150) NOT NULL,
        LoginName nvarchar(80) NOT NULL
            CONSTRAINT UQ_Clients_Login UNIQUE,
        Email nvarchar(254) NOT NULL
            CONSTRAINT UQ_Clients_Email UNIQUE,
        PasswordHash nvarchar(255) NOT NULL,
        PassportNumber nvarchar(30) NOT NULL
            CONSTRAINT UQ_Clients_Passport UNIQUE,
        Phone nvarchar(25) NOT NULL,
        ClientStatus nvarchar(20) NOT NULL
            CONSTRAINT DF_Clients_Status DEFAULT (N'Active'),
        RegisteredAt datetime2(0) NOT NULL
            CONSTRAINT DF_Clients_Registered DEFAULT (SYSDATETIME()),

        CONSTRAINT CK_Clients_Status
            CHECK (ClientStatus IN (N'Active', N'Inactive', N'Blocked'))
    );

    CREATE TABLE dbo.Positions
    (
        PositionId int IDENTITY(1, 1)
            CONSTRAINT PK_Positions PRIMARY KEY,
        PositionName nvarchar(80) NOT NULL
            CONSTRAINT UQ_Positions_Name UNIQUE,
        Duties nvarchar(1000) NULL,
        BaseSalary decimal(12, 2) NOT NULL,

        CONSTRAINT CK_Positions_Salary
            CHECK (BaseSalary >= 0)
    );

    CREATE TABLE dbo.Employees
    (
        EmployeeId int IDENTITY(1, 1)
            CONSTRAINT PK_Employees PRIMARY KEY,
        HotelId int NOT NULL,
        PositionId int NOT NULL,
        FullName nvarchar(150) NOT NULL,
        Phone nvarchar(25) NOT NULL,
        Email nvarchar(254) NOT NULL
            CONSTRAINT UQ_Employees_Email UNIQUE,
        HiredOn date NOT NULL,
        ActualSalary decimal(12, 2) NOT NULL,
        EmployeeStatus nvarchar(20) NOT NULL
            CONSTRAINT DF_Employees_Status DEFAULT (N'Active'),

        CONSTRAINT CK_Employees_Salary
            CHECK (ActualSalary >= 0),
        CONSTRAINT CK_Employees_Status
            CHECK (EmployeeStatus IN (N'Active', N'Inactive'))
    );

    CREATE TABLE dbo.Bookings
    (
        BookingId int IDENTITY(1, 1)
            CONSTRAINT PK_Bookings PRIMARY KEY,
        ClientId int NOT NULL,
        RoomId int NOT NULL,
        CheckInDate date NOT NULL,
        CheckOutDate date NOT NULL,
        GuestCount smallint NOT NULL,
        PricePerNight decimal(12, 2) NOT NULL,
        BookingMethod nvarchar(20) NOT NULL,
        BookingStatus nvarchar(20) NOT NULL
            CONSTRAINT DF_Bookings_Status DEFAULT (N'Created'),
        Notes nvarchar(1000) NULL,
        CreatedAt datetime2(0) NOT NULL
            CONSTRAINT DF_Bookings_Created DEFAULT (SYSDATETIME()),

        CONSTRAINT CK_Bookings_Dates
            CHECK (CheckOutDate > CheckInDate),
        CONSTRAINT CK_Bookings_Guests
            CHECK (GuestCount > 0),
        CONSTRAINT CK_Bookings_Price
            CHECK (PricePerNight >= 0),
        CONSTRAINT CK_Bookings_Method
            CHECK (BookingMethod IN (N'Website', N'Phone', N'Reception')),
        CONSTRAINT CK_Bookings_Status
            CHECK
            (
                BookingStatus IN
                (
                    N'Created',
                    N'Confirmed',
                    N'CheckedIn',
                    N'Completed',
                    N'Cancelled',
                    N'NoShow'
                )
            )
    );

    CREATE TABLE dbo.BookingActions
    (
        BookingActionId int IDENTITY(1, 1)
            CONSTRAINT PK_BookingActions PRIMARY KEY,
        BookingId int NOT NULL,
        EmployeeId int NOT NULL,
        ActionAt datetime2(0) NOT NULL
            CONSTRAINT DF_BookingActions_At DEFAULT (SYSDATETIME()),
        ActionType nvarchar(20) NOT NULL,
        Notes nvarchar(1000) NULL,

        CONSTRAINT CK_BookingActions_Type
            CHECK (ActionType IN (N'Create', N'Confirm', N'Change', N'Cancel'))
    );

    CREATE TABLE dbo.BookingCancellations
    (
        BookingCancellationId int IDENTITY(1, 1)
            CONSTRAINT PK_BookingCancellations PRIMARY KEY,
        BookingId int NOT NULL
            CONSTRAINT UQ_BookingCancellations_Booking UNIQUE,
        CancelledAt datetime2(0) NOT NULL
            CONSTRAINT DF_Cancellations_At DEFAULT (SYSDATETIME()),
        Initiator nvarchar(20) NOT NULL,
        Reason nvarchar(1000) NOT NULL,
        RefundAmount decimal(12, 2) NOT NULL
            CONSTRAINT DF_Cancellations_Refund DEFAULT (0),

        CONSTRAINT CK_Cancellations_Initiator
            CHECK (Initiator IN (N'Client', N'Hotel')),
        CONSTRAINT CK_Cancellations_Refund
            CHECK (RefundAmount >= 0)
    );

    CREATE TABLE dbo.Payments
    (
        PaymentId int IDENTITY(1, 1)
            CONSTRAINT PK_Payments PRIMARY KEY,
        BookingId int NOT NULL,
        Amount decimal(12, 2) NOT NULL,
        PaidAt datetime2(0) NOT NULL
            CONSTRAINT DF_Payments_At DEFAULT (SYSDATETIME()),
        PaymentMethod nvarchar(20) NOT NULL,
        PaymentStatus nvarchar(20) NOT NULL
            CONSTRAINT DF_Payments_Status DEFAULT (N'Pending'),
        TransactionNumber nvarchar(100) NULL,
        Notes nvarchar(1000) NULL,

        CONSTRAINT CK_Payments_Amount
            CHECK (Amount > 0),
        CONSTRAINT CK_Payments_Method
            CHECK (PaymentMethod IN (N'Cash', N'Card', N'BankTransfer')),
        CONSTRAINT CK_Payments_Status
            CHECK (PaymentStatus IN (N'Pending', N'Succeeded', N'Failed'))
    );

    CREATE TABLE dbo.CheckIns
    (
        CheckInId int IDENTITY(1, 1)
            CONSTRAINT PK_CheckIns PRIMARY KEY,
        BookingId int NOT NULL
            CONSTRAINT UQ_CheckIns_Booking UNIQUE,
        EmployeeId int NOT NULL,
        ActualCheckInAt datetime2(0) NOT NULL,
        ActualCheckOutAt datetime2(0) NULL,
        CheckInStatus nvarchar(20) NOT NULL
            CONSTRAINT DF_CheckIns_Status DEFAULT (N'CheckedIn'),
        Notes nvarchar(1000) NULL,

        CONSTRAINT CK_CheckIns_Time
            CHECK
            (
                ActualCheckOutAt IS NULL
                OR ActualCheckOutAt > ActualCheckInAt
            ),
        CONSTRAINT CK_CheckIns_Status
            CHECK
            (
                (CheckInStatus = N'CheckedIn'
                    AND ActualCheckOutAt IS NULL)
                OR
                (CheckInStatus = N'CheckedOut'
                    AND ActualCheckOutAt IS NOT NULL)
            )
    );

    CREATE TABLE dbo.Services
    (
        ServiceId int IDENTITY(1, 1)
            CONSTRAINT PK_Services PRIMARY KEY,
        HotelId int NOT NULL,
        ServiceName nvarchar(100) NOT NULL,
        Description nvarchar(1000) NULL,
        CurrentPrice decimal(12, 2) NOT NULL,
        IsAvailable bit NOT NULL
            CONSTRAINT DF_Services_Available DEFAULT (1),

        CONSTRAINT UQ_Services_Hotel_Name
            UNIQUE (HotelId, ServiceName),
        CONSTRAINT CK_Services_Price
            CHECK (CurrentPrice >= 0)
    );

    CREATE TABLE dbo.OrderedServices
    (
        OrderedServiceId int IDENTITY(1, 1)
            CONSTRAINT PK_OrderedServices PRIMARY KEY,
        BookingId int NOT NULL,
        ServiceId int NOT NULL,
        Quantity smallint NOT NULL,
        UnitPrice decimal(12, 2) NOT NULL,
        OrderedAt datetime2(0) NOT NULL
            CONSTRAINT DF_OrderedServices_At DEFAULT (SYSDATETIME()),
        OrderStatus nvarchar(20) NOT NULL
            CONSTRAINT DF_OrderedServices_Status DEFAULT (N'Ordered'),

        CONSTRAINT CK_OrderedServices_Quantity
            CHECK (Quantity > 0),
        CONSTRAINT CK_OrderedServices_Price
            CHECK (UnitPrice >= 0),
        CONSTRAINT CK_OrderedServices_Status
            CHECK (OrderStatus IN (N'Ordered', N'Completed', N'Cancelled'))
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;

SELECT name AS TableName
FROM sys.tables
WHERE schema_id = SCHEMA_ID(N'dbo')
ORDER BY name;