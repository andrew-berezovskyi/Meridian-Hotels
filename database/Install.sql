:ON ERROR EXIT
-- Run from the repository root using sqlcmd or SSMS SQLCMD mode.
-- Fresh installation only: refuse to overwrite an existing database.
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
GO
USE master;
GO
IF DB_ID(N'HotelManagement') IS NOT NULL
    THROW 51600, N'HotelManagement already exists. Installation stopped without changing it.', 1;
GO
:r database/scripts/CreateDatabase.sql
GO
:r database/scripts/CreateTables.sql
GO
:r database/scripts/CreateRelationships.sql
GO
:r database/scripts/CreateIndexes.sql
GO
:r database/scripts/CreateBookingRules.sql
GO
:r database/scripts/CreateRoomRules.sql
GO
:r database/scripts/CreateStayRules.sql
GO
:r database/scripts/CreateHotelRules.sql
GO
:r database/scripts/CreateRoomCatalogView.sql
GO
:r database/scripts/CreateRoomCatalogProcedure.sql
GO
:r database/scripts/CreateBookingPaymentSummaryProcedure.sql
GO
:r database/scripts/CreateBookingRoomCostFunction.sql
GO
:r database/scripts/CreateClientBookingsFunction.sql
GO
:r database/scripts/CreateHotelRoomSummaryCursorProcedure.sql
GO
:r database/scripts/CreateServiceDeactivationTrigger.sql
GO
:r database/scripts/InsertHotelData.sql
GO
:r database/scripts/InsertPeopleData.sql
GO
:r database/scripts/InsertBookings.sql
GO
:r database/scripts/InsertStayData.sql
GO
:r database/scripts/InsertPaymentsAndServices.sql
GO
:r database/scripts/ExpandHotelData.sql
GO
:r database/scripts/VerifyDatabase.sql
GO
:r database/SmokeTest.sql
GO
