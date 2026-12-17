using HotelManagement.Desktop.Models;
using Microsoft.Data.SqlClient;
using System.Data;

namespace HotelManagement.Desktop.Data;

public sealed class RoomRepository
{
    public async Task<List<RoomCatalogItem>> GetCatalogAsync(
        int? hotelId,
        DateTime checkIn,
        DateTime checkOut,
        CancellationToken cancellationToken = default)
    {
        ValidateDates(checkIn, checkOut);

        const string sql = """
            SELECT
                r.RoomId,
                h.HotelId,
                h.HotelName,
                r.RoomNumber,
                rt.TypeName,
                rt.Capacity,
                rt.BasePrice,
                r.TechnicalStatus,
                CAST
                (
                    CASE WHEN EXISTS
                    (
                        SELECT 1
                        FROM dbo.Bookings AS b
                        WHERE b.RoomId = r.RoomId
                          AND b.BookingStatus NOT IN
                              (N'Cancelled', N'NoShow')
                          AND b.CheckInDate < @CheckOut
                          AND b.CheckOutDate > @CheckIn
                    )
                    THEN 1 ELSE 0 END
                    AS bit
                ) AS HasBooking
            FROM dbo.Rooms AS r
            INNER JOIN dbo.RoomTypes AS rt
                ON rt.RoomTypeId = r.RoomTypeId
            INNER JOIN dbo.Hotels AS h
                ON h.HotelId = rt.HotelId
            WHERE @HotelId IS NULL OR h.HotelId = @HotelId
            ORDER BY h.HotelName, r.RoomNumber;
            """;

        using SqlConnection connection = Database.CreateConnection();

        await connection.OpenAsync(cancellationToken);

        using SqlCommand command = new(sql, connection);

        AddHotelParameter(command, hotelId);

        command.Parameters.Add(
            "@CheckIn", SqlDbType.Date).Value = checkIn.Date;

        command.Parameters.Add(
            "@CheckOut", SqlDbType.Date).Value = checkOut.Date;

        using SqlDataReader reader =
            await command.ExecuteReaderAsync(cancellationToken);

        List<RoomCatalogItem> rooms = [];

        while (await reader.ReadAsync(cancellationToken))
        {
            rooms.Add(new RoomCatalogItem
            {
                RoomId = reader.GetInt32(0),
                HotelId = reader.GetInt32(1),
                HotelName = reader.GetString(2),
                RoomNumber = reader.GetString(3),
                TypeName = reader.GetString(4),
                Capacity = reader.GetInt16(5),
                BasePrice = reader.GetDecimal(6),
                TechnicalStatus = reader.GetString(7),
                HasBooking = reader.GetBoolean(8)
            });
        }

        return rooms;
    }

    public async Task<int> GetAvailableCountAsync(
        int? hotelId = null,
        CancellationToken cancellationToken = default)
    {
        const string sql = """
            SELECT COUNT(*)
            FROM dbo.Rooms AS r
            INNER JOIN dbo.RoomTypes AS rt
                ON rt.RoomTypeId = r.RoomTypeId
            WHERE r.TechnicalStatus = N'Available'
              AND (@HotelId IS NULL OR rt.HotelId = @HotelId);
            """;

        using SqlConnection connection = Database.CreateConnection();

        await connection.OpenAsync(cancellationToken);

        using SqlCommand command = new(sql, connection);

        AddHotelParameter(command, hotelId);

        object? result =
            await command.ExecuteScalarAsync(cancellationToken);

        return Convert.ToInt32(result);
    }

    private static void AddHotelParameter(
        SqlCommand command,
        int? hotelId)
    {
        command.Parameters.Add(
            "@HotelId", SqlDbType.Int).Value =
            hotelId.HasValue ? (object)hotelId.Value : DBNull.Value;
    }

    private static void ValidateDates(
        DateTime checkIn,
        DateTime checkOut)
    {
        if (checkOut.Date <= checkIn.Date)
        {
            throw new ArgumentException(
                "Дата виїзду повинна бути пізнішою за дату заїзду.");
        }
    }
}