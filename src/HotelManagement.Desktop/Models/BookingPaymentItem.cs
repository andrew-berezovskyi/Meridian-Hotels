using System.ComponentModel;

namespace HotelManagement.Desktop.Models;

public sealed class BookingPaymentItem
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

    [DisplayName("Успішних платежів")]
    public int PaymentCount { get; set; }

    [DisplayName("Сплачено, грн")]
    public decimal TotalPaid { get; set; }
}
