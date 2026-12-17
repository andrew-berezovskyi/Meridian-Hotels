using Microsoft.Data.SqlClient;
using System.Data;

namespace HotelManagement.Desktop.Data;

public sealed class ServiceTransactionRepository
{
    public async Task<string> ChangePricesAsync(
        int firstServiceId,
        decimal firstPrice,
        int secondServiceId,
        decimal secondPrice,
        bool demonstrateRollback)
    {
        if (firstServiceId == secondServiceId)
        {
            throw new InvalidOperationException(
                "Виберіть дві різні послуги.");
        }

        if (firstPrice < 0 || secondPrice < 0)
        {
            throw new InvalidOperationException(
                "Ціни не можуть бути від’ємними.");
        }

        using SqlConnection connection = Database.CreateConnection();
        await connection.OpenAsync();

        using SqlTransaction transaction = connection.BeginTransaction();

        try
        {
            await UpdatePriceAsync(
                connection,
                transaction,
                firstServiceId,
                firstPrice);

            decimal priceForSecondCommand = demonstrateRollback
                ? -1m
                : secondPrice;

            await UpdatePriceAsync(
                connection,
                transaction,
                secondServiceId,
                priceForSecondCommand);

            if (demonstrateRollback)
            {
                throw new InvalidOperationException(
                    "База дозволила від’ємну ціну. " +
                    "Перевірте обмеження CHECK для Services. " +
                    "Тестові зміни буде скасовано.");
            }

            await transaction.CommitAsync();

            return "COMMIT: обидві ціни успішно збережено.";
        }
        catch (Exception ex)
        {
            try
            {
                if (transaction.Connection is not null)
                {
                    await transaction.RollbackAsync();
                }
            }
            catch (Exception rollbackException)
            {
                throw new AggregateException(
                    "Сталася помилка виконання та не вдалося " +
                    "підтвердити відкат. Оновіть дані з бази.",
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
                return "ROLLBACK: SQL Server відхилив другу зміну " +
                       "через обмеження CHECK. " +
                       "Першу зміну також скасовано.";
            }

            throw;
        }
    }

    private static async Task UpdatePriceAsync(
        SqlConnection connection,
        SqlTransaction transaction,
        int serviceId,
        decimal price)
    {
        const string sql = """
            UPDATE dbo.Services
            SET CurrentPrice = @Price
            WHERE ServiceId = @ServiceId;

            SET @AffectedRows = @@ROWCOUNT;
            """;

        using SqlCommand command = new(sql, connection, transaction);

        command.Parameters.Add(
            "@ServiceId", SqlDbType.Int).Value = serviceId;

        SqlParameter priceParameter = command.Parameters.Add(
            "@Price", SqlDbType.Decimal);

        priceParameter.Precision = 12;
        priceParameter.Scale = 2;
        priceParameter.Value = price;

        SqlParameter affectedRows = command.Parameters.Add(
            "@AffectedRows", SqlDbType.Int);

        affectedRows.Direction = ParameterDirection.Output;

        await command.ExecuteNonQueryAsync();

        if (Convert.ToInt32(affectedRows.Value) != 1)
        {
            throw new InvalidOperationException(
                $"Послугу з ID {serviceId} не знайдено.");
        }
    }
}