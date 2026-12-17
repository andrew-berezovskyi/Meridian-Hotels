using HotelManagement.Desktop.Models;
using Microsoft.Data.SqlClient;
using System.Data;
using System.Data.SqlTypes;

namespace HotelManagement.Desktop.Data;

public sealed class PaymentRepository
{
    public async Task<List<BookingPaymentItem>> GetBookingsAsync(
        int? hotelId = null,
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
                paymentSummary.PaymentCount,
                paymentSummary.TotalPaid
            FROM dbo.Bookings AS b
            INNER JOIN dbo.Clients AS c
                ON c.ClientId = b.ClientId
            INNER JOIN dbo.Rooms AS r
                ON r.RoomId = b.RoomId
            INNER JOIN dbo.RoomTypes AS rt
                ON rt.RoomTypeId = r.RoomTypeId
            INNER JOIN dbo.Hotels AS h
                ON h.HotelId = rt.HotelId
            OUTER APPLY
            (
                SELECT
                    COUNT(*) AS PaymentCount,
                    COALESCE(SUM(p.Amount), 0) AS TotalPaid
                FROM dbo.Payments AS p
                WHERE p.BookingId = b.BookingId
                  AND p.PaymentStatus = N'Succeeded'
            ) AS paymentSummary
            WHERE @HotelId IS NULL OR h.HotelId = @HotelId
            ORDER BY b.CheckInDate DESC, b.BookingId DESC;
            """;

        using SqlConnection connection = Database.CreateConnection();
        await connection.OpenAsync(cancellationToken);

        using SqlCommand command = new(sql, connection);

        command.Parameters.Add(
            "@HotelId", SqlDbType.Int).Value =
            hotelId.HasValue ? (object)hotelId.Value : DBNull.Value;

        using SqlDataReader reader =
             command.ExecuteReader();

        List<BookingPaymentItem> bookings = [];

        while (await reader.ReadAsync(cancellationToken))
        {
            bookings.Add(new BookingPaymentItem
            {
                BookingId = reader.GetInt32(0),
                HotelName = reader.GetString(1),
                RoomNumber = reader.GetString(2),
                ClientName = reader.GetString(3),
                CheckInDate = reader.GetDateTime(4),
                CheckOutDate = reader.GetDateTime(5),
                PaymentCount = reader.GetInt32(6),
                TotalPaid = reader.GetSqlDecimal(7).Value
            });
        }

        return bookings;
    }

    public async Task<PaymentSummary> GetSummaryAsync(
        int bookingId,
        CancellationToken cancellationToken = default)
    {
        using SqlConnection connection = Database.CreateConnection();
        await connection.OpenAsync(cancellationToken);

        const string existsSql = """
            SELECT COUNT(*)
            FROM dbo.Bookings
            WHERE BookingId = @BookingId;
            """;

        using (SqlCommand existsCommand = new(existsSql, connection))
        {
            existsCommand.Parameters.Add(
                "@BookingId", SqlDbType.Int).Value = bookingId;

            int count = Convert.ToInt32(
                await existsCommand.ExecuteScalarAsync(cancellationToken));

            if (count == 0)
            {
                throw new InvalidOperationException(
                    "Бронювання більше не існує. Оновіть таблицю.");
            }
        }

        using SqlCommand command = new(
            "dbo.usp_GetBookingPaymentSummary",
            connection);

        command.CommandType = CommandType.StoredProcedure;

        command.Parameters.Add(
            "@BookingId", SqlDbType.Int).Value = bookingId;

        SqlParameter countParameter = command.Parameters.Add(
            "@PaymentCount", SqlDbType.Int);

        countParameter.Direction = ParameterDirection.Output;

        SqlParameter totalParameter = command.Parameters.Add(
            "@TotalPaid", SqlDbType.Decimal);

        totalParameter.Precision = 38;
        totalParameter.Scale = 2;
        totalParameter.Direction = ParameterDirection.Output;

        await command.ExecuteNonQueryAsync(cancellationToken);

        SqlDecimal sqlTotal = (SqlDecimal)totalParameter.SqlValue;

        return new PaymentSummary
        {
            PaymentCount = Convert.ToInt32(countParameter.Value),
            TotalPaid = sqlTotal.Value
        };
    }
}