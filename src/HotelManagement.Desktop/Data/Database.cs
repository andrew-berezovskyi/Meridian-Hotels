using Microsoft.Data.SqlClient;
using System.Text.Json;

namespace HotelManagement.Desktop.Data;

public static class Database
{
    public static SqlConnection CreateConnection()
    {
        string path = Path.Combine(
            AppContext.BaseDirectory,
            "database.json");

        string localPath = Path.Combine(
            AppContext.BaseDirectory,
            "database.local.json");

        if (File.Exists(localPath))
        {
            path = localPath;
        }

        string json = File.ReadAllText(path);

        using JsonDocument document = JsonDocument.Parse(json);

        string? connectionString = document.RootElement
            .GetProperty("ConnectionString")
            .GetString();

        if (string.IsNullOrWhiteSpace(connectionString))
        {
            throw new InvalidOperationException(
                "У файлі database.json не задано рядок підключення.");
        }

        return new SqlConnection(connectionString);
    }

    public static async Task TestConnectionAsync()
    {
        using SqlConnection connection = CreateConnection();

        await connection.OpenAsync();
    }
}
