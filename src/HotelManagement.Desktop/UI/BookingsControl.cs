using HotelManagement.Desktop.Data;
using HotelManagement.Desktop.Models;

namespace HotelManagement.Desktop.UI;

public sealed class BookingsControl : UserControl
{
    private readonly BookingRepository bookingRepository = new();
    private readonly HotelRepository hotelRepository = new();

    private List<BookingListItem> bookings = [];

    private bool filtersInitialized;
    private bool suppressEvents;

    private CancellationTokenSource? loadingCancellation;

    private readonly ComboBox hotelInput = new()
    {
        DropDownStyle = ComboBoxStyle.DropDownList,
        DisplayMember = nameof(HotelOption.HotelName),
        Width = 220
    };

    private readonly ComboBox statusInput = new()
    {
        DropDownStyle = ComboBoxStyle.DropDownList,
        DisplayMember = "Title",
        Width = 180
    };

    private readonly TextBox searchInput = new()
    {
        PlaceholderText = "Клієнт, номер або № бронювання",
        Width = 270
    };

    private readonly Button refreshButton = new()
    {
        Text = "Оновити"
    };

    private readonly Label summaryLabel = new()
    {
        AutoSize = true,
        Dock = DockStyle.Fill,
        Padding = new Padding(0, 12, 0, 12)
    };

    private readonly Label informationLabel = new()
    {
        AutoSize = true,
        Dock = DockStyle.Fill,
        ForeColor = AppTheme.MutedText,
        Padding = new Padding(0, 12, 0, 0),
        Text = "Вартість проживання = кількість ночей × ціна " +
               "за ніч у бронюванні. Додаткові послуги й оплати " +
               "в цю суму не включені."
    };

    private readonly DataGridView bookingsGrid = new()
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

    public BookingsControl()
    {
        Dock = DockStyle.Fill;
        Padding = new Padding(20);
        BackColor = AppTheme.Surface;

        statusInput.DataSource = new List<StatusOption>
        {
            new(null, "Усі статуси"),
            new("Created", "Створено"),
            new("Confirmed", "Підтверджено"),
            new("CheckedIn", "Гість проживає"),
            new("Completed", "Завершено"),
            new("Cancelled", "Скасовано"),
            new("NoShow", "Незаїзд")
        };

        TableLayoutPanel layout = new()
        {
            Dock = DockStyle.Fill,
            ColumnCount = 1,
            RowCount = 4,
            Margin = Padding.Empty
        };

        layout.ColumnStyles.Add(
            new ColumnStyle(SizeType.Percent, 100));

        layout.RowStyles.Add(new RowStyle(SizeType.AutoSize));
        layout.RowStyles.Add(new RowStyle(SizeType.AutoSize));
        layout.RowStyles.Add(
            new RowStyle(SizeType.Percent, 100));
        layout.RowStyles.Add(new RowStyle(SizeType.AutoSize));

        FlowLayoutPanel filters = new()
        {
            Dock = DockStyle.Fill,
            AutoSize = true,
            WrapContents = true,
            Margin = Padding.Empty
        };

        filters.Controls.Add(CreateFilter("Готель", hotelInput));
        filters.Controls.Add(CreateFilter("Статус", statusInput));
        filters.Controls.Add(CreateFilter("Пошук", searchInput));

        refreshButton.Margin = new Padding(0, 24, 0, 0);
        filters.Controls.Add(refreshButton);

        layout.Controls.Add(filters, 0, 0);
        layout.Controls.Add(summaryLabel, 0, 1);
        layout.Controls.Add(bookingsGrid, 0, 2);
        layout.Controls.Add(informationLabel, 0, 3);

        Controls.Add(layout);

        AppTheme.ApplyToContent(this);

        refreshButton.Click += async (_, _) =>
            await LoadBookingsAsync();

        hotelInput.SelectedIndexChanged += async (_, _) =>
            await ReloadForFilterAsync();

        statusInput.SelectedIndexChanged += async (_, _) =>
            await ReloadForFilterAsync();

        searchInput.TextChanged += (_, _) => ApplySearch();

        bookingsGrid.DataBindingComplete += (_, _) => FormatGrid();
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

    private async Task ReloadForFilterAsync()
    {
        if (!filtersInitialized || suppressEvents)
        {
            return;
        }

        await LoadBookingsAsync();
    }

    public async Task LoadBookingsAsync()
    {
        loadingCancellation?.Cancel();

        CancellationTokenSource cancellation = new();
        loadingCancellation = cancellation;

        CancellationToken token = cancellation.Token;

        refreshButton.Enabled = false;
        summaryLabel.ForeColor = AppTheme.MutedText;
        summaryLabel.Text = "Завантаження бронювань…";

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

            string? status =
                (statusInput.SelectedItem as StatusOption)?.Code;

            var result = await bookingRepository.GetBookingsAsync(
                hotelId, status, token);

            token.ThrowIfCancellationRequested();

            bookings = result;
            ApplySearch();
        }
        catch (OperationCanceledException) when (token.IsCancellationRequested)
        {
            // Попередній запит скасовано після зміни фільтрів.
        }
        catch (Exception ex)
        {
            if (!token.IsCancellationRequested)
            {
                bookings = [];
                bookingsGrid.DataSource = null;

                summaryLabel.ForeColor = Color.Firebrick;
                summaryLabel.Text =
                    "Не вдалося завантажити бронювання.";

                MessageBox.Show(
                    this,
                    ex.Message,
                    "Бронювання",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Error);
            }
        }
        finally
        {
            if (ReferenceEquals(loadingCancellation, cancellation))
            {
                loadingCancellation = null;
                refreshButton.Enabled = true;
            }

            cancellation.Dispose();
        }
    }

