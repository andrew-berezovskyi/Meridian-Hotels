using HotelManagement.Desktop.Data;
using HotelManagement.Desktop.Models;

namespace HotelManagement.Desktop.UI;

public sealed class PaymentsControl : UserControl
{
    private readonly PaymentRepository paymentRepository = new();
    private readonly HotelRepository hotelRepository = new();

    private List<BookingPaymentItem> bookings = [];

    private bool filtersInitialized;
    private bool suppressEvents;
    private bool bindingTable;

    private CancellationTokenSource? listCancellation;
    private CancellationTokenSource? summaryCancellation;

    private readonly ComboBox hotelInput = new()
    {
        DropDownStyle = ComboBoxStyle.DropDownList,
        DisplayMember = nameof(HotelOption.HotelName),
        Width = 230
    };

    private readonly TextBox searchInput = new()
    {
        PlaceholderText = "Клієнт, номер або № бронювання",
        Width = 290
    };

    private readonly Button refreshButton = new()
    {
        Text = "Оновити"
    };

    private readonly Label totalsLabel = new()
    {
        AutoSize = true,
        Dock = DockStyle.Fill,
        Padding = new Padding(0, 12, 0, 12)
    };

    private readonly Label selectedBookingLabel = new()
    {
        Text = "Виберіть бронювання в таблиці",
        AutoSize = true,
        Font = new Font("Segoe UI", 11, FontStyle.Bold),
        Margin = new Padding(0, 0, 0, 8)
    };

    private readonly Label selectedPaymentLabel = new()
    {
        Text = "Сплачено: —",
        AutoSize = true,
        Font = new Font("Segoe UI", 18, FontStyle.Bold),
        ForeColor = AppTheme.Accent,
        Margin = new Padding(0, 0, 0, 8)
    };

    private readonly Label selectedCountLabel = new()
    {
        Text = "Успішних платежів: —",
        AutoSize = true
    };

    private readonly DataGridView paymentsGrid = new()
    {
        Dock = DockStyle.Fill,
        ReadOnly = true,
        AutoGenerateColumns = true,
        AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
        AllowUserToAddRows = false,
        AllowUserToDeleteRows = false,
        AllowUserToResizeRows = false,
        RowHeadersVisible = false,
        SelectionMode = DataGridViewSelectionMode.FullRowSelect,
        MultiSelect = false,
        ColumnHeadersHeight = 58
    };

    public PaymentsControl()
    {
        Dock = DockStyle.Fill;
        Padding = new Padding(20);
        BackColor = AppTheme.Surface;

        TableLayoutPanel layout = new()
        {
            Dock = DockStyle.Fill,
            ColumnCount = 1,
            RowCount = 5,
            Margin = Padding.Empty
        };

        layout.ColumnStyles.Add(
            new ColumnStyle(SizeType.Percent, 100));

        layout.RowStyles.Add(new RowStyle(SizeType.AutoSize));
        layout.RowStyles.Add(new RowStyle(SizeType.AutoSize));
        layout.RowStyles.Add(new RowStyle(SizeType.Percent, 100));
        layout.RowStyles.Add(new RowStyle(SizeType.AutoSize));
        layout.RowStyles.Add(new RowStyle(SizeType.AutoSize));

        FlowLayoutPanel filters = new()
        {
            Dock = DockStyle.Fill,
            AutoSize = true,
            WrapContents = true,
            Margin = Padding.Empty
        };

        filters.Controls.Add(CreateFilter("Готель", hotelInput));
        filters.Controls.Add(CreateFilter("Пошук", searchInput));

        refreshButton.Margin = new Padding(0, 24, 0, 0);
        filters.Controls.Add(refreshButton);

        FlowLayoutPanel selectedPanel = new()
        {
            Dock = DockStyle.Fill,
            AutoSize = true,
            FlowDirection = FlowDirection.TopDown,
            WrapContents = false,
            Padding = new Padding(14),
            Margin = new Padding(0, 16, 0, 0),
            BackColor = AppTheme.Background
        };

        selectedPanel.Controls.Add(selectedBookingLabel);
        selectedPanel.Controls.Add(selectedPaymentLabel);
        selectedPanel.Controls.Add(selectedCountLabel);

        Label explanation = new()
        {
            AutoSize = true,
            Dock = DockStyle.Fill,
            ForeColor = AppTheme.MutedText,
            Padding = new Padding(0, 12, 0, 0),
            Text = "Кожен рядок — окреме бронювання. Враховано лише " +
                   "успішні платежі; повернення коштів не віднімаються. " +
                   "Підсумок вибраного бронювання оновлюється автоматично."
        };

        layout.Controls.Add(filters, 0, 0);
        layout.Controls.Add(totalsLabel, 0, 1);
        layout.Controls.Add(paymentsGrid, 0, 2);
        layout.Controls.Add(selectedPanel, 0, 3);
        layout.Controls.Add(explanation, 0, 4);

        Controls.Add(layout);
        AppTheme.ApplyToContent(this);

        refreshButton.Click += async (_, _) =>
            await LoadBookingsAsync();

        hotelInput.SelectedIndexChanged += async (_, _) =>
        {
            if (filtersInitialized && !suppressEvents)
            {
                await LoadBookingsAsync();
            }
        };

        searchInput.TextChanged += async (_, _) =>
        {
            if (listCancellation is null)
            {
                await ApplySearchAsync();
            }
        };

        paymentsGrid.SelectionChanged += async (_, _) =>
        {
            if (!bindingTable)
            {
                await LoadSelectedSummaryAsync();
            }   
        };

        paymentsGrid.DataBindingComplete += (_, _) => FormatGrid();
    }

