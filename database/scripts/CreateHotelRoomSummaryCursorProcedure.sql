USE HotelManagement;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetHotelRoomSummaryWithCursor
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @HotelId int;
    DECLARE @HotelName nvarchar(100);

    DECLARE @RoomSummary TABLE
    (
        HotelId int,
        HotelName nvarchar(100),
        TotalRooms int,
        AvailableRooms int
    );

    DECLARE HotelCursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT HotelId, HotelName
        FROM dbo.Hotels;

    OPEN HotelCursor;

    FETCH NEXT FROM HotelCursor INTO @HotelId, @HotelName;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        INSERT INTO @RoomSummary
            (HotelId, HotelName, TotalRooms, AvailableRooms)
        SELECT
            @HotelId,
            @HotelName,
            COUNT(*),
            COUNT(CASE WHEN r.TechnicalStatus = N'Available' THEN 1 END)
        FROM dbo.Rooms AS r
        INNER JOIN dbo.RoomTypes AS rt
            ON rt.RoomTypeId = r.RoomTypeId
        WHERE rt.HotelId = @HotelId;

        FETCH NEXT FROM HotelCursor INTO @HotelId, @HotelName;
    END;

    CLOSE HotelCursor;
    DEALLOCATE HotelCursor;

    SELECT HotelName, TotalRooms, AvailableRooms
    FROM @RoomSummary
    ORDER BY HotelName, HotelId;
END;
GO

EXEC dbo.usp_GetHotelRoomSummaryWithCursor;