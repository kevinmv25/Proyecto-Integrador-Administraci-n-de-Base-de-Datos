/*
Proyecto integrador ABD — Employee
Archivo: 05_spd_employee.sql
Equipo: Kevin

Eliminar empleado mediante HumanResources.spd_employee.

Precondiciones: Empleado existente sin dependencias que impidan la baja.
Parámetros y resultados esperados: @BusinessEntityID; devuelve @Estado y @Mensaje.
Evidencia de ejecución: Notebook 01: baja válida e ID inexistente.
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
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM HumanResources.Employee WHERE BusinessEntityID=@BusinessEntityID)
        BEGIN SET @Estado=400; SET @Mensaje=N'El empleado no existe.'; RETURN; END;
        BEGIN TRANSACTION;
        DELETE FROM HumanResources.Employee WHERE BusinessEntityID=@BusinessEntityID;
        COMMIT;
        SET @Estado=200; SET @Mensaje=N'Empleado eliminado correctamente.';
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0 ROLLBACK;
        SET @Estado=500; SET @Mensaje=LEFT(ERROR_MESSAGE(),4000);
    END CATCH
END;
GO
