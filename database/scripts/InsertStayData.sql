USE HotelManagement;
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    IF EXISTS (SELECT 1 FROM dbo.BookingActions)
        OR EXISTS (SELECT 1 FROM dbo.BookingCancellations)
        OR EXISTS (SELECT 1 FROM dbo.CheckIns)
        THROW 51406, N'Target tables must be empty.', 1;

    DECLARE @BookingMap TABLE
    (
        LoginName nvarchar(80) NOT NULL,
        HotelEmail nvarchar(254) NOT NULL,
        RoomNumber nvarchar(15) NOT NULL,
        CheckInDate date NOT NULL,
        BookingId int NOT NULL,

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
        BookingId
    )
    SELECT
        c.LoginName,
        h.Email,
        r.RoomNumber,
        b.CheckInDate,
        b.BookingId
    FROM dbo.Bookings AS b
    JOIN dbo.Clients AS c
        ON c.ClientId = b.ClientId
    JOIN dbo.Rooms AS r
        ON r.RoomId = b.RoomId
    JOIN dbo.RoomTypes AS rt
        ON rt.RoomTypeId = r.RoomTypeId
    JOIN dbo.Hotels AS h
        ON h.HotelId = rt.HotelId;

    DECLARE @AndriiStayId int =
    (
        SELECT BookingId
        FROM @BookingMap
        WHERE LoginName = N'kovalenko'
            AND HotelEmail = N'kyiv@example.com'
            AND RoomNumber = N'101'
            AND CheckInDate = '20261001'
    );

    DECLARE @OlenaBookingId int =
    (
        SELECT BookingId
        FROM @BookingMap
        WHERE LoginName = N'melnyk'
            AND HotelEmail = N'kyiv@example.com'
            AND RoomNumber = N'102'
            AND CheckInDate = '20261101'
    );

    DECLARE @MaksymStayId int =
    (
        SELECT BookingId
        FROM @BookingMap
        WHERE LoginName = N'bondar'
            AND HotelEmail = N'kyiv@example.com'
            AND RoomNumber = N'201'
            AND CheckInDate = '20261020'
    );

    DECLARE @IrynaCancellationId int =
    (
        SELECT BookingId
        FROM @BookingMap
        WHERE LoginName = N'shevchenko'
            AND HotelEmail = N'kyiv@example.com'
            AND RoomNumber = N'201'
            AND CheckInDate = '20261101'
    );

    DECLARE @OlehStayId int =
    (
        SELECT BookingId
        FROM @BookingMap
        WHERE LoginName = N'tkachenko'
            AND HotelEmail = N'kyiv@example.com'
            AND RoomNumber = N'202'
            AND CheckInDate = '20261022'
    );

    DECLARE @MariiaBookingId int =
    (
        SELECT BookingId
        FROM @BookingMap
        WHERE LoginName = N'kravchenko'
            AND HotelEmail = N'kyiv@example.com'
            AND RoomNumber = N'301'
            AND CheckInDate = '20261104'
    );

    DECLARE @MaksymLvivBookingId int =
    (
        SELECT BookingId
        FROM @BookingMap
        WHERE LoginName = N'bondar'
            AND HotelEmail = N'lviv@example.com'
            AND RoomNumber = N'102'
            AND CheckInDate = '20261105'
    );

    DECLARE @OlehLvivBookingId int =
    (
        SELECT BookingId
        FROM @BookingMap
        WHERE LoginName = N'tkachenko'
            AND HotelEmail = N'lviv@example.com'
            AND RoomNumber = N'103'
            AND CheckInDate = '20261106'
    );

    DECLARE @YuliiaId int =
    (
        SELECT EmployeeId
        FROM dbo.Employees
        WHERE Email = N'employee1@example.com'
    );

    DECLARE @SerhiiId int =
    (
        SELECT EmployeeId
        FROM dbo.Employees
        WHERE Email = N'employee2@example.com'
    );

    DECLARE @IhorId int =
    (
        SELECT EmployeeId
        FROM dbo.Employees
        WHERE Email = N'employee4@example.com'
    );

    IF @AndriiStayId IS NULL
        OR @OlenaBookingId IS NULL
        OR @MaksymStayId IS NULL
        OR @IrynaCancellationId IS NULL
        OR @OlehStayId IS NULL
        OR @MariiaBookingId IS NULL
        OR @MaksymLvivBookingId IS NULL
        OR @OlehLvivBookingId IS NULL
        OR @YuliiaId IS NULL
        OR @SerhiiId IS NULL
        OR @IhorId IS NULL
        THROW 51407, N'Booking or employee is missing.', 1;

    INSERT INTO dbo.BookingActions
    (
        BookingId,
        EmployeeId,
        ActionAt,
        ActionType,
        Notes
    )
    VALUES
    (
        @OlenaBookingId,
        @YuliiaId,
        '2026-10-11T10:00:00',
        N'Create',
        N'Бронювання телефоном'
    ),
    (
        @OlenaBookingId,
        @SerhiiId,
        '2026-10-12T11:00:00',
        N'Change',
        N'Уточнення приміток'
    ),
    (
        @MaksymStayId,
        @YuliiaId,
        '2026-10-20T14:00:00',
        N'Create',
        N'Прибуття без попереднього бронювання'
    ),
    (
        @OlehStayId,
        @SerhiiId,
        '2026-10-22T14:00:00',
        N'Create',
        N'Бронювання на рецепції'
    ),
    (
        @MariiaBookingId,
        @YuliiaId,
        '2026-10-13T12:00:00',
        N'Create',
        N'Бронювання телефоном'
    ),
    (
        @MaksymLvivBookingId,
        @IhorId,
        '2026-10-15T12:00:00',
        N'Create',
        N'Бронювання телефоном'
    ),
    (
        @OlehLvivBookingId,
        @IhorId,
        '2026-10-16T12:00:00',
        N'Create',
        N'Бронювання на рецепції'
    );

    INSERT INTO dbo.BookingCancellations
    (
        BookingId,
        CancelledAt,
        Initiator,
        Reason,
        RefundAmount
    )
    VALUES
    (
        @IrynaCancellationId,
        '2026-10-15T09:00:00',
        N'Client',
        N'Зміна планів поїздки',
        1000.00
    );

    INSERT INTO dbo.CheckIns
    (
        BookingId,
        EmployeeId,
        ActualCheckInAt,
        ActualCheckOutAt,
        CheckInStatus
    )
    VALUES
    (
        @AndriiStayId,
        @YuliiaId,
        '2026-10-01T15:20:00',
        '2026-10-04T11:00:00',
        N'CheckedOut'
    ),
    (
        @MaksymStayId,
        @YuliiaId,
        '2026-10-20T14:10:00',
        '2026-10-23T11:00:00',
        N'CheckedOut'
    ),
    (
        @OlehStayId,
        @SerhiiId,
        '2026-10-22T14:10:00',
        NULL,
        N'CheckedIn'
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;

SELECT N'BookingActions' AS TableName, COUNT(*) AS RecordCount
FROM dbo.BookingActions
UNION ALL
SELECT N'BookingCancellations', COUNT(*)
FROM dbo.BookingCancellations
UNION ALL
SELECT N'CheckIns', COUNT(*)
FROM dbo.CheckIns;

SELECT
    c.FullName AS ClientName,
    ci.ActualCheckInAt,
    ci.ActualCheckOutAt,
    ci.CheckInStatus,
    b.BookingStatus,
    e.FullName AS EmployeeName
FROM dbo.CheckIns AS ci
JOIN dbo.Bookings AS b
    ON b.BookingId = ci.BookingId
JOIN dbo.Clients AS c
    ON c.ClientId = b.ClientId
JOIN dbo.Employees AS e
    ON e.EmployeeId = ci.EmployeeId
ORDER BY ci.ActualCheckInAt;