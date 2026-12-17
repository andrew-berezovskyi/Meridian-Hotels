using HotelManagement.Desktop.Data;
using HotelManagement.Desktop.Models;

namespace HotelManagement.Desktop.UI;

public sealed class RoomsControl : UserControl
{
    private readonly RoomRepository roomRepository = new();
    private readonly HotelRepository hotelRepository = new();

    private bool filtersInitialized;
    private bool suppressFilterEvents;

    private CancellationTokenSource? loadingCancellation;

    private readonly ComboBox hotelInput = new()
    {
        DropDownStyle = ComboBoxStyle.DropDownList,
        DisplayMember = nameof(HotelOption.HotelName),
        Width = 230
    };

    private readonly DateTimePicker checkInInput = new()
    {
        Format = DateTimePickerFormat.Custom,
        CustomFormat = "dd.MM.yyyy",
        Width = 145,
        Value = DateTime.Today
    };

    private readonly DateTimePicker checkOutInput = new()
    {
        Format = DateTimePickerFormat.Custom,
        CustomFormat = "dd.MM.yyyy",
        Width = 145,
        Value = DateTime.Today.AddDays(1)
    };

    private readonly Button refreshButton = new()
    {
        Text = "Оновити"
    };

    private readonly Label summaryLabel = new()
    {
        Dock = DockStyle.Fill,
        AutoSize = true,
        ForeColor = AppTheme.Text,
        Padding = new Padding(0, 10, 0, 10)
    };

    private readonly Label informationLabel = new()
    {
        Dock = DockStyle.Fill,
        AutoSize = true,
        ForeColor = AppTheme.MutedText,
        Text = "Доступність визначається для всього вибраного періоду. " +
               "Ціна в каталозі — базова ціна типу номера за одну ніч.",
        Padding = new Padding(0, 12, 0, 0)
    };

    private readonly DataGridView roomsGrid = new()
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
        ColumnHeadersHeight = 52
    };

    public RoomsControl()
    {
        Dock = DockStyle.Fill;
        BackColor = AppTheme.Surface;
        Padding = new Padding(20);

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
        filters.Controls.Add(CreateFilter("Заїзд", checkInInput));
        filters.Controls.Add(CreateFilter("Виїзд", checkOutInput));

        refreshButton.Margin = new Padding(8, 24, 0, 0);
        filters.Controls.Add(refreshButton);

        layout.Controls.Add(filters, 0, 0);
        layout.Controls.Add(summaryLabel, 0, 1);
        layout.Controls.Add(roomsGrid, 0, 2);
        layout.Controls.Add(informationLabel, 0, 3);

        Controls.Add(layout);

        AppTheme.ApplyToContent(this);

        refreshButton.Click += async (_, _) => await LoadRoomsAsync();

        hotelInput.SelectedIndexChanged += async (_, _) =>
            await ReloadForFilterAsync();

        checkInInput.ValueChanged += async (_, _) =>
        {
            if (suppressFilterEvents)
            {
                return;
            }

            if (checkOutInput.Value.Date <= checkInInput.Value.Date)
            {
                suppressFilterEvents = true;

                try
                {
                    checkOutInput.Value =
                        checkInInput.Value.Date.AddDays(1);
                }
                finally
                {
                    suppressFilterEvents = false;
                }
            }

            await ReloadForFilterAsync();
        };

        checkOutInput.ValueChanged += async (_, _) =>
            await ReloadForFilterAsync();

        roomsGrid.DataBindingComplete += (_, _) => FormatRows();
    }

    private static Control CreateFilter(
        string title,
        Control input)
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
        if (!filtersInitialized || suppressFilterEvents)
        {
            return;
        }

        await LoadRoomsAsync();
    }

    public async Task LoadRoomsAsync()
    {
        loadingCancellation?.Cancel();

        CancellationTokenSource cancellation = new();
        loadingCancellation = cancellation;

        CancellationToken token = cancellation.Token;

        refreshButton.Enabled = false;
        summaryLabel.ForeColor = AppTheme.MutedText;
        summaryLabel.Text = "Завантаження номерів…";

        try
        {
            if (!filtersInitialized)
            {
                var hotels =
                    await hotelRepository.GetHotelsAsync(token);

                token.ThrowIfCancellationRequested();

                suppressFilterEvents = true;

                try
                {
                    hotelInput.DataSource = hotels;
                    filtersInitialized = true;
                }
                finally
                {
                    suppressFilterEvents = false;
                }
            }

            int? hotelId =
                (hotelInput.SelectedItem as HotelOption)?.HotelId;

            DateTime checkIn = checkInInput.Value.Date;
            DateTime checkOut = checkOutInput.Value.Date;

            if (checkOut <= checkIn)
            {
                roomsGrid.DataSource = null;
                summaryLabel.ForeColor = Color.Firebrick;
                summaryLabel.Text =
                    "Дата виїзду повинна бути пізнішою за дату заїзду.";
                return;
            }

            var rooms = await roomRepository.GetCatalogAsync(
                hotelId, checkIn, checkOut, token);

            int technicalCount =
                await roomRepository.GetAvailableCountAsync(hotelId, token);

            token.ThrowIfCancellationRequested();

            roomsGrid.DataSource = rooms;

            if (roomsGrid.Columns[nameof(
                    RoomCatalogItem.BasePrice)] is { } priceColumn)
            {
                priceColumn.DefaultCellStyle.Format = "N2";
                priceColumn.DefaultCellStyle.Alignment =
                    DataGridViewContentAlignment.MiddleRight;
            }

            int freeCount = rooms.Count(room => room.IsAvailable);

            int bookedCount = rooms.Count(room =>
                room.TechnicalStatus == "Available" &&
                room.HasBooking);

            summaryLabel.ForeColor = AppTheme.Text;

            summaryLabel.Text =
                $"Номерів: {rooms.Count}   •   " +
                $"Технічно готових: {technicalCount}   •   " +
                $"Вільних на дати: {freeCount}   •   " +
                $"Заброньованих серед готових: {bookedCount}";

            informationLabel.Text =
                $"Період: {checkIn:dd.MM.yyyy} — " +
                $"{checkOut:dd.MM.yyyy} ({(checkOut - checkIn).Days} ночей). " +
                "Ціна — базова вартість типу номера за одну ніч.";
        }
        catch (OperationCanceledException) when (token.IsCancellationRequested)
        {
            // Користувач змінив фільтр: попередній запит скасовано.
        }
        catch (Exception ex)
        {
            if (!token.IsCancellationRequested)
            {
                roomsGrid.DataSource = null;

                summaryLabel.ForeColor = Color.Firebrick;
                summaryLabel.Text =
                    "Не вдалося отримати актуальну доступність.";

                MessageBox.Show(
                    this,
                    ex.Message,
                    "Помилка завантаження номерів",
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

    private void FormatRows()
    {
        foreach (DataGridViewRow row in roomsGrid.Rows)
        {
            if (row.DataBoundItem is not RoomCatalogItem room)
            {
                continue;
            }

            DataGridViewCell cell =
                row.Cells[nameof(RoomCatalogItem.AvailabilityText)];

            cell.Style.ForeColor = room.IsAvailable
                ? Color.DarkGreen
                : room.TechnicalStatus != "Available"
                    ? Color.Firebrick
                    : Color.DarkOrange;

            cell.Style.SelectionForeColor = cell.Style.ForeColor;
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
}