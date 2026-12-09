/*
Proyecto integrador ABD
Archivo: 03_porgramacion_tsql/13_spd_customer.sql
Equipo: Roa

Objeto: Sales.spd_customer (eliminar Customer)
Dependencias revisadas: Sales.SalesOrderHeader referencia Sales.Customer. Si el cliente
  tiene pedidos se rechaza con un error controlado (THROW 50005); no se borran pedidos.

Precondiciones: Customer de prueba identificado (creado dentro de la prueba).
Parametros y resultado esperado: @CustomerID; esperado: eliminacion si no tiene
  dependencias, rechazo controlado si tiene pedidos o no existe.
Evidencia de ejecucion: ver notebook 02 (caso valido y caso con dependencia).
*/
USE AdventureWorks2014;
GO

DROP PROCEDURE IF EXISTS dbo.spd_Customer;
GO

CREATE OR ALTER PROCEDURE Sales.spd_customer
    @CustomerID int
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @own bit = IIF(@@TRANCOUNT = 0, 1, 0);
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Sales.Customer WHERE CustomerID = @CustomerID)
            THROW 50004, 'El cliente no existe.', 1;
        IF EXISTS (SELECT 1 FROM Sales.SalesOrderHeader WHERE CustomerID = @CustomerID)
            THROW 50005, 'No se puede eliminar: el cliente tiene pedidos.', 1;

        IF @own = 1 BEGIN TRAN;
        DELETE FROM Sales.Customer WHERE CustomerID = @CustomerID;
        IF @own = 1 COMMIT;
    END TRY
    BEGIN CATCH
        IF @own = 1 AND @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO
