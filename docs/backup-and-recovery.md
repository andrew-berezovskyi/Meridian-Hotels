# Backup and recovery before clearing a PC

## What GitHub preserves

This repository contains the desktop source/resources, build definition, default local connection configuration, original SQL execution scripts, demo seed data, and installation instructions. NuGet dependencies and build output can be regenerated.

It does **not** preserve your current running SQL Server database, manual price changes, new records entered outside the seed scripts, private connection overrides, or reports/screenshots that were not present in the two uploaded archives. The separate simplified `HotelManagement.Lab4` teaching app was not inside these two archives and is not included here.

## Before deleting your only local copy

1. Download or clone the repository into a different folder and confirm that it contains the source and SQL files you need.
2. Keep a separate copy of your lab reports and screenshots if you still need them.
3. If your live database contains changes you want to keep, create a **full database backup in SSMS**: right-click `HotelManagement` → Tasks → Back Up → Full. Save the resulting `.bak` outside folders you plan to clear, then copy it to independent storage. SQL Server's service account must have write access to the destination.
4. Verify the backup with SSMS Restore → Verify Backup Media, and ideally perform a test restore to a separate database. A test restore establishes recoverability more strongly than a successful backup message alone.
5. Preserve any `database.local.json` privately if it contains custom connection details. Do not upload credentials or live customer data to a public GitHub repository.

## What can be regenerated

- Project `bin/` and `obj/`: recreated by `dotnet restore` / `dotnet build`.
- `.vs/`: recreated by Visual Studio (personal IDE state will be lost).
- NuGet packages: restored from the project's package references when the package feed is reachable.

Close Visual Studio and the app before removing build caches. The uploaded ZIPs are only about 9 MB uncompressed including caches; clearing these particular project folders may free relatively little disk space.

## Restore the demo later

Install SQL Server and the .NET 10 SDK on Windows, clone this repository, run the database installer on a fresh instance/database, set the connection string, and run the desktop project. This recreates the **seed state**, not your last live database state.

To recover the latter, restore your saved `.bak` in SSMS instead of running the fresh installer, then point the application at the restored database.
