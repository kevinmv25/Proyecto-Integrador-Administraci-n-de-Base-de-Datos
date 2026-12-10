/*
Proyecto integrador ABD — Customer
Archivo: 13_spd_customer.sql
Equipo: Roa

Eliminar cliente mediante Sales.spd_customer.

Precondiciones: Cliente existente sin pedidos relacionados.
Parámetros y resultados esperados: CustomerID; devuelve @Estado y @Mensaje.
Evidencia de ejecución: Notebook 01: baja válida, cliente con pedidos e ID inexistente.
*/
USE AdventureWorks2014;
GO

DROP PROCEDURE IF EXISTS dbo.spd_Customer;
GO

CREATE OR ALTER PROCEDURE Sales.spd_customer
    @CustomerID int,
    @Estado int OUTPUT,
    @Mensaje nvarchar(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    SET @Estado=400; SET @Mensaje=N'Validación no superada.';
    DECLARE @own bit = IIF(@@TRANCOUNT = 0, 1, 0);
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Sales.Customer WHERE CustomerID = @CustomerID)
            BEGIN SET @Estado=400; SET @Mensaje=N'El cliente no existe.'; RETURN; END;
        IF EXISTS (SELECT 1 FROM Sales.SalesOrderHeader WHERE CustomerID = @CustomerID)
            BEGIN SET @Estado=400; SET @Mensaje=N'No se puede eliminar: el cliente tiene pedidos.'; RETURN; END;

        IF @own = 1 BEGIN TRAN;
        DELETE FROM Sales.Customer WHERE CustomerID = @CustomerID;
        IF @own = 1 COMMIT;
        SET @Estado=200; SET @Mensaje=N'Cliente eliminado correctamente.';
    END TRY
    BEGIN CATCH
        IF @own = 1 AND @@TRANCOUNT > 0 ROLLBACK;
        SET @Estado=500; SET @Mensaje=LEFT(ERROR_MESSAGE(),4000);
    END CATCH
END;
GO
