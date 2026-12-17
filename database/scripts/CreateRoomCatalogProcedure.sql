USE HotelManagement;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetRoomCatalog
    @OnlyAvailable bit = 1
AS
BEGIN
    SET NOCOUNT ON;

    IF @OnlyAvailable = 1
    BEGIN
        SELECT HotelName, RoomNumber, TypeName, BasePrice, TechnicalStatus
        FROM dbo.vw_RoomCatalog
        WHERE TechnicalStatus = N'Available'
        ORDER BY HotelName, RoomNumber;
    END 
    ELSE
    BEGIN
        SELECT HotelName, RoomNumber, TypeName, BasePrice, TechnicalStatus
        FROM dbo.vw_RoomCatalog
        ORDER BY HotelName, RoomNumber;
    END;
END;
GO

-- Виклик без параметра: використовується значення 1.
EXEC dbo.usp_GetRoomCatalog;

-- Виклик із параметром 0: показуємо всі номери.
EXEC dbo.usp_GetRoomCatalog @OnlyAvailable = 0;