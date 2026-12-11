/*
Proyecto integrador ABD — Product
Archivo: 09_spd_product.sql
Equipo: Mario Javier Bonavides Alcalá (SPD asignado y versión inicial); Kevin Miguel García Montane (ajustes de la versión actual)

Eliminar producto mediante Production.spd_product.

Precondiciones: Producto sin referencias en inventario, historial o pedidos.
Parámetros y resultados esperados: ProductID; devuelve @Estado y @Mensaje.
Evidencia de ejecución: Notebook 01: baja válida, dependencias e ID inexistente.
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
