namespace HotelManagement.Desktop.UI;

public static class AppTheme
{
    public static readonly Color Background =
        Color.FromArgb(243, 246, 250);

    public static readonly Color Surface = Color.White;

    public static readonly Color Sidebar =
        Color.FromArgb(24, 36, 56);

    public static readonly Color Accent =
        Color.FromArgb(37, 99, 235);

    public static readonly Color Text =
        Color.FromArgb(30, 41, 59);

    public static readonly Color MutedText =
        Color.FromArgb(100, 116, 139);

    public static readonly Color Border =
        Color.FromArgb(218, 225, 235);

    public static void ApplyToContent(Control root)
    {
        foreach (Control control in root.Controls)
        {
            switch (control)
            {
                case DataGridView grid:
                    StyleGrid(grid);
                    break;

                case Button button:
                    StyleButton(button);
                    break;

                case GroupBox group:
                    group.ForeColor = Text;
                    group.BackColor = Surface;
                    break;

                case TextBox textBox:
                    textBox.BorderStyle = BorderStyle.FixedSingle;
                    textBox.BackColor = textBox.ReadOnly
                        ? Background
                        : Surface;
                    textBox.ForeColor = Text;
                    break;

                case ComboBox comboBox:
                    comboBox.BackColor = Surface;
                    comboBox.ForeColor = Text;
                    break;
            }

            ApplyToContent(control);
        }
    }

    public static void StyleButton(Button button)
    {
        button.AutoSize = true;
        button.MinimumSize = new Size(0, 36);
        button.Padding = new Padding(12, 5, 12, 5);
        button.FlatStyle = FlatStyle.Flat;
        button.FlatAppearance.BorderColor = Border;
        button.FlatAppearance.MouseOverBackColor =
            Color.FromArgb(235, 242, 255);
        button.BackColor = Surface;
        button.ForeColor = Text;
        button.Cursor = Cursors.Hand;
    }

    public static void StylePrimaryButton(Button button)
    {
        StyleButton(button);

        button.BackColor = Accent;
        button.ForeColor = Color.White;
        button.FlatAppearance.BorderColor = Accent;
        button.FlatAppearance.MouseOverBackColor =
            Color.FromArgb(29, 78, 216);
    }

    private static void StyleGrid(DataGridView grid)
    {
        grid.BackgroundColor = Surface;
        grid.BorderStyle = BorderStyle.None;
        grid.GridColor = Border;

        grid.EnableHeadersVisualStyles = false;
        grid.ColumnHeadersBorderStyle =
            DataGridViewHeaderBorderStyle.Single;

        grid.ColumnHeadersDefaultCellStyle.BackColor =
            Color.FromArgb(232, 238, 247);

        grid.ColumnHeadersDefaultCellStyle.ForeColor = Text;
        grid.ColumnHeadersDefaultCellStyle.SelectionBackColor =
            Color.FromArgb(232, 238, 247);

        grid.ColumnHeadersDefaultCellStyle.SelectionForeColor = Text;

        grid.DefaultCellStyle.ForeColor = Text;
        grid.DefaultCellStyle.SelectionBackColor =
            Color.FromArgb(219, 234, 254);

        grid.DefaultCellStyle.SelectionForeColor = Text;

        grid.AlternatingRowsDefaultCellStyle.BackColor =
            Color.FromArgb(248, 250, 253);

        grid.RowTemplate.Height = 36;
    }
}