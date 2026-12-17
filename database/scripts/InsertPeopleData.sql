USE HotelManagement;
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    IF EXISTS (SELECT 1 FROM dbo.Clients)
        OR EXISTS (SELECT 1 FROM dbo.Employees)
        THROW 51401, N'Target tables must be empty.', 1;

    DECLARE @KyivHotelId int =
    (
        SELECT HotelId
        FROM dbo.Hotels
        WHERE Email = N'kyiv@example.com'
    );

    DECLARE @LvivHotelId int =
    (
        SELECT HotelId
        FROM dbo.Hotels
        WHERE Email = N'lviv@example.com'
    );

    DECLARE @AdministratorId int =
    (
        SELECT PositionId
        FROM dbo.Positions
        WHERE PositionName = N'Адміністратор'
    );

    DECLARE @ManagerId int =
    (
        SELECT PositionId
        FROM dbo.Positions
        WHERE PositionName = N'Менеджер'
    );

    DECLARE @AccountantId int =
    (
        SELECT PositionId
        FROM dbo.Positions
        WHERE PositionName = N'Бухгалтер'
    );

    IF @KyivHotelId IS NULL
        OR @LvivHotelId IS NULL
        OR @AdministratorId IS NULL
        OR @ManagerId IS NULL
        OR @AccountantId IS NULL
        THROW 51402, N'Hotel or position is missing.', 1;

    INSERT INTO dbo.Clients
    (
        FullName,
        LoginName,
        Email,
        PasswordHash,
        PassportNumber,
        Phone,
        RegisteredAt
    )
    VALUES
    (
        N'Коваленко Андрій',
        N'kovalenko',
        N'andrii@example.com',
        N'DEMO_NOT_A_PASSWORD_HASH',
        N'DEMO-P001',
        N'+380000001001',
        '2026-09-01T09:00:00'
    ),
    (
        N'Мельник Олена',
        N'melnyk',
        N'olena@example.com',
        N'DEMO_NOT_A_PASSWORD_HASH',
        N'DEMO-P002',
        N'+380000001002',
        '2026-09-02T10:00:00'
    ),
    (
        N'Бондар Максим',
        N'bondar',
        N'maksym@example.com',
        N'DEMO_NOT_A_PASSWORD_HASH',
        N'DEMO-P003',
        N'+380000001003',
        '2026-09-03T11:00:00'
    ),
    (
        N'Шевченко Ірина',
        N'shevchenko',
        N'iryna@example.com',
        N'DEMO_NOT_A_PASSWORD_HASH',
        N'DEMO-P004',
        N'+380000001004',
        '2026-09-04T12:00:00'
    ),
    (
        N'Ткаченко Олег',
        N'tkachenko',
        N'oleh@example.com',
        N'DEMO_NOT_A_PASSWORD_HASH',
        N'DEMO-P005',
        N'+380000001005',
        '2026-09-05T13:00:00'
    ),
    (
        N'Кравченко Марія',
        N'kravchenko',
        N'mariia@example.com',
        N'DEMO_NOT_A_PASSWORD_HASH',
        N'DEMO-P006',
        N'+380000001006',
        '2026-09-06T14:00:00'
    ),
    (
        N'Савчук Дмитро',
        N'savchuk',
        N'dmytro@example.com',
        N'DEMO_NOT_A_PASSWORD_HASH',
        N'DEMO-P007',
        N'+380000001007',
        '2026-09-07T15:00:00'
    ),
    (
        N'Романюк Анна',
        N'romaniuk',
        N'anna@example.com',
        N'DEMO_NOT_A_PASSWORD_HASH',
        N'DEMO-P008',
        N'+380000001008',
        '2026-09-08T16:00:00'
    );

    INSERT INTO dbo.Employees
    (
        HotelId,
        PositionId,
        FullName,
        Phone,
        Email,
        HiredOn,
        ActualSalary
    )
    VALUES
    (
        @KyivHotelId,
        @AdministratorId,
        N'Петренко Юлія',
        N'+380000002001',
        N'employee1@example.com',
        '20250110',
        22000.00
    ),
    (
        @KyivHotelId,
        @AdministratorId,
        N'Лисенко Сергій',
        N'+380000002002',
        N'employee2@example.com',
        '20250315',
        21000.00
    ),
    (
        @KyivHotelId,
        @ManagerId,
        N'Гончар Наталія',
        N'+380000002003',
        N'employee3@example.com',
        '20240110',
        35000.00
    ),
    (
        @LvivHotelId,
        @AdministratorId,
        N'Павленко Ігор',
        N'+380000002004',
        N'employee4@example.com',
        '20250201',
        20500.00
    ),
    (
        @LvivHotelId,
        @AccountantId,
        N'Мороз Оксана',
        N'+380000002005',
        N'employee5@example.com',
        '20250401',
        26000.00
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;

SELECT
    ClientId,
    FullName,
    LoginName,
    Email,
    ClientStatus
FROM dbo.Clients
ORDER BY ClientId;

SELECT
    e.EmployeeId,
    e.FullName,
    h.HotelName,
    p.PositionName,
    e.ActualSalary
FROM dbo.Employees AS e
JOIN dbo.Hotels AS h
    ON h.HotelId = e.HotelId
JOIN dbo.Positions AS p
    ON p.PositionId = e.PositionId
ORDER BY e.EmployeeId;