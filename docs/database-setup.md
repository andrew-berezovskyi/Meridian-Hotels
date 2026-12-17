# Database setup

The application and SQL scripts target the same `HotelManagement` database. The SQL files are execution scripts, not an SSDT/DACPAC database project.

## Recommended installation

From the repository root, run `scripts/Setup-Database.ps1`. It calls `sqlcmd` with `-b -V 16` so SQL errors stop the installation. `database/Install.sql` also uses `:ON ERROR EXIT`.

The first batch refuses to proceed if the database already exists. Installation is **fresh-only**, not an incremental migration and not one transaction across all files. A failed fresh install may leave a partial database; inspect and back it up as appropriate before explicitly removing it yourself. There is no automatic destructive reset.

## Manual SSMS order

Connect to the intended engine instance. Use the session SET options at the top of `Install.sql` (especially `QUOTED_IDENTIFIER ON`, required by the filtered payment index). Run the following files from `database/scripts/` once, in order, on a new database. Stop at the first error.

| Order | File | Purpose |
| --- | --- | --- |
| 1 | `CreateDatabase.sql` | Create the database; run only if it does not exist |
| 2 | `CreateTables.sql` | Create 13 tables, primary keys, defaults, unique and check constraints |
| 3 | `CreateRelationships.sql` | Add foreign keys |
| 4 | `CreateIndexes.sql` | Add lookup and booking-period indexes |
| 5 | `CreateBookingRules.sql` | Validate overlaps, capacity, room availability, and booking history |
| 6 | `CreateRoomRules.sql` | Validate hotel room numbers and room-type changes |
| 7 | `CreateStayRules.sql` | Validate employee/check-in/cancellation rules and synchronize statuses |
| 8 | `CreateHotelRules.sql` | Protect hotel consistency for services and employees |
| 9 | `CreateRoomCatalogView.sql` | Room catalog view |
| 10 | `CreateRoomCatalogProcedure.sql` | Parameterized room catalog procedure |
| 11 | `CreateBookingPaymentSummaryProcedure.sql` | Payment count and total through output parameters |
| 12 | `CreateBookingRoomCostFunction.sql` | Accommodation-cost scalar function |
| 13 | `CreateClientBookingsFunction.sql` | Client booking table-valued function; requires the room catalog view |
| 14 | `CreateHotelRoomSummaryCursorProcedure.sql` | Educational cursor example |
| 15 | `CreateServiceDeactivationTrigger.sql` | Active-services view and soft-delete trigger with a rollback demonstration |
| 16 | `InsertHotelData.sql` | Hotels, initial room types/rooms, positions, services |
| 17 | `InsertPeopleData.sql` | Fictional clients and employees |
| 18 | `InsertBookings.sql` | 12 fixed-date bookings |
| 19 | `InsertStayData.sql` | Actions, cancellation, check-ins; triggers update booking statuses |
| 20 | `InsertPaymentsAndServices.sql` | Payments and ordered services |
| 21 | `ExpandHotelData.sql` | Meridian hotel names and 10 rooms per hotel |
| 22 | `VerifyDatabase.sql` | Counts, consistency reports, and constraint checks |

Finally run `database/SmokeTest.sql`. It throws on unexpected demo counts or payment outputs and proves that an invalid second price update rolls back the first. Its temporary price changes are rolled back.

Several object-creation scripts end with SELECT/EXEC demonstrations. Before seeding, these can correctly return empty rows or zero totals. Some verification SELECTs are reports; `SmokeTest.sql` provides explicit pass/fail assertions.

## Optional learning scripts

- `FilteringQueries.sql`, `ProjectionAndSorting.sql`, `JoinQueries.sql`, `SetOperations.sql`, `Subqueries.sql`, `GroupingQueries.sql`: read-only query examples.
- `DataModification.sql`: INSERT/UPDATE/DELETE demonstration with rollback. Rolled-back inserts can still advance identity counters.
- `TestEmployeeHotelTrigger.sql`: tests employee hotel protection inside a transaction.
- `CheckRoomBooking.sql`: earlier simple overlap trigger. Preserved for reference; excluded from installation because `CreateBookingRules.sql` installs the comprehensive booking validator.

The seed uses natural lookup keys (demo email/login, room number, date) to connect records, so callers should not assume identities follow display order. The initial services are breakfast UAH 250, laundry UAH 180, transfer UAH 600, sauna UAH 500 (unavailable), Lviv breakfast UAH 220, parking UAH 100. UI edits change these values in the live database.

## Data and scope

All supplied contacts and identifiers are demonstration values. `DEMO_NOT_A_PASSWORD_HASH` is a placeholder, not authentication implementation. The desktop app does not offer a login screen.

Room overlap checks use half-open stay periods: arrival is before departure and a new stay can start on a previous stay's departure date. Cancelled/no-show bookings do not occupy availability. Payment summaries count successful receipts, without subtracting refund amounts.
