/* Autoría del módulo Product: Ángel; archivo de baja integrado conforme al esquema de plantilla.
*/
USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE Production.spd_product
    @ProductID int,
    @Estado int OUTPUT,
    @Mensaje nvarchar(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS(SELECT 1 FROM Production.Product WHERE ProductID=@ProductID)
        BEGIN SET @Estado=400; SET @Mensaje=N'El producto no existe.'; RETURN; END;
        IF EXISTS(SELECT 1 FROM Production.TransactionHistory WHERE ProductID=@ProductID)
           OR EXISTS(SELECT 1 FROM Production.ProductInventory WHERE ProductID=@ProductID)
           OR EXISTS(SELECT 1 FROM Sales.SalesOrderDetail WHERE ProductID=@ProductID)
        BEGIN SET @Estado=400; SET @Mensaje=N'No se elimina: el producto tiene referencias relacionadas.'; RETURN; END;
        BEGIN TRANSACTION;
        DELETE FROM Production.Product WHERE ProductID=@ProductID;
        COMMIT;
        SET @Estado=200; SET @Mensaje=N'Producto eliminado correctamente.';
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0 ROLLBACK;
        SET @Estado=500; SET @Mensaje=LEFT(ERROR_MESSAGE(),4000);
    END CATCH
END;
GO