    private static Control CreateFilter(string title, Control input)
    {
        FlowLayoutPanel panel = new()
        {
            AutoSize = true,
            FlowDirection = FlowDirection.TopDown,
            WrapContents = false,
            Margin = new Padding(0, 0, 16, 0)
        };

        panel.Controls.Add(new Label
        {
            Text = title,
            AutoSize = true,
            ForeColor = AppTheme.MutedText,
            Margin = new Padding(0, 0, 0, 6)
        });

        input.Margin = Padding.Empty;
        panel.Controls.Add(input);

        return panel;
    }

    public async Task LoadBookingsAsync()
    {
        listCancellation?.Cancel();
        summaryCancellation?.Cancel();

        CancellationTokenSource cancellation = new();
        listCancellation = cancellation;

        CancellationToken token = cancellation.Token;

        refreshButton.Enabled = false;
        paymentsGrid.Enabled = false;

        ClearSelectedSummary();
        totalsLabel.ForeColor = AppTheme.MutedText;
        totalsLabel.Text = "Завантаження оплат…";

        try
        {
            if (!filtersInitialized)
            {
                var hotels =
                    await hotelRepository.GetHotelsAsync(token);

                token.ThrowIfCancellationRequested();

                suppressEvents = true;

                try
                {
                    hotelInput.DataSource = hotels;
                    filtersInitialized = true;
                }
                finally
                {
                    suppressEvents = false;
                }
            }

            int? hotelId =
                (hotelInput.SelectedItem as HotelOption)?.HotelId;

            var result = await paymentRepository.GetBookingsAsync(
                hotelId, token);

            token.ThrowIfCancellationRequested();

            bookings = result;

            await ApplySearchAsync();
        }
        catch (OperationCanceledException) when (token.IsCancellationRequested)
        {
            // Новий фільтр скасував попереднє завантаження.
        }
        catch (Exception ex)
        {
            if (!token.IsCancellationRequested)
            {
                bookings = [];

                bindingTable = true;

                try
                {
                    paymentsGrid.DataSource = null;
                }
                finally
                {
                    bindingTable = false;
                }

                ClearSelectedSummary();
                totalsLabel.ForeColor = Color.Firebrick;
                totalsLabel.Text = "Не вдалося завантажити оплати.";

                ShowError(ex);
            }
        }
        finally
        {
            if (ReferenceEquals(listCancellation, cancellation))
            {
                listCancellation = null;
                refreshButton.Enabled = true;
                paymentsGrid.Enabled = true;
            }

            cancellation.Dispose();
        }
    }

