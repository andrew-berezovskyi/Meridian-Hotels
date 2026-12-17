USE HotelManagement;
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    IF EXISTS (SELECT 1 FROM dbo.Hotels)
        OR EXISTS (SELECT 1 FROM dbo.RoomTypes)
        OR EXISTS (SELECT 1 FROM dbo.Rooms)
        OR EXISTS (SELECT 1 FROM dbo.Positions)
        OR EXISTS (SELECT 1 FROM dbo.Services)
        THROW 51400, N'Target tables must be empty.', 1;

    INSERT INTO dbo.Hotels
    (
        HotelName,
        Address,
        Phone,
        Email
    )
    VALUES
    (
        N'Дніпровський',
        N'Київ, Навчальна вулиця, 10',
        N'+380000000001',
        N'kyiv@example.com'
    ),
    (
        N'Карпатський',
        N'Львів, Прикладна вулиця, 20',
        N'+380000000002',
        N'lviv@example.com'
    );

    DECLARE @KyivHotelId int;
    DECLARE @LvivHotelId int;

    SELECT @KyivHotelId = HotelId
    FROM dbo.Hotels
    WHERE Email = N'kyiv@example.com';

    SELECT @LvivHotelId = HotelId
    FROM dbo.Hotels
    WHERE Email = N'lviv@example.com';

    INSERT INTO dbo.RoomTypes
    (
        HotelId,
        TypeName,
        Description,
        Capacity,
        BasePrice,
        SleepingPlaces
    )
    VALUES
    (
        @KyivHotelId,
        N'Стандарт',
        N'Двомісний номер',
        2,
        1500.00,
        2
    ),
    (
        @KyivHotelId,
        N'Люкс',
        N'Просторий номер',
        3,
        2800.00,
        3
    ),
    (
        @KyivHotelId,
        N'Сімейний',
        N'Номер для родини',
        4,
        3200.00,
        4
    ),
    (
        @LvivHotelId,
        N'Стандарт',
        N'Двомісний номер',
        2,
        1300.00,
        2
    );

    DECLARE @KyivStandardId int;
    DECLARE @KyivSuiteId int;
    DECLARE @KyivFamilyId int;
    DECLARE @LvivStandardId int;

    SELECT @KyivStandardId = RoomTypeId
    FROM dbo.RoomTypes
    WHERE HotelId = @KyivHotelId
        AND TypeName = N'Стандарт';

    SELECT @KyivSuiteId = RoomTypeId
    FROM dbo.RoomTypes
    WHERE HotelId = @KyivHotelId
        AND TypeName = N'Люкс';

    SELECT @KyivFamilyId = RoomTypeId
    FROM dbo.RoomTypes
    WHERE HotelId = @KyivHotelId
        AND TypeName = N'Сімейний';

    SELECT @LvivStandardId = RoomTypeId
    FROM dbo.RoomTypes
    WHERE HotelId = @LvivHotelId
        AND TypeName = N'Стандарт';

    INSERT INTO dbo.Rooms
    (
        RoomTypeId,
        RoomNumber,
        FloorNumber,
        TechnicalStatus,
        Notes
    )
    VALUES
        (@KyivStandardId, N'101', 1, N'Available', NULL),
        (@KyivStandardId, N'102', 1, N'Available', NULL),
        (@KyivSuiteId, N'201', 2, N'Available', N'Вид на місто'),
        (@KyivSuiteId, N'202', 2, N'Available', NULL),
        (@KyivFamilyId, N'301', 3, N'Available', NULL),
        (@LvivStandardId, N'101', 1, N'Available', NULL),
        (@LvivStandardId, N'102', 1, N'Available', NULL),
        (@LvivStandardId, N'103', 1, N'Available', NULL),
        (@KyivStandardId, N'103', 1, N'Maintenance', N'Ремонт');

    INSERT INTO dbo.Positions
    (
        PositionName,
        Duties,
        BaseSalary
    )
    VALUES
    (
        N'Адміністратор',
        N'Бронювання та заселення',
        20000.00
    ),
    (
        N'Менеджер',
        N'Організація роботи готелю',
        30000.00
    ),
    (
        N'Бухгалтер',
        N'Облік оплат',
        25000.00
    ),
    (
        N'Технік',
        N'Обслуговування обладнання',
        22000.00
    );

    INSERT INTO dbo.Services
    (
        HotelId,
        ServiceName,
        Description,
        CurrentPrice,
        IsAvailable
    )
    VALUES
        (@KyivHotelId, N'Сніданок', N'Одна порція', 250.00, 1),
        (@KyivHotelId, N'Прання', N'Одне замовлення', 180.00, 1),
        (@KyivHotelId, N'Трансфер', N'Одна поїздка', 600.00, 1),
        (@KyivHotelId, N'Сауна', N'Одна година', 500.00, 0),
        (@LvivHotelId, N'Сніданок', N'Одна порція', 220.00, 1),
        (@LvivHotelId, N'Паркування', N'Одна доба', 100.00, 1);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;

SELECT N'Hotels' AS TableName, COUNT(*) AS RecordCount
FROM dbo.Hotels
UNION ALL
SELECT N'RoomTypes', COUNT(*)
FROM dbo.RoomTypes
UNION ALL
SELECT N'Rooms', COUNT(*)
FROM dbo.Rooms
UNION ALL
SELECT N'Positions', COUNT(*)
FROM dbo.Positions
UNION ALL
SELECT N'Services', COUNT(*)
FROM dbo.Services;