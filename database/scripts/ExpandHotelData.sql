USE HotelManagement;
GO

SET XACT_ABORT ON;
SET NOCOUNT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @KyivHotelId int;
    DECLARE @LvivHotelId int;

    IF
    (
        SELECT COUNT(*)
        FROM dbo.Hotels
        WHERE Email = N'kyiv@example.com'
    ) <> 1
        THROW 51501, N'Kyiv hotel was not uniquely identified.', 1;

    IF
    (
        SELECT COUNT(*)
        FROM dbo.Hotels
        WHERE Email = N'lviv@example.com'
    ) <> 1
        THROW 51502, N'Lviv hotel was not uniquely identified.', 1;

    SELECT @KyivHotelId = HotelId
    FROM dbo.Hotels
    WHERE Email = N'kyiv@example.com';

    SELECT @LvivHotelId = HotelId
    FROM dbo.Hotels
    WHERE Email = N'lviv@example.com';

    -- Оновлення назв зі збереженням ідентифікаторів.
    UPDATE dbo.Hotels
    SET HotelName = N'Meridian Kyiv'
    WHERE HotelId = @KyivHotelId;

    UPDATE dbo.Hotels
    SET HotelName = N'Meridian Lviv'
    WHERE HotelId = @LvivHotelId;

    DECLARE @RequiredTypes TABLE
    (
        HotelId int NOT NULL,
        TypeName nvarchar(80) NOT NULL,
        Description nvarchar(1000) NOT NULL,
        Capacity smallint NOT NULL,
        BasePrice decimal(12, 2) NOT NULL,
        SleepingPlaces smallint NOT NULL
    );

    INSERT INTO @RequiredTypes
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
            N'Двомісний номер для комфортного відпочинку.',
            2, 1500.00, 2
        ),
        (
            @KyivHotelId,
            N'Люкс',
            N'Просторий номер підвищеного комфорту.',
            3, 2800.00, 3
        ),
        (
            @KyivHotelId,
            N'Сімейний',
            N'Номер для проживання родини.',
            4, 3200.00, 4
        ),
        (
            @LvivHotelId,
            N'Стандарт',
            N'Двомісний номер для комфортного відпочинку.',
            2, 1300.00, 2
        ),
        (
            @LvivHotelId,
            N'Люкс',
            N'Просторий номер підвищеного комфорту.',
            3, 2600.00, 3
        ),
        (
            @LvivHotelId,
            N'Сімейний',
            N'Номер для проживання родини.',
            4, 3000.00, 4
        );

    -- Додавання лише відсутніх типів номерів.
    INSERT INTO dbo.RoomTypes
    (
        HotelId,
        TypeName,
        Description,
        Capacity,
        BasePrice,
        SleepingPlaces
    )
    SELECT
        required.HotelId,
        required.TypeName,
        required.Description,
        required.Capacity,
        required.BasePrice,
        required.SleepingPlaces
    FROM @RequiredTypes AS required
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dbo.RoomTypes AS existing
        WHERE existing.HotelId = required.HotelId
          AND existing.TypeName = required.TypeName
    );

    DECLARE @RoomPlan TABLE
    (
        RoomNumber nvarchar(15) NOT NULL PRIMARY KEY,
        TypeName nvarchar(80) NOT NULL,
        FloorNumber smallint NOT NULL
    );

    INSERT INTO @RoomPlan
        (RoomNumber, TypeName, FloorNumber)
    VALUES
        (N'101', N'Стандарт', 1),
        (N'102', N'Стандарт', 1),
        (N'103', N'Стандарт', 1),
        (N'104', N'Стандарт', 1),
        (N'105', N'Стандарт', 1),
        (N'201', N'Люкс', 2),
        (N'202', N'Люкс', 2),
        (N'203', N'Люкс', 2),
        (N'301', N'Сімейний', 3),
        (N'302', N'Сімейний', 3);

    -- Додавання лише відсутніх номерів.
    INSERT INTO dbo.Rooms
    (
        RoomTypeId,
        RoomNumber,
        FloorNumber,
        TechnicalStatus,
        Notes
    )
    SELECT
        rt.RoomTypeId,
        rp.RoomNumber,
        rp.FloorNumber,
        N'Available',
        N'Номер додано під час розширення навчальної бази.'
    FROM dbo.RoomTypes AS rt
    INNER JOIN @RoomPlan AS rp
        ON rp.TypeName = rt.TypeName
    WHERE rt.HotelId IN (@KyivHotelId, @LvivHotelId)
      AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.Rooms AS existingRoom
          INNER JOIN dbo.RoomTypes AS existingType
              ON existingType.RoomTypeId = existingRoom.RoomTypeId
          WHERE existingType.HotelId = rt.HotelId
            AND existingRoom.RoomNumber = rp.RoomNumber
      );

    -- У кожному з двох готелів має бути рівно 10 номерів.
    IF EXISTS
    (
        SELECT h.HotelId
        FROM dbo.Hotels AS h
        LEFT JOIN dbo.RoomTypes AS rt
            ON rt.HotelId = h.HotelId
        LEFT JOIN dbo.Rooms AS r
            ON r.RoomTypeId = rt.RoomTypeId
        WHERE h.HotelId IN (@KyivHotelId, @LvivHotelId)
        GROUP BY h.HotelId
        HAVING COUNT(r.RoomId) <> 10
    )
        THROW 51503, N'Expected exactly 10 rooms in each hotel.', 1;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;

SELECT
    h.HotelId,
    h.HotelName,
    COUNT(r.RoomId) AS TotalRooms,
    SUM
    (
        CASE
            WHEN r.TechnicalStatus = N'Available' THEN 1
            ELSE 0
        END
    ) AS TechnicallyAvailableRooms
FROM dbo.Hotels AS h
LEFT JOIN dbo.RoomTypes AS rt
    ON rt.HotelId = h.HotelId
LEFT JOIN dbo.Rooms AS r
    ON r.RoomTypeId = rt.RoomTypeId
WHERE h.Email IN
(
    N'kyiv@example.com',
    N'lviv@example.com'
)
GROUP BY h.HotelId, h.HotelName
ORDER BY h.HotelName;

SELECT
    RoomId,
    HotelName,
    RoomNumber,
    TypeName,
    Capacity,
    BasePrice,
    TechnicalStatus
FROM dbo.vw_RoomCatalog
ORDER BY HotelName, RoomNumber;
GO