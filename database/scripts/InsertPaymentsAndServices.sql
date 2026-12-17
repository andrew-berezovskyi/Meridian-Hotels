USE HotelManagement;
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    IF EXISTS (SELECT 1 FROM dbo.Payments)
        OR EXISTS (SELECT 1 FROM dbo.OrderedServices)
        THROW 51408, N'Target tables must be empty.', 1;

    DECLARE @BookingMap TABLE
    (
        LoginName nvarchar(80) NOT NULL,
        HotelEmail nvarchar(254) NOT NULL,
        RoomNumber nvarchar(15) NOT NULL,
        CheckInDate date NOT NULL,
        BookingId int NOT NULL,
        HotelId int NOT NULL,

        PRIMARY KEY
        (
            LoginName,
            HotelEmail,
            RoomNumber,
            CheckInDate
        )
    );

    INSERT INTO @BookingMap
    (
        LoginName,
        HotelEmail,
        RoomNumber,
        CheckInDate,
        BookingId,
        HotelId
    )
    SELECT
        c.LoginName,
        h.Email,
        r.RoomNumber,
        b.CheckInDate,
        b.BookingId,
        h.HotelId
    FROM dbo.Bookings AS b
    JOIN dbo.Clients AS c
        ON c.ClientId = b.ClientId
    JOIN dbo.Rooms AS r
        ON r.RoomId = b.RoomId
    JOIN dbo.RoomTypes AS rt
        ON rt.RoomTypeId = r.RoomTypeId
    JOIN dbo.Hotels AS h
        ON h.HotelId = rt.HotelId;

    DECLARE @PaymentData TABLE
    (
        LoginName nvarchar(80) NOT NULL,
        HotelEmail nvarchar(254) NOT NULL,
        RoomNumber nvarchar(15) NOT NULL,
        CheckInDate date NOT NULL,
        Amount decimal(12, 2) NOT NULL,
        PaidAt datetime2(0) NOT NULL,
        PaymentMethod nvarchar(20) NOT NULL,
        PaymentStatus nvarchar(20) NOT NULL,
        TransactionNumber nvarchar(100) NULL
    );

    INSERT INTO @PaymentData
    (
        LoginName,
        HotelEmail,
        RoomNumber,
        CheckInDate,
        Amount,
        PaidAt,
        PaymentMethod,
        PaymentStatus,
        TransactionNumber
    )
    VALUES
    (
        N'kovalenko', N'kyiv@example.com', N'101',
        '20261001', 1000.00, '2026-09-20T10:00:00',
        N'Card', N'Succeeded', N'DEMO-T001'
    ),
    (
        N'kovalenko', N'kyiv@example.com', N'101',
        '20261001', 3200.00, '2026-10-04T11:00:00',
        N'Cash', N'Succeeded', NULL
    ),
    (
        N'kovalenko', N'kyiv@example.com', N'101',
        '20261101', 1500.00, '2026-10-10T10:00:00',
        N'Card', N'Succeeded', N'DEMO-T002'
    ),
    (
        N'bondar', N'kyiv@example.com', N'201',
        '20261020', 8100.00, '2026-10-23T11:00:00',
        N'Card', N'Succeeded', N'DEMO-T003'
    ),
    (
        N'shevchenko', N'kyiv@example.com', N'201',
        '20261101', 1000.00, '2026-10-12T10:00:00',
        N'Card', N'Succeeded', N'DEMO-T004'
    ),
    (
        N'tkachenko', N'kyiv@example.com', N'202',
        '20261022', 3000.00, '2026-10-22T14:05:00',
        N'Cash', N'Succeeded', NULL
    ),
    (
        N'kravchenko', N'kyiv@example.com', N'301',
        '20261104', 1000.00, '2026-10-13T12:05:00',
        N'Card', N'Failed', N'DEMO-T005'
    ),
    (
        N'melnyk', N'lviv@example.com', N'101',
        '20261101', 1300.00, '2026-10-14T10:10:00',
        N'BankTransfer', N'Pending', N'DEMO-T006'
    ),
    (
        N'bondar', N'lviv@example.com', N'102',
        '20261105', 1250.00, '2026-10-15T12:05:00',
        N'Card', N'Succeeded', N'DEMO-T007'
    );

    INSERT INTO dbo.Payments
    (
        BookingId,
        Amount,
        PaidAt,
        PaymentMethod,
        PaymentStatus,
        TransactionNumber
    )
    SELECT
        b.BookingId,
        d.Amount,
        d.PaidAt,
        d.PaymentMethod,
        d.PaymentStatus,
        d.TransactionNumber
    FROM @PaymentData AS d
    JOIN @BookingMap AS b
        ON b.LoginName = d.LoginName
        AND b.HotelEmail = d.HotelEmail
        AND b.RoomNumber = d.RoomNumber
        AND b.CheckInDate = d.CheckInDate;

    IF @@ROWCOUNT <> 9
        THROW 51409, N'Payment booking not found.', 1;

    DECLARE @ServiceData TABLE
    (
        LoginName nvarchar(80) NOT NULL,
        HotelEmail nvarchar(254) NOT NULL,
        RoomNumber nvarchar(15) NOT NULL,
        CheckInDate date NOT NULL,
        ServiceName nvarchar(100) NOT NULL,
        Quantity smallint NOT NULL,
        UnitPrice decimal(12, 2) NOT NULL,
        OrderedAt datetime2(0) NOT NULL,
        OrderStatus nvarchar(20) NOT NULL
    );

    INSERT INTO @ServiceData
    (
        LoginName,
        HotelEmail,
        RoomNumber,
        CheckInDate,
        ServiceName,
        Quantity,
        UnitPrice,
        OrderedAt,
        OrderStatus
    )
    VALUES
    (
        N'kovalenko', N'kyiv@example.com', N'101',
        '20261001', N'Сніданок', 2, 230.00,
        '2026-10-02T08:00:00', N'Completed'
    ),
    (
        N'kovalenko', N'kyiv@example.com', N'101',
        '20261001', N'Прання', 1, 180.00,
        '2026-10-02T12:00:00', N'Completed'
    ),
    (
        N'kovalenko', N'kyiv@example.com', N'101',
        '20261101', N'Сніданок', 2, 250.00,
        '2026-10-10T10:10:00', N'Ordered'
    ),
    (
        N'bondar', N'kyiv@example.com', N'201',
        '20261020', N'Трансфер', 1, 600.00,
        '2026-10-23T09:00:00', N'Completed'
    ),
    (
        N'tkachenko', N'kyiv@example.com', N'202',
        '20261022', N'Сніданок', 3, 250.00,
        '2026-10-23T08:00:00', N'Completed'
    ),
    (
        N'tkachenko', N'kyiv@example.com', N'202',
        '20261022', N'Прання', 1, 180.00,
        '2026-10-23T12:00:00', N'Ordered'
    ),
    (
        N'melnyk', N'lviv@example.com', N'101',
        '20261101', N'Сніданок', 2, 220.00,
        '2026-10-14T10:10:00', N'Ordered'
    ),
    (
        N'bondar', N'lviv@example.com', N'102',
        '20261105', N'Паркування', 3, 100.00,
        '2026-10-15T12:10:00', N'Ordered'
    );

    INSERT INTO dbo.OrderedServices
    (
        BookingId,
        ServiceId,
        Quantity,
        UnitPrice,
        OrderedAt,
        OrderStatus
    )
    SELECT
        b.BookingId,
        s.ServiceId,
        d.Quantity,
        d.UnitPrice,
        d.OrderedAt,
        d.OrderStatus
    FROM @ServiceData AS d
    JOIN @BookingMap AS b
        ON b.LoginName = d.LoginName
        AND b.HotelEmail = d.HotelEmail
        AND b.RoomNumber = d.RoomNumber
        AND b.CheckInDate = d.CheckInDate
    JOIN dbo.Services AS s
        ON s.HotelId = b.HotelId
        AND s.ServiceName = d.ServiceName;

    IF @@ROWCOUNT <> 8
        THROW 51410, N'Booking or service not found.', 1;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;

SELECT N'Payments' AS TableName, COUNT(*) AS RecordCount
FROM dbo.Payments
UNION ALL
SELECT N'OrderedServices', COUNT(*)
FROM dbo.OrderedServices;

SELECT
    PaymentStatus,
    COUNT(*) AS PaymentCount,
    SUM(Amount) AS TotalAmount
FROM dbo.Payments
GROUP BY PaymentStatus
ORDER BY PaymentStatus;

SELECT
    c.FullName AS ClientName,
    h.HotelName,
    s.ServiceName,
    os.Quantity,
    os.UnitPrice,
    os.Quantity * os.UnitPrice AS TotalPrice,
    os.OrderStatus
FROM dbo.OrderedServices AS os
JOIN dbo.Services AS s
    ON s.ServiceId = os.ServiceId
JOIN dbo.Hotels AS h
    ON h.HotelId = s.HotelId
JOIN dbo.Bookings AS b
    ON b.BookingId = os.BookingId
JOIN dbo.Clients AS c
    ON c.ClientId = b.ClientId
ORDER BY os.OrderedServiceId;