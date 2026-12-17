using HotelManagement.Desktop.Data;
using HotelManagement.Desktop.UI;

namespace HotelManagement.Desktop.Forms;

public partial class MainForm : Form
{
    private readonly RoomsControl roomsControl = new();
    private readonly BookingsControl bookingsControl = new();
    private readonly ServicesControl servicesControl = new();
    private readonly PaymentsControl paymentsControl = new();

    private readonly Dictionary<string, Button> navigationButtons = new();

    private bool navigationBusy;
    private bool connectionCheckBusy;

    private readonly Panel contentHost = new()
    {
        Dock = DockStyle.Fill,
        BackColor = AppTheme.Surface,
        Margin = Padding.Empty
    };

    private readonly Label sectionTitle = new()
    {
        AutoSize = true,
        Font = new Font("Segoe UI", 20, FontStyle.Bold),
        ForeColor = AppTheme.Text,
        Margin = new Padding(0, 0, 0, 5)
    };

    private readonly Label sectionDescription = new()
    {
        AutoSize = true,
        ForeColor = AppTheme.MutedText
    };

    private readonly Button checkConnectionButton = new()
    {
        Text = "Перевірити підключення"
    };

    private readonly Label connectionStatusLabel = new()
    {
        Text = "Очікування перевірки",
        AutoSize = true,
        ForeColor = AppTheme.MutedText,
        Margin = new Padding(0, 5, 0, 0)
    };

    private readonly Label footerLabel = new()
    {
        Dock = DockStyle.Fill,
        TextAlign = ContentAlignment.MiddleLeft,
        ForeColor = AppTheme.MutedText,
        Padding = new Padding(20, 0, 10, 0)
    };

    public MainForm()
    {
        InitializeComponent();

        Text = "Meridian Hotels — керування мережею готелів";
        ClientSize = new Size(1380, 820);
        MinimumSize = new Size(1100, 720);
        StartPosition = FormStartPosition.CenterScreen;
        Font = new Font("Segoe UI", 10);
        BackColor = AppTheme.Background;

        BuildLayout();

        checkConnectionButton.Click += async (_, _) =>
            await CheckConnectionAsync(true);

        Shown += async (_, _) =>
        {
            await CheckConnectionAsync(false);
            await ShowSectionAsync("rooms");
        };
    }

    private void BuildLayout()
    {
        TableLayoutPanel shell = new()
        {
            Dock = DockStyle.Fill,
            ColumnCount = 2,
            RowCount = 1,
            Margin = Padding.Empty
        };

        shell.ColumnStyles.Add(
            new ColumnStyle(SizeType.Absolute, 220));

        shell.ColumnStyles.Add(
            new ColumnStyle(SizeType.Percent, 100));

        shell.RowStyles.Add(
            new RowStyle(SizeType.Percent, 100));

        shell.Controls.Add(BuildSidebar(), 0, 0);

        TableLayoutPanel workspace = new()
        {
            Dock = DockStyle.Fill,
            ColumnCount = 1,
            RowCount = 3,
            BackColor = AppTheme.Background,
            Margin = Padding.Empty
        };

        workspace.ColumnStyles.Add(
            new ColumnStyle(SizeType.Percent, 100));

        workspace.RowStyles.Add(
            new RowStyle(SizeType.Absolute, 110));

        workspace.RowStyles.Add(
            new RowStyle(SizeType.Percent, 100));

        workspace.RowStyles.Add(
            new RowStyle(SizeType.Absolute, 36));

        workspace.Controls.Add(BuildHeader(), 0, 0);
        workspace.Controls.Add(contentHost, 0, 1);
        workspace.Controls.Add(footerLabel, 0, 2);

        shell.Controls.Add(workspace, 1, 0);

        AddContent(roomsControl);
        AddContent(bookingsControl);
        AddContent(servicesControl);
        AddContent(paymentsControl);

        Controls.Add(shell);
    }

