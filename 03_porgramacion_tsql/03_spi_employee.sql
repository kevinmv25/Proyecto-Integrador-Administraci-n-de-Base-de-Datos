/*
Proyecto integrador ABD
Archivo: 03_porgramacion_tsql/03_spi_employee.sql
Equipo: Roa

Objeto: HumanResources.spi_employee (insertar Employee)
Relaciones: Person.BusinessEntity -> Person.Person -> HumanResources.Employee
            -> HumanResources.EmployeeDepartmentHistory (departamento inicial).

Precondiciones: AdventureWorks2014 restaurada; el departamento (@DepartmentID) existe.
Parametros y resultado esperado: datos de alta del empleado; devuelve @NuevoID.
  Esperado: Employee creado y consultable con HumanResources.sps_employee.
  Rechaza (THROW) NationalIDNumber/LoginID repetidos y departamento inexistente.
Evidencia de ejecucion: ver notebook 01 (caso valido y caso limite); pruebas dentro de
  BEGIN TRAN ... ROLLBACK (un Employee no se puede borrar: trigger dEmployee).
*/
USE AdventureWorks2014;
GO

-- Limpieza de la version anterior en dbo (ya no se usa)
DROP PROCEDURE IF EXISTS dbo.spi_Employee;
GO

CREATE OR ALTER PROCEDURE HumanResources.spi_employee
    @FirstName        nvarchar(50),
    @LastName         nvarchar(50),
    @NationalIDNumber nvarchar(15),
    @LoginID          nvarchar(256),
    @JobTitle         nvarchar(50),
    @BirthDate        date,
    @MaritalStatus    nchar(1),
    @Gender           nchar(1),
    @HireDate         date,
    @DepartmentID     smallint,
    @ShiftID          tinyint = 1,
    @NuevoID          int OUTPUT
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
