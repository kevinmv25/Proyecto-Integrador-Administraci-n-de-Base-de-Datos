/*
Proyecto integrador ABD — Employee
Archivo: 05_spd_employee.sql
Equipo: Kevin

Marcar empleado como no vigente mediante HumanResources.spd_employee; AdventureWorks no permite borrar físicamente empleados.

Precondiciones: Empleado vigente existente.
Parámetros y resultados esperados: @BusinessEntityID; establece CurrentFlag=0 y devuelve @Estado y @Mensaje.
Evidencia de ejecución: Notebook 01: baja lógica, ID no vigente e ID inexistente.
*/
USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE HumanResources.spd_employee
    @BusinessEntityID int,
    @Estado int OUTPUT,
    @Mensaje nvarchar(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    SET @Estado=400; SET @Mensaje=N'Validación no superada.';
    DECLARE @own bit = IIF(@@TRANCOUNT = 0, 1, 0);
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM HumanResources.Employee
                       WHERE BusinessEntityID=@BusinessEntityID AND CurrentFlag=1)
        BEGIN
            IF EXISTS (SELECT 1 FROM HumanResources.Employee WHERE BusinessEntityID=@BusinessEntityID)
                SET @Mensaje=N'El empleado ya está marcado como no vigente.';
            ELSE
                SET @Mensaje=N'El empleado no existe.';
            RETURN;
        END;

        IF @own = 1 BEGIN TRANSACTION;
        UPDATE HumanResources.Employee
           SET CurrentFlag=0,
               ModifiedDate=GETDATE()
         WHERE BusinessEntityID=@BusinessEntityID AND CurrentFlag=1;

        IF @@ROWCOUNT=0
        BEGIN
            IF @own=1 AND @@TRANCOUNT>0 ROLLBACK;
            SET @Estado=400;
            SET @Mensaje=N'El empleado ya está marcado como no vigente.';
            RETURN;
        END;

        IF @own = 1 COMMIT;
        SET @Estado=200; SET @Mensaje=N'Empleado marcado como no vigente correctamente.';
    END TRY
    BEGIN CATCH
        IF @own=1 AND @@TRANCOUNT>0 ROLLBACK;
        SET @Estado=500; SET @Mensaje=LEFT(ERROR_MESSAGE(),4000);
    END CATCH
END;
GO
