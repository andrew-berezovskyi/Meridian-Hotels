USE HotelManagement;
GO

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Clients
    (
        FullName,
        LoginName,
        Email,
        PasswordHash,
        PassportNumber,
        Phone
    )
    VALUES
    (
        N'Тестовий Клієнт',
        N'demo_client',
        N'demo-client@example.com',
        N'DEMO_NOT_A_PASSWORD_HASH',
        N'DEMO-CRUD',
        N'+380000009999'
    );

    DECLARE @ClientId int = CONVERT(int, SCOPE_IDENTITY());

    SELECT
        N'After INSERT' AS Stage,
        ClientId,
        FullName,
        LoginName,
        Phone
    FROM dbo.Clients
    WHERE ClientId = @ClientId;

    UPDATE dbo.Clients
    SET Phone = N'+380000008888'
    WHERE ClientId = @ClientId;

    SELECT
        N'After UPDATE' AS Stage,
        ClientId,
        FullName,
        LoginName,
        Phone
    FROM dbo.Clients
    WHERE ClientId = @ClientId;

    DELETE FROM dbo.Clients
    WHERE ClientId = @ClientId;

    SELECT
        N'After DELETE' AS Stage,
        COUNT(*) AS RemainingRecords
    FROM dbo.Clients
    WHERE ClientId = @ClientId;

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;