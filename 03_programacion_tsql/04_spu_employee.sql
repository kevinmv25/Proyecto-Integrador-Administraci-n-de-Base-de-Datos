/*
Proyecto integrador ABD
Archivo: 03_porgramacion_tsql/04_spu_employee.sql
Equipo: Roa

Objeto: HumanResources.spu_employee (actualizar Employee)
Campos editables: FirstName, LastName (Person.Person); JobTitle, MaritalStatus
  (HumanResources.Employee). Los parametros en NULL no cambian el valor actual.

Precondiciones: Employee de prueba identificado (por ejemplo, el creado con spi_employee).
Parametros y resultado esperado: @BusinessEntityID + campos a cambiar;
  esperado: solo cambia el registro indicado. Rechaza un Employee inexistente.
Evidencia de ejecucion: ver notebook 01 (valores antes/despues, dentro de
  BEGIN TRAN ... ROLLBACK).

Autor conservado: Roa (original implementation). Contrato integrado: Estado 200/400/500 y Mensaje OUTPUT.

Autor conservado: Roa (original implementation). Contrato integrado: Estado 200/400/500 y Mensaje OUTPUT.
*/
USE AdventureWorks2014;
GO

DROP PROCEDURE IF EXISTS dbo.spu_Employee;
GO

CREATE OR ALTER PROCEDURE HumanResources.spu_employee
    @BusinessEntityID int,
    @FirstName        nvarchar(50) = NULL,
    @LastName         nvarchar(50) = NULL,
    @JobTitle         nvarchar(50) = NULL,
    @MaritalStatus    nchar(1)     = NULL,
    @Estado int OUTPUT,
    @Mensaje nvarchar(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    SET @Estado=400; SET @Mensaje=N'Validación no superada.';
    DECLARE @own bit = IIF(@@TRANCOUNT = 0, 1, 0);
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM HumanResources.Employee
                       WHERE BusinessEntityID = @BusinessEntityID)
            BEGIN SET @Estado=400; SET @Mensaje=N'El empleado no existe.'; RETURN; END;

        IF @own = 1 BEGIN TRAN;
        UPDATE HumanResources.Employee
           SET JobTitle      = ISNULL(@JobTitle, JobTitle),
               MaritalStatus = ISNULL(@MaritalStatus, MaritalStatus),
               ModifiedDate  = GETDATE()
         WHERE BusinessEntityID = @BusinessEntityID;

        UPDATE Person.Person
           SET FirstName    = ISNULL(@FirstName, FirstName),
               LastName     = ISNULL(@LastName, LastName),
               ModifiedDate = GETDATE()
         WHERE BusinessEntityID = @BusinessEntityID;
        IF @own = 1 COMMIT;
        SET @Estado=200; SET @Mensaje=N'Empleado actualizado correctamente.';
    END TRY
    BEGIN CATCH
        IF @own = 1 AND @@TRANCOUNT > 0 ROLLBACK;
        SET @Estado=500; SET @Mensaje=LEFT(ERROR_MESSAGE(),4000);
    END CATCH
END;
GO
