USE HotelManagement;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetBookingPaymentSummary
    @BookingId int,
    @PaymentCount int OUTPUT,
    @TotalPaid decimal(38, 2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        @PaymentCount = COUNT(*),
        @TotalPaid = COALESCE(SUM(Amount), 0)
    FROM dbo.Payments
    WHERE BookingId = @BookingId
      AND PaymentStatus = N'Succeeded';
END;
GO

DECLARE @Count int;
DECLARE @Total decimal(38, 2);

EXEC dbo.usp_GetBookingPaymentSummary
    @BookingId = 1,
    @PaymentCount = @Count OUTPUT,
    @TotalPaid = @Total OUTPUT;

SELECT
    @Count AS SuccessfulPaymentCount,
    @Total AS TotalPaid;