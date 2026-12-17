using HotelManagement.Desktop.Forms;
using System.Globalization;

namespace HotelManagement.Desktop;

internal static class Program
{
    [STAThread]
    private static void Main()
    {
        CultureInfo culture = CultureInfo.GetCultureInfo("uk-UA");

        CultureInfo.DefaultThreadCurrentCulture = culture;
        CultureInfo.DefaultThreadCurrentUICulture = culture;

        ApplicationConfiguration.Initialize();

        Application.Run(new MainForm());
    }
}