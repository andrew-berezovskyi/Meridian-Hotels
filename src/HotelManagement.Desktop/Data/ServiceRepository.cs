using HotelManagement.Desktop.Models;
using Microsoft.Data.SqlClient;
using System.Data;

namespace HotelManagement.Desktop.Data;

public sealed class ServiceRepository
{
    public Task<DataSet> GetServicesAsync(
        int? hotelId = null)
    {
        return Task.Run(() =>
        {
            const string sql = """
                SELECT
                    s.ServiceId,
                    s.HotelId,
                    h.HotelName,
                    s.ServiceName,
                    s.CurrentPrice,
                    s.IsAvailable
                FROM dbo.Services AS s
                INNER JOIN dbo.Hotels AS h
                    ON h.HotelId = s.HotelId
                WHERE @HotelId IS NULL OR s.HotelId = @HotelId
                ORDER BY h.HotelName, s.ServiceName;
                """;

            using SqlConnection connection = Database.CreateConnection();
            using SqlCommand command = new(sql, connection);

            command.Parameters.Add(
                "@HotelId", SqlDbType.Int).Value =
                hotelId.HasValue ? (object)hotelId.Value : DBNull.Value;

            using SqlDataAdapter adapter = new(command);

            DataSet dataSet = new();

            try
            {
                adapter.Fill(dataSet, "Services");
                return dataSet;
            }
            catch
            {
                dataSet.Dispose();
                throw;
            }
        });
    }

    public async Task<bool> SaveChangesAsync(
        IReadOnlyList<ServiceChange> changes,
        bool demonstrateRollback = false)
    {
        if (changes.Count == 0)
        {
            throw new InvalidOperationException(
                "Немає змін для збереження.");
        }

        if (changes.Select(x => x.ServiceId).Distinct().Count()
            != changes.Count)
        {
            throw new InvalidOperationException(
                "У пакеті повторюється одна й та сама послуга.");
        }

        if (demonstrateRollback && changes.Count < 2)
        {
            throw new InvalidOperationException(
                "Для перевірки відкату змініть щонайменше дві послуги.");
        }

        foreach (ServiceChange change in changes)
        {
            if (change.NewPrice < 0 ||
                change.NewPrice > 9999999999.99m ||
                decimal.Round(change.NewPrice, 2) != change.NewPrice)
            {
                throw new InvalidOperationException(
                    "Ціна має бути невід’ємною і містити " +
                    "не більше двох знаків після коми.");
            }
        }

        // Однаковий порядок оновлень для всіх пакетів.
        var orderedChanges = changes
            .OrderBy(x => x.ServiceId)
            .ToList();

        using SqlConnection connection = Database.CreateConnection();
        await connection.OpenAsync();

        using SqlTransaction transaction = connection.BeginTransaction();

        try
        {
            for (int index = 0; index < orderedChanges.Count; index++)
            {
                ServiceChange change = orderedChanges[index];

                bool forceError =
                    demonstrateRollback &&
                    index == orderedChanges.Count - 1;

                decimal price = forceError ? -1m : change.NewPrice;

                await UpdateServiceAsync(
                    connection,
                    transaction,
                    change,
                    price);
            }

            if (demonstrateRollback)
            {
                throw new InvalidOperationException(
                    "База дозволила від’ємну ціну. " +
                    "Перевірте CK_Services_Price. " +
                    "Тестові зміни скасовуються.");
            }

            await transaction.CommitAsync();

            return true;
        }
        catch (Exception ex)
        {
            try
            {
                // Сервер міг уже скасувати транзакцію.
                if (transaction.Connection is not null)
                {
                    await transaction.RollbackAsync();
                }
            }
            catch (Exception rollbackException)
            {
                throw new AggregateException(
                    "Не вдалося підтвердити відкат. " +
                    "Перечитайте актуальні дані з бази.",
                    ex,
                    rollbackException);
            }

            if (demonstrateRollback &&
                ex is SqlException sqlException &&
                sqlException.Number == 547 &&
                sqlException.Message.Contains(
                    "CK_Services_Price",
                    StringComparison.OrdinalIgnoreCase))
            {
                return false;
            }

            throw;
        }
    }

    private static async Task UpdateServiceAsync(
        SqlConnection connection,
        SqlTransaction transaction,
        ServiceChange change,
        decimal price)
    {
        const string sql = """
            UPDATE dbo.Services
            SET CurrentPrice = @Price,
                IsAvailable = @IsAvailable
            WHERE ServiceId = @ServiceId
              AND CurrentPrice = @OriginalPrice
              AND IsAvailable = @OriginalIsAvailable;

            SET @AffectedRows = @@ROWCOUNT;
            """;

        using SqlCommand command = new(sql, connection, transaction);

        command.Parameters.Add(
            "@ServiceId", SqlDbType.Int).Value = change.ServiceId;

        AddPriceParameter(command, "@Price", price);

        AddPriceParameter(
            command, "@OriginalPrice", change.OriginalPrice);

        command.Parameters.Add(
            "@IsAvailable", SqlDbType.Bit).Value =
            change.NewIsAvailable;

        command.Parameters.Add(
            "@OriginalIsAvailable", SqlDbType.Bit).Value =
            change.OriginalIsAvailable;

        SqlParameter affectedRows = command.Parameters.Add(
            "@AffectedRows", SqlDbType.Int);

        affectedRows.Direction = ParameterDirection.Output;

        await command.ExecuteNonQueryAsync();

        if (Convert.ToInt32(affectedRows.Value) != 1)
        {
            throw new InvalidOperationException(
                $"Послугу з ID {change.ServiceId} вже змінено " +
                "або видалено. Оновіть дані. " +
                "Зміни всього пакета скасовуються.");
        }
    }

    private static void AddPriceParameter(
        SqlCommand command,
        string name,
        decimal value)
    {
        SqlParameter parameter = command.Parameters.Add(
            name, SqlDbType.Decimal);

        parameter.Precision = 12;
        parameter.Scale = 2;
        parameter.Value = value;
    }
}