    private void ApplySearch()
    {
        string term = searchInput.Text.Trim();

        var filtered = bookings.Where(item =>
            term.Length == 0 ||
            item.ClientName.Contains(
                term, StringComparison.OrdinalIgnoreCase) ||
            item.RoomNumber.Contains(
                term, StringComparison.OrdinalIgnoreCase) ||
            item.BookingId.ToString().Contains(term))
            .ToList();

        bookingsGrid.DataSource = filtered;

        summaryLabel.ForeColor = AppTheme.Text;
        summaryLabel.Text =
            $"Показано бронювань: {filtered.Count}   •   " +
            $"За фільтрами готелю та статусу: {bookings.Count}";
    }

    private void FormatGrid()
    {
        foreach (DataGridViewColumn column in bookingsGrid.Columns)
        {
            column.MinimumWidth = 75;
        }

        SetFormat(nameof(BookingListItem.CheckInDate), "dd.MM.yyyy");
        SetFormat(nameof(BookingListItem.CheckOutDate), "dd.MM.yyyy");
        SetFormat(nameof(BookingListItem.PricePerNight), "N2");
        SetFormat(nameof(BookingListItem.RoomCost), "N2");

        if (bookingsGrid.Columns[nameof(
                BookingListItem.ClientName)] is { } clientColumn)
        {
            clientColumn.MinimumWidth = 160;
            clientColumn.FillWeight = 160;
        }

        if (bookingsGrid.Columns[nameof(
                BookingListItem.HotelName)] is { } hotelColumn)
        {
            hotelColumn.MinimumWidth = 130;
        }

        foreach (DataGridViewRow row in bookingsGrid.Rows)
        {
            if (row.DataBoundItem is not BookingListItem booking)
            {
                continue;
            }

            Color color = booking.BookingStatus switch
            {
                "Confirmed" => AppTheme.Accent,
                "CheckedIn" => Color.DarkGreen,
                "Cancelled" or "NoShow" => Color.Firebrick,
                _ => AppTheme.MutedText
            };

            DataGridViewCell cell =
                row.Cells[nameof(BookingListItem.StatusText)];

            cell.Style.ForeColor = color;
            cell.Style.SelectionForeColor = color;
        }
    }

    private void SetFormat(string columnName, string format)
    {
        if (bookingsGrid.Columns[columnName] is { } column)
        {
            column.DefaultCellStyle.Format = format;
        }
    }

    protected override void Dispose(bool disposing)
    {
        if (disposing)
        {
            loadingCancellation?.Cancel();
        }

        base.Dispose(disposing);
    }

    private sealed record StatusOption(string? Code, string Title);
}