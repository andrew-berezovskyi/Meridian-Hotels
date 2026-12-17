using HotelManagement.Desktop.Models;
using Microsoft.Data.SqlClient;

namespace HotelManagement.Desktop.Data;

public sealed class HotelRepository
{
    public async Task<List<HotelOption>> GetHotelsAsync(
        CancellationToken cancellationToken = default)
    {
        const string sql = """
            SELECT HotelId, HotelName
            FROM dbo.Hotels
            ORDER BY HotelName;
            """;

        using SqlConnection connection = Database.CreateConnection();

        await connection.OpenAsync(cancellationToken);

        using SqlCommand command = new(sql, connection);

        using SqlDataReader reader =
            await command.ExecuteReaderAsync(cancellationToken);

        List<HotelOption> hotels =
        [
            new HotelOption
            {
                HotelId = null,
                HotelName = "Усі готелі"
            }
        ];

        while (await reader.ReadAsync(cancellationToken))
        {
            hotels.Add(new HotelOption
            {
                HotelId = reader.GetInt32(0),
                HotelName = reader.GetString(1)
            });
        }

        return hotels;
    }
}