    private Control BuildSidebar()
    {
        TableLayoutPanel sidebar = new()
        {
            Dock = DockStyle.Fill,
            ColumnCount = 1,
            RowCount = 2,
            BackColor = AppTheme.Sidebar,
            Padding = new Padding(14, 24, 14, 14),
            Margin = Padding.Empty
        };

        sidebar.ColumnStyles.Add(
            new ColumnStyle(SizeType.Percent, 100));

        sidebar.RowStyles.Add(
            new RowStyle(SizeType.Absolute, 125));

        sidebar.RowStyles.Add(
            new RowStyle(SizeType.Percent, 100));

        TableLayoutPanel brand = new()
        {
            Dock = DockStyle.Fill,
            ColumnCount = 1,
            RowCount = 3,
            Margin = Padding.Empty
        };

        brand.ColumnStyles.Add(
            new ColumnStyle(SizeType.Percent, 100));

        brand.RowStyles.Add(new RowStyle(SizeType.Absolute, 40));
        brand.RowStyles.Add(new RowStyle(SizeType.Absolute, 28));
        brand.RowStyles.Add(new RowStyle(SizeType.Absolute, 35));

        brand.Controls.Add(new Label
        {
            Text = "MERIDIAN",
            Dock = DockStyle.Fill,
            AutoSize = false,
            AutoEllipsis = true,
            TextAlign = ContentAlignment.MiddleLeft,
            Font = new Font("Segoe UI", 15, FontStyle.Bold),
            ForeColor = Color.White,
            Margin = Padding.Empty
        }, 0, 0);

        brand.Controls.Add(new Label
        {
            Text = "H O T E L S",
            Dock = DockStyle.Fill,
            TextAlign = ContentAlignment.MiddleLeft,
            ForeColor = Color.FromArgb(166, 181, 203),
            Margin = Padding.Empty
        }, 0, 1);

        brand.Controls.Add(new Label
        {
            Text = "Керування мережею",
            Dock = DockStyle.Fill,
            AutoEllipsis = true,
            TextAlign = ContentAlignment.MiddleLeft,
            ForeColor = Color.FromArgb(166, 181, 203),
            Margin = Padding.Empty
        }, 0, 2);

        FlowLayoutPanel menu = new()
        {
            Dock = DockStyle.Fill,
            FlowDirection = FlowDirection.TopDown,
            WrapContents = false,
            AutoScroll = true,
            Margin = Padding.Empty
        };

        AddNavigation(menu, "rooms", "Номери");
        AddNavigation(menu, "bookings", "Бронювання");
        AddNavigation(menu, "services", "Послуги");
        AddNavigation(menu, "payments", "Платежі");

        sidebar.Controls.Add(brand, 0, 0);
        sidebar.Controls.Add(menu, 0, 1);

        return sidebar;
    }

    private void AddNavigation(
        FlowLayoutPanel menu,
        string key,
        string title)
    {
        Button button = new()
        {
            Text = title,
            Size = new Size(185, 46),
            TextAlign = ContentAlignment.MiddleLeft,
            Padding = new Padding(14, 0, 0, 0),
            Margin = new Padding(0, 0, 0, 8),
            FlatStyle = FlatStyle.Flat,
            BackColor = AppTheme.Sidebar,
            ForeColor = Color.White,
            Cursor = Cursors.Hand
        };

        button.FlatAppearance.BorderSize = 0;
        button.FlatAppearance.MouseOverBackColor =
            Color.FromArgb(43, 59, 83);

        button.Click += async (_, _) => await ShowSectionAsync(key);

        navigationButtons.Add(key, button);
        menu.Controls.Add(button);
    }

    private Control BuildHeader()
    {
        TableLayoutPanel header = new()
        {
            Dock = DockStyle.Fill,
            ColumnCount = 2,
            RowCount = 1,
            Padding = new Padding(20, 16, 20, 10),
            Margin = Padding.Empty
        };

        header.ColumnStyles.Add(
            new ColumnStyle(SizeType.Percent, 100));

        header.ColumnStyles.Add(
            new ColumnStyle(SizeType.AutoSize));

        FlowLayoutPanel heading = new()
        {
            Dock = DockStyle.Fill,
            FlowDirection = FlowDirection.TopDown,
            WrapContents = false
        };

        heading.Controls.Add(sectionTitle);
        heading.Controls.Add(sectionDescription);

        FlowLayoutPanel connectionPanel = new()
        {
            AutoSize = true,
            FlowDirection = FlowDirection.TopDown,
            WrapContents = false,
            Margin = Padding.Empty
        };

        AppTheme.StyleButton(checkConnectionButton);

        connectionPanel.Controls.Add(checkConnectionButton);
        connectionPanel.Controls.Add(connectionStatusLabel);

        header.Controls.Add(heading, 0, 0);
        header.Controls.Add(connectionPanel, 1, 0);

        return header;
    }

