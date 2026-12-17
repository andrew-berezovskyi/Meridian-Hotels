using HotelManagement.Desktop.Data;
using HotelManagement.Desktop.Models;
using System.Data;
using System.Text;

namespace HotelManagement.Desktop.UI;

public sealed class ServicesControl : UserControl
{
    private readonly ServiceRepository repository = new();
    private readonly HotelRepository hotelRepository = new();
    private readonly BindingSource source = new();

    private DataSet? dataSet;

    private bool initialized;
    private bool isBusy;
    private bool suppressEvents;
    private int loadedHotelIndex;

    private readonly ComboBox hotelInput = new()
    {
        DropDownStyle = ComboBoxStyle.DropDownList,
        DisplayMember = nameof(HotelOption.HotelName),
        Width = 230,
        CausesValidation = false
    };

    private readonly Button refreshButton = new()
    {
        Text = "Оновити",
        CausesValidation = false
    };

    private readonly Button saveButton = new()
    {
        Text = "Зберегти зміни",
        CausesValidation = false
    };

    private readonly Button cancelButton = new()
    {
        Text = "Скасувати правки",
        CausesValidation = false
    };

    private readonly Button rollbackButton = new()
    {
        Text = "Перевірити відкат пакета",
        CausesValidation = false
    };

    private readonly Label statusLabel = new()
    {
        Dock = DockStyle.Fill,
        AutoSize = true,
        Padding = new Padding(0, 10, 0, 10)
    };

    private readonly TextBox resultBox = new()
    {
        Dock = DockStyle.Fill,
        ReadOnly = true,
        Multiline = true,
        ScrollBars = ScrollBars.Vertical,
        Height = 95
    };

    private readonly DataGridView servicesGrid = new()
    {
        Dock = DockStyle.Fill,
        AutoGenerateColumns = false,
        AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
        AllowUserToAddRows = false,
        AllowUserToDeleteRows = false,
        AllowUserToResizeRows = false,
        RowHeadersVisible = false,
        ColumnHeadersHeight = 52,
        SelectionMode = DataGridViewSelectionMode.CellSelect
    };

    private DataTable? ServicesTable => dataSet?.Tables["Services"];

    public ServicesControl()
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
        layout.RowStyles.Add(new RowStyle(SizeType.Absolute, 100));

        FlowLayoutPanel toolbar = new()
        {
            Dock = DockStyle.Fill,
            AutoSize = true,
            WrapContents = true,
            Margin = Padding.Empty
        };

        FlowLayoutPanel hotelFilter = new()
        {
            AutoSize = true,
            FlowDirection = FlowDirection.TopDown,
            WrapContents = false,
            Margin = new Padding(0, 0, 16, 0)
        };

        hotelFilter.Controls.Add(new Label
        {
            Text = "Готель",
            AutoSize = true,
            ForeColor = AppTheme.MutedText,
            Margin = new Padding(0, 0, 0, 6)
        });

        hotelFilter.Controls.Add(hotelInput);
        toolbar.Controls.Add(hotelFilter);

        foreach (Button button in new[]
        {
            refreshButton, saveButton, cancelButton
        })
        {
            button.Margin = new Padding(0, 24, 8, 0);
            toolbar.Controls.Add(button);
        }

        ConfigureGrid();

        FlowLayoutPanel demonstration = new()
        {
            Dock = DockStyle.Fill,
            AutoSize = true,
            WrapContents = true,
            Margin = new Padding(0, 12, 0, 8)
        };

        demonstration.Controls.Add(rollbackButton);

        demonstration.Controls.Add(new Label
        {
            Text = "Навчальна перевірка: змініть щонайменше дві " +
                   "послуги. Помилка останнього оновлення " +
                   "має скасувати весь пакет.",
            AutoSize = true,
            MaximumSize = new Size(650, 0),
            Margin = new Padding(12, 8, 0, 0),
            ForeColor = AppTheme.MutedText
        });

        layout.Controls.Add(toolbar, 0, 0);
        layout.Controls.Add(statusLabel, 0, 1);
        layout.Controls.Add(servicesGrid, 0, 2);
        layout.Controls.Add(demonstration, 0, 3);
        layout.Controls.Add(resultBox, 0, 4);

        Controls.Add(layout);

        AppTheme.ApplyToContent(this);
        AppTheme.StylePrimaryButton(saveButton);

        servicesGrid.DataSource = source;

        refreshButton.Click += async (_, _) =>
        {
            if (!isBusy && ConfirmDiscard())
            {
                await LoadServicesAsync(true);
            }
        };

        cancelButton.Click += (_, _) =>
        {
            if (isBusy)
            {
                return;
            }

            servicesGrid.CancelEdit();
            source.CancelEdit();
            ServicesTable?.RejectChanges();

            foreach (DataGridViewRow row in servicesGrid.Rows)
            {
                row.ErrorText = "";
            }

            SetStatus("Правки скасовано. Дані в базі не змінювалися.");
        };

        saveButton.Click += async (_, _) => await SaveAsync(false);

        rollbackButton.Click += async (_, _) => await SaveAsync(true);

        hotelInput.SelectedIndexChanged += async (_, _) =>
        {
            if (!initialized || suppressEvents || isBusy)
            {
                return;
            }

            if (!ConfirmDiscard())
            {
                suppressEvents = true;

                try
                {
                    hotelInput.SelectedIndex = loadedHotelIndex;
                }
                finally
                {
                    suppressEvents = false;
                }

                return;
            }

            await LoadServicesAsync(true);
        };

        servicesGrid.CurrentCellDirtyStateChanged += (_, _) =>
        {
            if (servicesGrid.CurrentCell is DataGridViewCheckBoxCell &&
                servicesGrid.IsCurrentCellDirty)
            {
                servicesGrid.CommitEdit(
                    DataGridViewDataErrorContexts.Commit);
            }
        };

        servicesGrid.CellValidating += ValidatePrice;

        servicesGrid.DataError += (_, e) =>
        {
            e.ThrowException = false;
            e.Cancel = true;

            SetStatus(
                "Неправильна ціна. Введіть число, наприклад 250,00. " +
                "Для скасування введення натисніть Esc.",
                true);
        };

