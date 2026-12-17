USE HotelManagement;
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    IF EXISTS (SELECT 1 FROM dbo.Bookings)
        THROW 51403, N'Bookings must be empty.', 1;

    DECLARE @BookingData TABLE
    (
        LoginName nvarchar(80) NOT NULL,
        HotelEmail nvarchar(254) NOT NULL,
        RoomNumber nvarchar(15) NOT NULL,
        CheckInDate date NOT NULL,
        CheckOutDate date NOT NULL,
        GuestCount smallint NOT NULL,
        PricePerNight decimal(12, 2) NOT NULL,
        BookingMethod nvarchar(20) NOT NULL,
        BookingStatus nvarchar(20) NOT NULL,
        CreatedAt datetime2(0) NOT NULL
    );

    INSERT INTO @BookingData
    (
        LoginName,
        HotelEmail,
        RoomNumber,
        CheckInDate,
        CheckOutDate,
        GuestCount,
        PricePerNight,
        BookingMethod,
        BookingStatus,
        CreatedAt
    )
    VALUES
    (
        N'kovalenko', N'kyiv@example.com', N'101',
        '20261001', '20261004', 2, 1400.00,
        N'Website', N'Confirmed', '2026-09-20T10:00:00'
    ),
    (
        N'kovalenko', N'kyiv@example.com', N'101',
        '20261101', '20261104', 2, 1500.00,
        N'Website', N'Confirmed', '2026-10-10T10:00:00'
    ),
    (
        N'melnyk', N'kyiv@example.com', N'102',
        '20261101', '20261103', 1, 1500.00,
        N'Phone', N'Created', '2026-10-11T10:00:00'
    ),
    (
        N'bondar', N'kyiv@example.com', N'201',
        '20261020', '20261023', 2, 2700.00,
        N'Reception', N'Confirmed', '2026-10-20T14:00:00'
    ),
    (
        N'shevchenko', N'kyiv@example.com', N'201',
        '20261101', '20261105', 2, 2800.00,
        N'Website', N'Cancelled', '2026-10-12T10:00:00'
    ),
    (
        N'tkachenko', N'kyiv@example.com', N'202',
        '20261022', '20261026', 3, 2800.00,
        N'Reception', N'Confirmed', '2026-10-22T14:00:00'
    ),
    (
        N'kravchenko', N'kyiv@example.com', N'301',
        '20261104', '20261106', 4, 3100.00,
        N'Phone', N'Confirmed', '2026-10-13T12:00:00'
    ),
    (
        N'melnyk', N'lviv@example.com', N'101',
        '20261101', '20261103', 2, 1300.00,
        N'Website', N'Confirmed', '2026-10-14T10:00:00'
    ),
    (
        N'bondar', N'lviv@example.com', N'102',
        '20261105', '20261108', 1, 1250.00,
        N'Phone', N'Confirmed', '2026-10-15T12:00:00'
    ),
    (
        N'shevchenko', N'kyiv@example.com', N'102',
        '20261010', '20261012', 1, 1500.00,
        N'Website', N'NoShow', '2026-10-01T10:00:00'
    ),
    (
        N'tkachenko', N'lviv@example.com', N'103',
        '20261106', '20261109', 2, 1300.00,
        N'Reception', N'Confirmed', '2026-10-16T12:00:00'
    ),
    (
        N'kravchenko', N'kyiv@example.com', N'201',
        '20261101', '20261105', 2, 2800.00,
        N'Website', N'Confirmed', '2026-10-17T10:00:00'
    );

    IF EXISTS
    (
        SELECT 1
        FROM @BookingData AS d
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM dbo.Clients AS c
            WHERE c.LoginName = d.LoginName
        )
        OR NOT EXISTS
        (
            SELECT 1
            FROM dbo.Rooms AS r
            JOIN dbo.RoomTypes AS rt
                ON rt.RoomTypeId = r.RoomTypeId
            JOIN dbo.Hotels AS h
                ON h.HotelId = rt.HotelId
            WHERE h.Email = d.HotelEmail
                AND r.RoomNumber = d.RoomNumber
        )
    )
        THROW 51404, N'Client or room is missing.', 1;

    INSERT INTO dbo.Bookings
    (
        ClientId,
        RoomId,
        CheckInDate,
        CheckOutDate,
        GuestCount,
        PricePerNight,
        BookingMethod,
        BookingStatus,
        CreatedAt
    )
    SELECT
        c.ClientId,
        r.RoomId,
        d.CheckInDate,
        d.CheckOutDate,
        d.GuestCount,
        d.PricePerNight,
        d.BookingMethod,
        d.BookingStatus,
        d.CreatedAt
    FROM @BookingData AS d
    JOIN dbo.Clients AS c
        ON c.LoginName = d.LoginName
    JOIN dbo.Hotels AS h
        ON h.Email = d.HotelEmail
    JOIN dbo.RoomTypes AS rt
        ON rt.HotelId = h.HotelId
    JOIN dbo.Rooms AS r
        ON r.RoomTypeId = rt.RoomTypeId
        AND r.RoomNumber = d.RoomNumber;

    IF @@ROWCOUNT <> 12
        THROW 51405, N'Unexpected booking count.', 1;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;

SELECT
    b.BookingId,
    c.FullName,
    h.HotelName,
    r.RoomNumber,
    b.CheckInDate,
    b.CheckOutDate,
    b.GuestCount,
    b.PricePerNight,
    b.BookingMethod,
    b.BookingStatus
FROM dbo.Bookings AS b
JOIN dbo.Clients AS c
    ON c.ClientId = b.ClientId
JOIN dbo.Rooms AS r
    ON r.RoomId = b.RoomId
JOIN dbo.RoomTypes AS rt
    ON rt.RoomTypeId = r.RoomTypeId
JOIN dbo.Hotels AS h
    ON h.HotelId = rt.HotelId
ORDER BY h.HotelName, r.RoomNumber, b.CheckInDate, b.BookingId;