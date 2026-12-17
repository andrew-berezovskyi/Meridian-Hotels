using System.ComponentModel;

namespace HotelManagement.Desktop.Models;

public sealed class BookingListItem
{
    [DisplayName("Бронювання №")]
    public int BookingId { get; set; }

    [DisplayName("Готель")]
    public string HotelName { get; set; } = "";

    [DisplayName("Номер")]
    public string RoomNumber { get; set; } = "";

    [DisplayName("Клієнт")]
    public string ClientName { get; set; } = "";

    [DisplayName("Заїзд")]
    public DateTime CheckInDate { get; set; }

    [DisplayName("Виїзд")]
    public DateTime CheckOutDate { get; set; }

    [DisplayName("Ночей")]
    public int Nights => (CheckOutDate.Date - CheckInDate.Date).Days;

    [DisplayName("Гостей")]
    public int GuestCount { get; set; }

    [DisplayName("Ціна / ніч, грн")]
    public decimal PricePerNight { get; set; }

    [DisplayName("Проживання, грн")]
    public decimal RoomCost => Nights * PricePerNight;

    [Browsable(false)]
    public string BookingStatus { get; set; } = "";

    [DisplayName("Статус")]
    public string StatusText => BookingStatus switch
    {
        "Created" => "Створено",
        "Confirmed" => "Підтверджено",
        "CheckedIn" => "Гість проживає",
        "Completed" => "Завершено",
        "Cancelled" => "Скасовано",
        "NoShow" => "Незаїзд",
        _ => BookingStatus
    };
}