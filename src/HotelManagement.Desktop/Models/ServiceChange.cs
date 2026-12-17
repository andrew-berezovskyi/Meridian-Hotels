namespace HotelManagement.Desktop.Models;

public sealed record ServiceChange(
    int ServiceId,
    decimal OriginalPrice,
    bool OriginalIsAvailable,
    decimal NewPrice,
    bool NewIsAvailable);