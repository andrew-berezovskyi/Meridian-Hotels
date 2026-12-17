using System.ComponentModel;

namespace HotelManagement.Desktop.Models;

public sealed class RoomCatalogItem
{
    [Browsable(false)]
    public int RoomId { get; set; }

    [Browsable(false)]
    public int HotelId { get; set; }

    [DisplayName("Готель")]
    public string HotelName { get; set; } = "";

    [DisplayName("Номер")]
    public string RoomNumber { get; set; } = "";

    [DisplayName("Тип номера")]
    public string TypeName { get; set; } = "";

    [DisplayName("Гостей")]
    public int Capacity { get; set; }

    [DisplayName("Базова ціна / ніч, грн")]
    public decimal BasePrice { get; set; }

    [Browsable(false)]
    public string TechnicalStatus { get; set; } = "";

    [Browsable(false)]
    public bool HasBooking { get; set; }

    [Browsable(false)]
    public bool IsAvailable =>
        TechnicalStatus == "Available" && !HasBooking;

    [DisplayName("Технічний стан")]
    public string TechnicalStatusText => TechnicalStatus switch
    {
        "Available" => "Готовий",
        "Maintenance" => "Обслуговування",
        "OutOfService" => "Не експлуатується",
        _ => TechnicalStatus
    };

    [DisplayName("На вибрані дати")]
    public string AvailabilityText
    {
        get
        {
            if (TechnicalStatus != "Available")
            {
                return "Недоступний";
            }

            return HasBooking ? "Заброньований" : "Вільний";
        }
    }
}