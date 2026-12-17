USE HotelManagement;
GO

CREATE OR ALTER VIEW dbo.vw_ActiveServices
AS
SELECT ServiceId, ServiceName, IsAvailable
FROM dbo.Services
WHERE IsAvailable = 1;
GO

CREATE OR ALTER TRIGGER dbo.TR_ActiveServices_Deactivate
ON dbo.vw_ActiveServices
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE s
    SET IsAvailable = 0
    FROM dbo.Services AS s
    INNER JOIN deleted AS d
        ON d.ServiceId = s.ServiceId;
END;
GO

SELECT N'До DELETE' AS TestStage, ServiceId, ServiceName, IsAvailable
FROM dbo.Services
WHERE ServiceId = 1;

BEGIN TRY
    BEGIN TRANSACTION;

    DELETE FROM dbo.vw_ActiveServices
    WHERE ServiceId = 1;

    SELECT N'Після DELETE' AS TestStage, ServiceId, ServiceName, IsAvailable
    FROM dbo.Services
    WHERE ServiceId = 1;

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;

SELECT N'Після ROLLBACK' AS TestStage, ServiceId, ServiceName, IsAvailable
FROM dbo.Services
WHERE ServiceId = 1;