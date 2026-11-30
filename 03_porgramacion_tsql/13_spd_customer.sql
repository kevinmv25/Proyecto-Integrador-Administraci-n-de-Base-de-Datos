USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE dbo.spd_Customer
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