using HotelManagement.Desktop.Data;
using System.Data;

namespace HotelManagement.Desktop.UI;

public sealed class TransactionsControl : UserControl
{
    private readonly ServiceRepository serviceRepository = new();
    private readonly ServiceTransactionRepository transactionRepository = new();

    private bool isBusy;
    private bool needsReload;
    private bool updatingSelections;

    private readonly DataTable priceTable = CreatePriceTable();

    private readonly ComboBox firstServiceInput = CreateServiceInput();
    private readonly ComboBox secondServiceInput = CreateServiceInput();

    private readonly Button refreshButton = new()
    {
        Text = "Завантажити поточні ціни",
        AutoSize = true
    };

    private readonly Button saveButton = new()
    {
        Text = "Зберегти прейскурант",
        AutoSize = true
    };

    private readonly Button rollbackButton = new()
    {
        Text = "Перевірити скасування всіх змін",
        AutoSize = true
    };

    private readonly Label resultLabel = new()
    {
        Text = "Завантажте послуги та виберіть два різні записи.",
        Dock = DockStyle.Fill,
        AutoSize = true,
        Padding = new Padding(0, 12, 0, 12)
    };

    private readonly DataGridView priceGrid = new()
    {
        Dock = DockStyle.Fill,
        AutoGenerateColumns = false,
        AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
        AllowUserToAddRows = false,
        AllowUserToDeleteRows = false,
        AllowUserToResizeRows = false,
        RowHeadersVisible = false,
        BackgroundColor = Color.White,
        BorderStyle = BorderStyle.None,
        SelectionMode = DataGridViewSelectionMode.CellSelect
    };

    public TransactionsControl()
    {
        Dock = DockStyle.Fill;
        Padding = new Padding(20);
        AutoScroll = true;

        TableLayoutPanel layout = new()
        {
            Dock = DockStyle.Top,
            AutoSize = true,
            ColumnCount = 1,
            RowCount = 8
        };

        layout.ColumnStyles.Add(
            new ColumnStyle(SizeType.Percent, 100));

        layout.Controls.Add(new Label
        {
            Text = "Оновлення прейскуранта",
            AutoSize = true,
            Font = new Font("Segoe UI", 16, FontStyle.Bold)
        }, 0, 0);

        layout.Controls.Add(new Label
        {
            Text = "Змініть ціни двох послуг. Програма збереже " +
                   "обидві зміни разом або скасує їх у разі помилки.",
            AutoSize = true,
            MaximumSize = new Size(1000, 0),
            Margin = new Padding(0, 10, 0, 15)
        }, 0, 1);

        layout.Controls.Add(refreshButton, 0, 2);

        FlowLayoutPanel selectors = new()
        {
            AutoSize = true,
            Dock = DockStyle.Fill,
            FlowDirection = FlowDirection.TopDown,
            WrapContents = false,
            Margin = new Padding(0, 12, 0, 12)
        };

        selectors.Controls.Add(
            CreateSelectionRow("Перша послуга:", firstServiceInput));

        selectors.Controls.Add(
            CreateSelectionRow("Друга послуга:", secondServiceInput));

        layout.Controls.Add(selectors, 0, 3);

        Panel gridPanel = new()
        {
            Dock = DockStyle.Fill,
            Height = 180,
            Margin = new Padding(0, 0, 0, 12)
        };

        ConfigureGrid();
        gridPanel.Controls.Add(priceGrid);
        layout.Controls.Add(gridPanel, 0, 4);

        layout.Controls.Add(saveButton, 0, 5);
        layout.Controls.Add(resultLabel, 0, 6);

        GroupBox demonstrationGroup = new()
        {
            Text = "Навчальна перевірка транзакції",
            Dock = DockStyle.Fill,
            AutoSize = true,
            AutoSizeMode = AutoSizeMode.GrowAndShrink,
            Padding = new Padding(12),
            Margin = new Padding(0, 10, 0, 10)
        };

        FlowLayoutPanel demonstrationContent = new()
        {
            Dock = DockStyle.Top,
            AutoSize = true,
            AutoSizeMode = AutoSizeMode.GrowAndShrink,
            FlowDirection = FlowDirection.TopDown,
            WrapContents = false,
            Padding = new Padding(0, 5, 0, 5)
        };

        demonstrationContent.Controls.Add(new Label
        {
            Text = "Перша команда змінює ціну, а друга навмисно " +
                   "передає недопустиму ціну −1 грн. " +
                   "Перевіряємо, що перша зміна також скасується.",
            AutoSize = true,
            MaximumSize = new Size(950, 0),
            Margin = new Padding(0, 0, 0, 10)
        });

        demonstrationContent.Controls.Add(rollbackButton);
        demonstrationGroup.Controls.Add(demonstrationContent);
        layout.Controls.Add(demonstrationGroup, 0, 7);

        Controls.Add(layout);

        refreshButton.Click += async (_, _) => await LoadServicesAsync();
        saveButton.Click += async (_, _) => await ExecuteAsync(false);
        rollbackButton.Click += async (_, _) => await ExecuteAsync(true);

        firstServiceInput.SelectedIndexChanged += (_, _) =>
            RebuildPriceTable();

        secondServiceInput.SelectedIndexChanged += (_, _) =>
            RebuildPriceTable();

        SetBusy(false);
    }

    private static ComboBox CreateServiceInput()
    {
        return new ComboBox
        {
            DropDownStyle = ComboBoxStyle.DropDownList,
            DisplayMember = "DisplayText",
            ValueMember = "ServiceId",
            Width = 550
        };
    }

    private static FlowLayoutPanel CreateSelectionRow(
        string title,
        ComboBox input)
    {
        FlowLayoutPanel row = new()
        {
            AutoSize = true,
            WrapContents = false
        };

        row.Controls.Add(new Label
        {
            Text = title,
            AutoSize = false,
            Width = 140,
            Height = 30,
            TextAlign = ContentAlignment.MiddleLeft
        });

        row.Controls.Add(input);

        return row;
    }

    private static DataTable CreatePriceTable()
    {
        DataTable table = new();

        table.Columns.Add("ServiceId", typeof(int));
        table.Columns.Add("Service", typeof(string));
        table.Columns.Add("CurrentPrice", typeof(decimal));
        table.Columns.Add("NewPrice", typeof(decimal));
        table.Columns.Add("ActualPrice", typeof(decimal));

        return table;
    }

    private void ConfigureGrid()
    {
        priceGrid.ColumnHeadersHeight = 55;
        priceGrid.RowTemplate.Height = 38;

        AddColumn("Service", "Послуга", true, 190);
        AddColumn("CurrentPrice", "Завантажена ціна, грн", true, 100);
        AddColumn("NewPrice", "Нова ціна, грн ✎", false, 100);
        AddColumn("ActualPrice", "У базі після операції, грн", true, 120);

        priceGrid.Columns["NewPrice"]!
            .DefaultCellStyle.BackColor = Color.FromArgb(235, 247, 255);

        priceGrid.DataSource = priceTable;

        priceGrid.CellValidating += (_, e) =>
        {
            if (priceGrid.Columns[e.ColumnIndex].Name != "NewPrice")
            {
                return;
            }

            if (!decimal.TryParse(
                    Convert.ToString(e.FormattedValue), out decimal value)
                || value < 0
                || value > 9999999999.99m
                || decimal.Round(value, 2) != value)
            {
                e.Cancel = true;
                priceGrid.Rows[e.RowIndex].ErrorText =
                    "Введіть невід’ємну ціну з максимум двома " +
                    "знаками після коми.";
            }
            else
            {
                priceGrid.Rows[e.RowIndex].ErrorText = "";
            }
        };

        priceGrid.DataError += (_, e) =>
        {
            e.ThrowException = false;
            e.Cancel = true;

            resultLabel.Text =
                "Перевірте введену ціну: потрібне числове значення.";
        };
    }

    private void AddColumn(
        string name,
        string title,
        bool readOnly,
        float weight)
    {
        DataGridViewTextBoxColumn column = new()
        {
            Name = name,
            DataPropertyName = name,
            HeaderText = title,
            ReadOnly = readOnly,
            FillWeight = weight,
            SortMode = DataGridViewColumnSortMode.NotSortable
        };

        if (name != "Service")
        {
            column.DefaultCellStyle.Format = "N2";
            column.DefaultCellStyle.NullValue = "—";
            column.DefaultCellStyle.Alignment =
                DataGridViewContentAlignment.MiddleRight;
        }

        priceGrid.Columns.Add(column);
    }

    private async Task LoadServicesAsync()
    {
        if (isBusy)
        {
            return;
        }

        SetBusy(true);

        try
        {
            using DataSet dataSet =
                await serviceRepository.GetServicesAsync();

            DataTable table = dataSet.Tables["Services"]!;
            table.Columns.Add("DisplayText", typeof(string));

            foreach (DataRow row in table.Rows)
            {
                row["DisplayText"] =
                    $"{row["HotelName"]} | {row["ServiceName"]}";
            }

            updatingSelections = true;

            try
            {
                firstServiceInput.DataSource = table.Copy();
                secondServiceInput.DataSource = table.Copy();

                if (secondServiceInput.Items.Count > 1)
                {
                    secondServiceInput.SelectedIndex = 1;
                }
            }
            finally
            {
                updatingSelections = false;
            }

            needsReload = false;
            RebuildPriceTable();

            resultLabel.ForeColor = SystemColors.ControlText;
            resultLabel.Text = table.Rows.Count < 2
                ? "Для прикладу потрібні щонайменше дві послуги."
                : "Редагуйте блакитний стовпець «Нова ціна». " +
                  "Інші стовпці заповнює програма.";
        }
        catch (Exception ex)
        {
            ShowError(ex);
        }
        finally
        {
            SetBusy(false);
        }
    }

    private void RebuildPriceTable()
    {
        if (updatingSelections || needsReload)
        {
            return;
        }

        priceTable.Clear();

        AddSelectedService(firstServiceInput);
        AddSelectedService(secondServiceInput);

        SetBusy(isBusy);
    }

    private void AddSelectedService(ComboBox input)
    {
        if (input.SelectedItem is not DataRowView row)
        {
            return;
        }

        priceTable.Rows.Add(
            row["ServiceId"],
            row["DisplayText"],
            row["CurrentPrice"],
            row["CurrentPrice"],
            DBNull.Value);
    }

    private async Task ExecuteAsync(bool demonstrateRollback)
    {
        if (isBusy || needsReload || priceTable.Rows.Count != 2)
        {
            return;
        }

        if (!priceGrid.EndEdit())
        {
            return;
        }

        BindingContext[priceTable]!.EndCurrentEdit();

        DataRow first = priceTable.Rows[0];
        DataRow second = priceTable.Rows[1];

        int firstId = (int)first["ServiceId"];
        int secondId = (int)second["ServiceId"];

        if (firstId == secondId)
        {
            resultLabel.Text = "Виберіть дві різні послуги.";
            return;
        }

        if (first.IsNull("NewPrice") || second.IsNull("NewPrice"))
        {
            resultLabel.Text = "Заповніть обидві нові ціни.";
            return;
        }

        decimal firstPrice = (decimal)first["NewPrice"];
        decimal secondPrice = (decimal)second["NewPrice"];

        bool firstChanged =
            firstPrice != (decimal)first["CurrentPrice"];

        bool secondChanged =
            secondPrice != (decimal)second["CurrentPrice"];

        if (!firstChanged && !secondChanged)
        {
            resultLabel.Text = "Спочатку введіть нові ціни.";
            return;
        }

        if (demonstrateRollback && !firstChanged)
        {
            resultLabel.Text =
                "Для наочної перевірки змініть ціну першої послуги.";
            return;
        }

        SetBusy(true);
        resultLabel.ForeColor = SystemColors.ControlText;
        resultLabel.Text = "Виконання операції…";

        bool completed = false;

        try
        {
            await transactionRepository.ChangePricesAsync(
                firstId,
                firstPrice,
                secondId,
                secondPrice,
                demonstrateRollback);

            completed = true;
            needsReload = true;

            using DataSet dataSet =
                await serviceRepository.GetServicesAsync();

            DataTable actualServices = dataSet.Tables["Services"]!;

            foreach (DataRow editedRow in priceTable.Rows)
            {
                int id = (int)editedRow["ServiceId"];

                DataRow? actualRow = actualServices.AsEnumerable()
                    .FirstOrDefault(row => row.Field<int>("ServiceId") == id);

                editedRow["ActualPrice"] = actualRow is null
                    ? DBNull.Value
                    : actualRow["CurrentPrice"];
            }

            resultLabel.ForeColor = demonstrateRollback
                ? Color.DarkOrange
                : Color.DarkGreen;

            resultLabel.Text = demonstrateRollback
                ? "Зміни скасовано: друга команда порушила обмеження. " +
                  "Порівняйте початкові й фактичні ціни — " +
                  "перша зміна також не збереглася."
                : "Усі зміни збережено разом. " +
                  "Останній стовпець повторно прочитано з бази.";

            resultLabel.Text +=
                " Для наступної операції завантажте поточні ціни.";
        }
        catch (Exception ex)
        {
            needsReload = true;

            resultLabel.ForeColor = Color.DarkRed;
            resultLabel.Text = completed
                ? "Операцію завершено, але повторне читання не вдалося. " +
                  "Завантажте поточні ціни."
                : "Операція завершилася помилкою. " +
                  "Завантажте поточні ціни перед повторною спробою.";

            ShowError(ex);
        }
        finally
        {
            SetBusy(false);
        }
    }

    private void SetBusy(bool busy)
    {
        isBusy = busy;

        refreshButton.Enabled = !busy;
        firstServiceInput.Enabled = !busy && !needsReload;
        secondServiceInput.Enabled = !busy && !needsReload;
        priceGrid.Enabled = !busy;
        priceGrid.ReadOnly = needsReload;

        bool canExecute =
            !busy && !needsReload && priceTable.Rows.Count == 2;

        saveButton.Enabled = canExecute;
        rollbackButton.Enabled = canExecute;
    }

    private void ShowError(Exception ex)
    {
        MessageBox.Show(
            this,
            ex.Message,
            "Оновлення прейскуранта",
            MessageBoxButtons.OK,
            MessageBoxIcon.Error);
    }

    protected override void Dispose(bool disposing)
    {
        if (disposing)
        {
            priceTable.Dispose();
        }

        base.Dispose(disposing);
    }
}