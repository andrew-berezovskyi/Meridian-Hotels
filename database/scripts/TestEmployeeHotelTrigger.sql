USE HotelManagement;
GO

-- Стан до перевірки
SELECT EmployeeId, FullName, HotelId
FROM dbo.Employees
WHERE EmployeeId = 1;

BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE dbo.Employees
    SET HotelId = 2
    WHERE EmployeeId = 1;

    ROLLBACK TRANSACTION;

    SELECT N'Тригер не заблокував зміну. Тестову зміну скасовано.'
        AS TestResult;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    SELECT ERROR_NUMBER() AS ErrorNumber,
           ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

-- Стан після перевірки
SELECT EmployeeId, FullName, HotelId
FROM dbo.Employees
WHERE EmployeeId = 1;