    private void AddContent(Control control)
    {
        control.Dock = DockStyle.Fill;
        control.BackColor = AppTheme.Surface;
        control.Visible = false;
        control.Margin = Padding.Empty;

        AppTheme.ApplyToContent(control);
        contentHost.Controls.Add(control);
    }

    private async Task ShowSectionAsync(string key)
    {
        if (navigationBusy)
        {
            return;
        }

        navigationBusy = true;

        foreach (Button button in navigationButtons.Values)
        {
            button.Enabled = false;
        }

        try
        {
            var section = key switch
            {
                "rooms" => (
                    Control: (Control)roomsControl,
                    Title: "Номери",
                    Description: "Доступність номерів на вибраний період"),

                "bookings" => (
                    Control: (Control)bookingsControl,
                    Title: "Бронювання",
                    Description: "Гості, дати проживання та статуси"),

                "services" => (
                    Control: (Control)servicesControl,
                    Title: "Послуги",
                    Description: "Редагування цін і доступності послуг"),

                "payments" => (
                    Control: (Control)paymentsControl,
                    Title: "Платежі",
                    Description: "Оплати за бронюваннями мережі готелів"),

                _ => throw new ArgumentOutOfRangeException(nameof(key))
            };

            sectionTitle.Text = section.Title;
            sectionDescription.Text = section.Description;

            foreach (Control control in contentHost.Controls)
            {
                control.Visible = ReferenceEquals(
                    control, section.Control);
            }

            section.Control.BringToFront();

            foreach (var pair in navigationButtons)
            {
                pair.Value.BackColor = pair.Key == key
                    ? AppTheme.Accent
                    : AppTheme.Sidebar;
            }

            switch (key)
            {
                case "rooms":
                    await roomsControl.LoadRoomsAsync();
                    break;

                case "bookings":
                    await bookingsControl.LoadBookingsAsync();
                    break;

                case "services":
                    await servicesControl.LoadServicesAsync();
                    break;

                case "payments":
                    await paymentsControl.LoadBookingsAsync();
                    break;
            }
        }
        catch (Exception ex)
        {
            MessageBox.Show(
                this,
                ex.Message,
                "Помилка відкриття розділу",
                MessageBoxButtons.OK,
                MessageBoxIcon.Error);
        }
        finally
        {
            navigationBusy = false;

            foreach (Button button in navigationButtons.Values)
            {
                button.Enabled = true;
            }
        }
    }

    private async Task CheckConnectionAsync(bool showError)
    {
        if (connectionCheckBusy)
        {
            return;
        }

        connectionCheckBusy = true;
        checkConnectionButton.Enabled = false;
        connectionStatusLabel.ForeColor = AppTheme.MutedText;
        connectionStatusLabel.Text = "Перевіряємо базу…";

        try
        {
            await Database.TestConnectionAsync();

            connectionStatusLabel.ForeColor = Color.DarkGreen;
            connectionStatusLabel.Text = "База даних доступна";

            footerLabel.Text =
                "SQL Server · localhost · HotelManagement" +
                $"   |   Перевірено о {DateTime.Now:HH:mm:ss}";
        }
        catch (Exception ex)
        {
            connectionStatusLabel.ForeColor = Color.DarkRed;
            connectionStatusLabel.Text = "База даних недоступна";

            footerLabel.Text =
                "Не вдалося підключитися. " +
                "Перевірте SQL Server і файл database.json.";

            if (showError)
            {
                MessageBox.Show(
                    this,
                    ex.Message,
                    "Помилка підключення",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Error);
            }
        }
        finally
        {
            connectionCheckBusy = false;
            checkConnectionButton.Enabled = true;
        }
    }
}