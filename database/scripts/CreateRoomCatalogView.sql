USE HotelManagement;
GO

CREATE OR ALTER VIEW dbo.vw_RoomCatalog
AS
SELECT
    r.RoomId,
    h.HotelName,
    r.RoomNumber,
    rt.TypeName,
    rt.Capacity,
    rt.BasePrice,
    r.TechnicalStatus
FROM dbo.Rooms AS r
INNER JOIN dbo.RoomTypes AS rt
    ON rt.RoomTypeId = r.RoomTypeId
INNER JOIN dbo.Hotels AS h
    ON h.HotelId = rt.HotelId;
GO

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