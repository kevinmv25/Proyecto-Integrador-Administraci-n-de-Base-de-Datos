USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE dbo.spi_Employee
    @FirstName nvarchar(50), @LastName nvarchar(50),
    @NationalIDNumber nvarchar(15), @LoginID nvarchar(256),
    @JobTitle nvarchar(50), @BirthDate date,
    @MaritalStatus nchar(1), @Gender nchar(1), @HireDate date,
    @DepartmentID smallint, @ShiftID tinyint = 1,
    @NuevoID int OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @own bit = IIF(@@TRANCOUNT = 0, 1, 0);
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM HumanResources.Employee
                   WHERE NationalIDNumber = @NationalIDNumber OR LoginID = @LoginID)
            THROW 50001, 'Ya existe un empleado con ese NationalIDNumber o LoginID.', 1;
        IF NOT EXISTS (SELECT 1 FROM HumanResources.Department WHERE DepartmentID = @DepartmentID)
            THROW 50002, 'El departamento no existe.', 1;

        IF @own = 1 BEGIN TRAN;
        INSERT Person.BusinessEntity DEFAULT VALUES;
        SET @NuevoID = SCOPE_IDENTITY();

        INSERT Person.Person (BusinessEntityID, PersonType, FirstName, LastName)
        VALUES (@NuevoID, N'EM', @FirstName, @LastName);

        INSERT HumanResources.Employee
            (BusinessEntityID, NationalIDNumber, LoginID, JobTitle,
             BirthDate, MaritalStatus, Gender, HireDate)
        VALUES (@NuevoID, @NationalIDNumber, @LoginID, @JobTitle,
                @BirthDate, @MaritalStatus, @Gender, @HireDate);

        INSERT HumanResources.EmployeeDepartmentHistory
            (BusinessEntityID, DepartmentID, ShiftID, StartDate)
        VALUES (@NuevoID, @DepartmentID, @ShiftID, @HireDate);
        IF @own = 1 COMMIT;
    END TRY
    BEGIN CATCH
        IF @own = 1 AND @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO