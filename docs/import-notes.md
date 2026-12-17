# Import notes

The repository was assembled from `HotelManagement(3).zip` and `HotelManagementApp.zip`. The SQL files in both archives were byte-identical and are stored once in `database/scripts/`.

All 31 original SQL scripts and all desktop source/resource files were preserved. See `import-manifest.json` for source and imported SHA-256 hashes. The original desktop solution was replaced by a root solution pointing to the relocated project. The SSMS query solution/project remain in `database/`, with relative query paths and without personal saved connection metadata.

Excluded items are generated `.vs`, `bin`, and `obj` directories and the personal `.csproj.user` file. No database backup or standalone Lab4 project existed in these two archives.

Small application changes:

- `Database.cs` accepts an optional Git-ignored `database.local.json` override.
- The desktop project copies that optional configuration to build/publish output.
- `ServiceTransactionRepository.cs` checks whether the server has already ended the transaction before requesting rollback and recognizes the expected rollback demonstration only when error 547 names `CK_Services_Price`.

Added: English setup/recovery documentation, a fresh-install SQLCMD entry point, a PowerShell setup wrapper, SQL assertions, Git ignore/attributes rules, and Windows build / SQL Server integration CI.

The imported SQL files are unchanged. The default database configuration uses Windows authentication and contains no password. Demo client password-hash fields explicitly contain placeholders.
