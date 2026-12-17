using HotelManagement.Desktop.Models;
using Microsoft.Data.SqlClient;
using System.Data;

namespace HotelManagement.Desktop.Data;

public sealed class BookingRepository
{
    public async Task<List<BookingListItem>> GetBookingsAsync(
        int? hotelId,
        string? status,
        CancellationToken cancellationToken = default)
    {
        const string sql = """
            SELECT
                b.BookingId,
                h.HotelName,
                r.RoomNumber,
                c.FullName,
                b.CheckInDate,
                b.CheckOutDate,
                b.GuestCount,
                b.PricePerNight,
                b.BookingStatus
            FROM dbo.Bookings AS b
            INNER JOIN dbo.Clients AS c
                ON c.ClientId = b.ClientId
            INNER JOIN dbo.Rooms AS r
                ON r.RoomId = b.RoomId
            INNER JOIN dbo.RoomTypes AS rt
                ON rt.RoomTypeId = r.RoomTypeId
            INNER JOIN dbo.Hotels AS h
                ON h.HotelId = rt.HotelId
            WHERE (@HotelId IS NULL OR h.HotelId = @HotelId)
              AND (@Status IS NULL OR b.BookingStatus = @Status)
            ORDER BY b.CheckInDate DESC, b.BookingId DESC;
            """;

        using SqlConnection connection = Database.CreateConnection();
        await connection.OpenAsync(cancellationToken);

        using SqlCommand command = new(sql, connection);

        command.Parameters.Add(
            "@HotelId", SqlDbType.Int).Value =
            hotelId.HasValue ? (object)hotelId.Value : DBNull.Value;

        command.Parameters.Add(
            "@Status", SqlDbType.NVarChar, 20).Value =
            (object?)status ?? DBNull.Value;

        using SqlDataReader reader =
            await command.ExecuteReaderAsync(cancellationToken);

        List<BookingListItem> bookings = [];

        while (await reader.ReadAsync(cancellationToken))
        {
            bookings.Add(new BookingListItem
            {
                BookingId = reader.GetInt32(0),
                HotelName = reader.GetString(1),
                RoomNumber = reader.GetString(2),
                ClientName = reader.GetString(3),
                CheckInDate = reader.GetDateTime(4),
                CheckOutDate = reader.GetDateTime(5),
                GuestCount = reader.GetInt16(6),
                PricePerNight = reader.GetDecimal(7),
                BookingStatus = reader.GetString(8)
            });
        }

        return bookings;
    }
}