    private async Task ApplySearchAsync()
    {
        summaryCancellation?.Cancel();
        ClearSelectedSummary();

        string term = searchInput.Text.Trim();

        var filtered = bookings.Where(item =>
            term.Length == 0 ||
            item.ClientName.Contains(
                term, StringComparison.OrdinalIgnoreCase) ||
            item.RoomNumber.Contains(
                term, StringComparison.OrdinalIgnoreCase) ||
            item.BookingId.ToString().Contains(term))
            .ToList();

        bindingTable = true;

        try
        {
            paymentsGrid.DataSource = filtered;
        }
        finally
        {
            bindingTable = false;
        }

        totalsLabel.ForeColor = AppTheme.Text;

        totalsLabel.Text =
            $"Бронювань: {filtered.Count}   •   " +
            $"Успішних платежів: {filtered.Sum(x => (long)x.PaymentCount)}   •   " +
            $"Сплачено за показаними бронюваннями: " +
            $"{filtered.Sum(x => x.TotalPaid):N2} грн";

        await LoadSelectedSummaryAsync();
    }

    private async Task LoadSelectedSummaryAsync()
    {
        summaryCancellation?.Cancel();
        ClearSelectedSummary();

        if (paymentsGrid.CurrentRow?.DataBoundItem
            is not BookingPaymentItem booking)
        {
            return;
        }

        CancellationTokenSource cancellation = new();
        summaryCancellation = cancellation;

        CancellationToken token = cancellation.Token;

        selectedBookingLabel.Text =
            $"Бронювання №{booking.BookingId} · " +
            $"{booking.ClientName} · {booking.HotelName} · " +
            $"номер {booking.RoomNumber}";

        selectedPaymentLabel.Text = "Отримання підсумку…";

        try
        {
            PaymentSummary summary =
                await paymentRepository.GetSummaryAsync(
                    booking.BookingId, token);

            token.ThrowIfCancellationRequested();

            selectedPaymentLabel.Text =
                $"Сплачено: {summary.TotalPaid:N2} грн";

            selectedCountLabel.Text = summary.PaymentCount == 0
                ? "Успішних платежів поки немає."
                : $"Успішних платежів: {summary.PaymentCount}";
        }
        catch (OperationCanceledException) when (token.IsCancellationRequested)
        {
            // Користувач вибрав інше бронювання.
        }
        catch (Exception ex)
        {
            if (!token.IsCancellationRequested)
            {
                selectedPaymentLabel.Text = "Підсумок недоступний";
                selectedCountLabel.Text = ex.Message;
            }
        }
        finally
        {
            if (ReferenceEquals(summaryCancellation, cancellation))
            {
                summaryCancellation = null;
            }

            cancellation.Dispose();
        }
    }

    private void ClearSelectedSummary()
    {
        selectedBookingLabel.Text = "Виберіть бронювання в таблиці";
        selectedPaymentLabel.Text = "Сплачено: —";
        selectedCountLabel.Text = "Успішних платежів: —";
    }

    private void FormatGrid()
    {
        foreach (DataGridViewColumn column in paymentsGrid.Columns)
        {
            column.MinimumWidth = 80;
        }

        SetFormat(nameof(BookingPaymentItem.CheckInDate), "dd.MM.yyyy");
        SetFormat(nameof(BookingPaymentItem.CheckOutDate), "dd.MM.yyyy");
        SetFormat(nameof(BookingPaymentItem.TotalPaid), "N2");

        if (paymentsGrid.Columns[nameof(
                BookingPaymentItem.ClientName)] is { } clientColumn)
        {
            clientColumn.MinimumWidth = 160;
            clientColumn.FillWeight = 150;
        }

        if (paymentsGrid.Columns[nameof(
                BookingPaymentItem.HotelName)] is { } hotelColumn)
        {
            hotelColumn.MinimumWidth = 130;
        }

        if (paymentsGrid.Columns[nameof(
                BookingPaymentItem.TotalPaid)] is { } totalColumn)
        {
            totalColumn.DefaultCellStyle.Alignment =
                DataGridViewContentAlignment.MiddleRight;
        }
    }

    private void SetFormat(string columnName, string format)
    {
        if (paymentsGrid.Columns[columnName] is { } column)
        {
            column.DefaultCellStyle.Format = format;
        }
    }

    private void ShowError(Exception ex)
    {
        MessageBox.Show(
            this,
            ex.Message,
            "Платежі",
            MessageBoxButtons.OK,
            MessageBoxIcon.Error);
    }

    protected override void Dispose(bool disposing)
    {
        if (disposing)
        {
            listCancellation?.Cancel();
            summaryCancellation?.Cancel();
        }

        base.Dispose(disposing);
    }
}