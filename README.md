# Meridian Hotels

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

[![Build and database checks](https://github.com/andrew-berezovskyi/Meridian-Hotels/actions/workflows/ci.yml/badge.svg)](https://github.com/andrew-berezovskyi/Meridian-Hotels/actions/workflows/ci.yml)

A Windows Forms desktop application backed by a Microsoft SQL Server database. The project demonstrates hotel room availability, booking searches, payment summaries, service management, and transactional tariff updates using ADO.NET.

The application is a database-programming coursework project. The interface and most original code comments are in Ukrainian. For the source and import history, see the [import notes](docs/import-notes.md).

## Features

- **Rooms:** filter by hotel and stay dates; distinguish technical readiness from availability for the selected period.
- **Bookings:** filter by hotel, status, and search text; display guests, dates, nights, and accommodation costs.
- **Payments:** display bookings and successful payment totals; retrieve the selected booking's summary through a stored procedure with output parameters.
- **Services:** load a `DataSet` through `SqlDataAdapter`, edit prices and availability in `DataGridView`, and save a batch in one transaction with checks for concurrent edits.
- **Tariffs:** update two service prices atomically and demonstrate rollback when a negative price violates a database constraint.
- **Database:** 13 related tables, foreign keys, constraints, indexes, views, functions, stored procedures, triggers, and SQL query examples.

The desktop UI focuses on querying existing bookings and demonstrates transactional updates to services and tariffs. User login and booking creation are outside its scope. Payment summaries count `Succeeded` payments before refunds.

## Requirements

| Component | Requirement |
| --- | --- |
| Operating system | Windows for the desktop application |
| SDK | .NET 10 SDK |
| IDE (optional) | Visual Studio with support for .NET 10 and the .NET desktop development workload |
| Database engine | SQL Server 2022 or later, including Developer or Express |
| SQL tooling | SQL Server Management Studio (SSMS), or Microsoft `sqlcmd` |
| Authentication | Windows authentication for the default local setup |

SSMS alone does not install the SQL Server database engine. Package restore requires access to NuGet. The project targets `net10.0-windows` and pins `Microsoft.Data.SqlClient` to 8.0.0.

## Quick start

### 1. Get the repository

```powershell
git clone https://github.com/andrew-berezovskyi/Meridian-Hotels.git
cd Meridian-Hotels
```

Alternatively, use **Code → Download ZIP** on GitHub and extract the ZIP before opening the solution.

### 2. Create the demo database

Start your SQL Server instance. From the **repository root**, run:

```powershell
.\scripts\Setup-Database.ps1 -Server 'localhost'
```

This uses `sqlcmd`, Windows authentication, and the local development certificate option. Your Windows account must be allowed to create databases.

For a named Express instance, use:

```powershell
.\scripts\Setup-Database.ps1 -Server '.\SQLEXPRESS'
```

The installer refuses to change an existing database named `HotelManagement`. It does not drop or reset it. If a new installation fails halfway through, inspect the SQL error and the partial database before retrying.

**SSMS alternative:** open `database/Install.sql`, enable **Query → SQLCMD Mode**, connect to your SQL Server, and execute the entire script. Its `:r` paths are relative to the repository root. Replace these include paths with absolute paths if your SSMS working directory differs. See [the database guide](docs/database-setup.md) for the manual file order.

### 3. Configure the connection

The default configuration is in [`src/HotelManagement.Desktop/database.json`](src/HotelManagement.Desktop/database.json):

```json
{
  "ConnectionString": "Server=localhost;Database=HotelManagement;Integrated Security=True;Encrypt=True;TrustServerCertificate=True;Connect Timeout=5"
}
```

For a different instance, change `Server`. In JSON, a backslash must be escaped: `"Server=.\\SQLEXPRESS;..."`.

For private overrides, create `database.local.json` alongside `database.json` with the same structure. The application prefers it when present. It is ignored by Git and copied to build/publish output. Do not commit passwords. `TrustServerCertificate=True` is intended for local development; use a trusted certificate and proper certificate validation for a deployed database.

### 4. Build and run

Open **`HotelManagement.slnx`** in Visual Studio, select **HotelManagement.Desktop** as the startup project, and press **F5**.

Or run from the repository root:

```powershell
dotnet restore HotelManagement.slnx
dotnet build HotelManagement.slnx --configuration Release
dotnet run --project src/HotelManagement.Desktop/HotelManagement.Desktop.csproj
```

Use **Check connection** to verify the configured SQL Server connection. The control names below are translated from the Ukrainian interface.

## Try the demo

1. Open **Rooms**, choose **Meridian Kyiv**, and set **1–15 November 2026**. Demo bookings use fixed October–November 2026 dates, so today's dates may show no booked rooms.
2. Open **Bookings** and test hotel, status, and text filters.
3. Open **Payments** and select a booking. A fresh seed has **7 successful payments totaling UAH 19,050** across all bookings.
4. Open **Services**, edit a price, and save. Refresh to read the persisted database value. Cancel edits discards local unsaved changes.
5. Open **Tariff changes**, choose two different services, and test both normal save and rollback. Refresh the services list to confirm the actual database values.

A fresh installation contains 2 hotels, 20 rooms, 6 service definitions, 12 bookings, 9 payments, and 8 ordered service records. Initial prices come from the seed scripts; manual changes made in an earlier local database are not part of this seed.

## Architecture and repository layout

The Windows Forms screens call ADO.NET repositories via `Microsoft.Data.SqlClient`. SQL Server holds the schema, rules, and demo data. The UI reads availability and booking summaries from SQL-backed queries, while service and tariff edits use transactions.

| Path | Contents |
| --- | --- |
| `HotelManagement.slnx` | Main Visual Studio solution for the desktop app |
| `src/HotelManagement.Desktop/` | Windows Forms source, resources, and default configuration |
| `src/HotelManagement.Desktop/Data/` | ADO.NET connection and repositories |
| `src/HotelManagement.Desktop/UI/` | Rooms, bookings, payments, services, and tariff screens |
| `database/Install.sql` | Ordered SQLCMD installation entry point |
| `database/SmokeTest.sql` | Assertions for fresh demo data and rollback |
| `database/scripts/` | Original SQL schema, seed data, business rules, and learning examples |
| `database/HotelManagement.slnx` | Optional SSMS query solution; open in SSMS, not for `dotnet build` |
| `scripts/Setup-Database.ps1` | Windows setup wrapper |
| `docs/` | Setup, recovery, and import notes |
| `.github/workflows/ci.yml` | Windows build and disposable SQL Server integration checks |

## Database examples and checks

The installation runs only the required schema, rules, seed, and verification scripts. Additional query examples are preserved for manual use, including joins, filtering, grouping, set operations, subqueries, CRUD, and trigger tests. See [database setup and script order](docs/database-setup.md).

`CheckRoomBooking.sql` is an earlier overlap-trigger example; the installer uses the more complete `CreateBookingRules.sql` instead. Do not run every SQL file indiscriminately.

CI restores and builds the desktop app on Windows. A separate job installs a fresh database in SQL Server 2022 and checks seed counts, output parameters, constraints, rollback, and protection against reinstalling over an existing database. This does not automate desktop UI interaction.

## Troubleshooting

- **Cannot connect:** confirm the engine is running, the instance name is correct, and your Windows account has database access. Match the setup server and `database.json` server.
- **`sqlcmd` not found:** install Microsoft's SQL command-line tools and restart the terminal, or follow the SSMS manual setup guide.
- **Database already exists:** reuse it if compatible. The installer intentionally does not overwrite it; back it up before any manual recreation.
- **Missing procedure or table:** the database setup is incomplete. Review the ordered setup guide.
- **Build cannot copy/delete an executable:** close the running app and stop debugging, then rebuild.
- **Unsupported target framework:** install the .NET 10 SDK and a compatible Visual Studio version; use the CLI if the IDE cannot open `.slnx`.
- **No booked rooms shown:** select the fixed demo dates above.

## Related project

[Hotel Kyiv Manager](https://github.com/andrew-berezovskyi/Hotel-Kyiv-Manager) is a separate hotel management project. Meridian Hotels has its own Windows Forms application, SQL Server installer, and demo data.

## Preserving your work

Source code and SQL scripts can be recovered by cloning this repository. `bin`, `obj`, `.vs`, personal IDE settings, and local connection overrides are intentionally excluded.

Back up your live SQL Server database separately before removing SQL Server data or clearing your only project copy. Follow [the recovery checklist](docs/backup-and-recovery.md). The original archives contain source artifacts. A `.bak` backup of your current database must be created separately.

## License

Andrew Berezovskyi’s original application, coursework SQL, and accompanying documentation are available under the [MIT License](LICENSE). Microsoft SQL Server and the separately installed [Microsoft.Data.SqlClient package](https://www.nuget.org/packages/Microsoft.Data.SqlClient/8.0.0) retain their own terms.