        SetBusy(false);
    }

    private void ConfigureGrid()
    {
        servicesGrid.Columns.Add(new DataGridViewTextBoxColumn
        {
            Name = "HotelName",
            DataPropertyName = "HotelName",
            HeaderText = "Готель",
            ReadOnly = true,
            FillWeight = 130
        });

        servicesGrid.Columns.Add(new DataGridViewTextBoxColumn
        {
            Name = "ServiceName",
            DataPropertyName = "ServiceName",
            HeaderText = "Послуга",
            ReadOnly = true,
            FillWeight = 140
        });

        servicesGrid.Columns.Add(new DataGridViewTextBoxColumn
        {
            Name = "LoadedPrice",
            DataPropertyName = "LoadedPrice",
            HeaderText = "Початкова ціна, грн",
            ReadOnly = true,
            DefaultCellStyle = new DataGridViewCellStyle
            {
                Format = "N2"
            }
        });

        servicesGrid.Columns.Add(new DataGridViewTextBoxColumn
        {
            Name = "CurrentPrice",
            DataPropertyName = "CurrentPrice",
            HeaderText = "Нова ціна, грн",
            DefaultCellStyle = new DataGridViewCellStyle
            {
                Format = "N2",
                BackColor = Color.FromArgb(235, 247, 255)
            }
        });

        servicesGrid.Columns.Add(new DataGridViewCheckBoxColumn
        {
            Name = "IsAvailable",
            DataPropertyName = "IsAvailable",
            HeaderText = "Доступна",
            FillWeight = 65
        });
    }

    private void ValidatePrice(
        object? sender,
        DataGridViewCellValidatingEventArgs e)
    {
        if (servicesGrid.Columns[e.ColumnIndex].Name != "CurrentPrice")
        {
            return;
        }

        string text = Convert.ToString(e.FormattedValue) ?? "";

        if (!decimal.TryParse(text, out decimal value) ||
            value < 0 ||
            value > 9999999999.99m ||
            decimal.Round(value, 2) != value)
        {
            e.Cancel = true;

            servicesGrid.Rows[e.RowIndex].ErrorText =
                "Потрібна невід’ємна ціна з максимум " +
                "двома знаками після коми.";

            SetStatus(
                "Ціну не прийнято. Приклад: 250,00. " +
                "Від’ємні значення й текст заборонені. " +
                "Esc — скасувати введення.",
                true);
        }
        else
        {
            servicesGrid.Rows[e.RowIndex].ErrorText = "";
            SetStatus("Правка прийнята. Для запису в базу збережіть зміни.");
        }
    }

    public async Task LoadServicesAsync(bool discardChanges = false)
    {
        if (isBusy)
        {
            return;
        }

        if (!discardChanges && HasPendingEdits())
        {
            SetStatus(
                "Незбережені правки залишено в таблиці. " +
                "Збережіть або скасуйте їх.");
            return;
        }

        SetBusy(true);

        try
        {
            if (!initialized)
            {
                var hotels = await hotelRepository.GetHotelsAsync();

                suppressEvents = true;

                try
                {
                    hotelInput.DataSource = hotels;
                    initialized = true;
                }
                finally
                {
                    suppressEvents = false;
                }
            }

            servicesGrid.CancelEdit();
            source.CancelEdit();

            await ReloadTableAsync();

            resultBox.Clear();

            SetStatus(
                $"Послуг: {ServicesTable?.Rows.Count ?? 0}. " +
                "Змінюйте блакитний стовпець ціни та прапорець доступності.");
        }
        catch (Exception ex)
        {
            SetStatus(
                "Не вдалося оновити дані. " +
                "У таблиці можуть залишатися попередні значення.",
                true);

            ShowError(ex);
        }
        finally
        {
            SetBusy(false);
        }
    }

    private async Task ReloadTableAsync()
    {
        int? hotelId =
            (hotelInput.SelectedItem as HotelOption)?.HotelId;

        DataSet nextDataSet =
            await repository.GetServicesAsync(hotelId);

        DataTable table = nextDataSet.Tables["Services"]!;

        table.Columns.Add("LoadedPrice", typeof(decimal));

        foreach (DataRow row in table.Rows)
        {
            row["LoadedPrice"] = row["CurrentPrice"];
        }

        table.AcceptChanges();

        DataSet? previous = dataSet;

        dataSet = nextDataSet;
        source.DataSource = table;

        previous?.Dispose();

        loadedHotelIndex = hotelInput.SelectedIndex;
    }

    private List<ServiceChange> GetChanges()
    {
        List<ServiceChange> changes = [];

        if (ServicesTable is not { } table)
        {
            return changes;
        }

        foreach (DataRow row in table.Rows)
        {
            decimal originalPrice =
                (decimal)row["CurrentPrice", DataRowVersion.Original];

            bool originalAvailable =
                (bool)row["IsAvailable", DataRowVersion.Original];

            decimal newPrice = (decimal)row["CurrentPrice"];
            bool newAvailable = (bool)row["IsAvailable"];

            if (originalPrice != newPrice ||
                originalAvailable != newAvailable)
            {
                changes.Add(new ServiceChange(
                    (int)row["ServiceId"],
                    originalPrice,
                    originalAvailable,
                    newPrice,
                    newAvailable));
            }
        }

        return changes;
    }

    private bool HasPendingEdits()
    {
        return servicesGrid.IsCurrentCellInEditMode ||
               GetChanges().Count > 0;
    }

    private bool ConfirmDiscard()
    {
        if (!HasPendingEdits())
        {
            return true;
        }

        return MessageBox.Show(
            this,
            "Є незбережені правки. Відкинути їх і завантажити дані?",
            "Незбережені зміни",
            MessageBoxButtons.YesNo,
            MessageBoxIcon.Question) == DialogResult.Yes;
    }

    private async Task SaveAsync(bool demonstrateRollback)
    {
        if (isBusy)
        {
            return;
        }

        if (!servicesGrid.EndEdit())
        {
            SetStatus("Виправте неправильну ціну перед збереженням.", true);
            return;
        }

        source.EndEdit();

        List<ServiceChange> changes = GetChanges();

        if (changes.Count == 0)
        {
            SetStatus("Немає змін для збереження.");
            return;
        }

        if (demonstrateRollback && changes.Count < 2)
        {
            SetStatus(
                "Для перевірки відкату змініть щонайменше дві послуги.",
                true);
            return;
        }

        var names = ServicesTable!.AsEnumerable().ToDictionary(
            row => row.Field<int>("ServiceId"),
            row => $"{row["HotelName"]} · {row["ServiceName"]}");

        SetBusy(true);
        SetStatus("Виконання операції…");

        bool? committed = null;

        try
        {
            committed = await repository.SaveChangesAsync(
                changes, demonstrateRollback);

            await ReloadTableAsync();

            StringBuilder result = new();

            result.AppendLine(committed.Value
                ? $"Збережено змінених послуг: {changes.Count}."
                : "Перевірку завершено: весь пакет змін скасовано.");

            foreach (ServiceChange change in changes)
            {
                DataRow? actualRow = ServicesTable!.AsEnumerable()
                    .FirstOrDefault(row =>
                        row.Field<int>("ServiceId") == change.ServiceId);

                string actualPrice = actualRow is null
                    ? "запис відсутній"
                    : $"{actualRow.Field<decimal>("CurrentPrice"):N2} грн";

                string actualAvailable = actualRow is null
                    ? "—"
                    : actualRow.Field<bool>("IsAvailable") ? "так" : "ні";

                result.AppendLine(
                    $"{names[change.ServiceId]}: " +
                    $"було {change.OriginalPrice:N2}; " +
                    $"запропоновано {change.NewPrice:N2}; " +
                    $"у базі {actualPrice}; " +
                    $"доступна: {actualAvailable}.");
            }

            resultBox.Text = result.ToString();

            SetStatus(committed.Value
                ? "Усі зміни збережено однією транзакцією."
                : "Помилка останньої команди скасувала весь пакет. " +
                  "Дані повторно прочитано з бази.");
        }
        catch (Exception ex)
        {
            SetStatus(
                committed == true
                    ? "Зміни збережено, але повторне читання не вдалося."
                    : committed == false
                        ? "Пакет скасовано, але повторне читання не вдалося."
                        : "Операція завершилася помилкою. " +
                          "Правки залишено для перегляду.",
                true);

            ShowError(ex);
        }
        finally
        {
            SetBusy(false);
        }
    }

    private void SetStatus(string message, bool error = false)
    {
        statusLabel.Text = message;
        statusLabel.ForeColor = error
            ? Color.Firebrick
            : AppTheme.Text;
    }

    private void SetBusy(bool busy)
    {
        isBusy = busy;

        hotelInput.Enabled = !busy;
        refreshButton.Enabled = !busy;
        servicesGrid.Enabled = !busy;

        bool hasData = ServicesTable?.Rows.Count > 0;

        saveButton.Enabled = !busy && hasData;
        cancelButton.Enabled = !busy && hasData;
        rollbackButton.Enabled = !busy && hasData;
    }

    private void ShowError(Exception ex)
    {
        MessageBox.Show(
            this,
            ex.Message,
            "Послуги",
            MessageBoxButtons.OK,
            MessageBoxIcon.Error);
    }

    protected override void Dispose(bool disposing)
    {
        if (disposing)
        {
            source.Dispose();
            dataSet?.Dispose();
        }

        base.Dispose(disposing);
    }
}