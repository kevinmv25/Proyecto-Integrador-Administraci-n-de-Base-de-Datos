USE AdventureWorks2014;
GO
/* Spd_product: Implementa el procedimiento almacenado Production.spd_product 
para la eliminación controlada y atómica de registros en Production.Product.
Valida parámetros de entrada, existencia del registro, integridad referencial 
activa en tablas dependientes, antes de ejecutar el DELETE, y utiliza 
códigos de estado estandarizados (@Estado) con manejo de 
transacciones explícitas (TRY/CATCH, COMMIT/ROLLBACK)*/

IF OBJECT_ID('Production.spd_product', 'P') IS NOT NULL
    DROP PROCEDURE Production.spd_product;
GO

CREATE PROCEDURE Production.spd_product
    @ProductID INT,
    @Estado    INT OUTPUT,
    @Mensaje   NVARCHAR(500) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    /* Inicialización por defecto */
    SET @Estado = 500;
    SET @Mensaje = N'Error no controlado al procesar la solicitud.';

    /* Validación de parámetros de entrada (400 Bad Request) */
    IF @ProductID IS NULL OR @ProductID <= 0
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'Parámetro inválido: @ProductID debe ser un entero positivo mayor a cero.';
        RETURN;
    END;

    /* Validación de existencia en Production.Product (400 Bad Request) */
    IF NOT EXISTS (SELECT 1 FROM Production.Product WHERE ProductID = @ProductID)
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'No existe ningún producto registrado con el ProductID = ' + CAST(@ProductID AS NVARCHAR(20)) + N'.';
        RETURN;
    END;

    /* Validación preventiva de integridad referencial en tablas críticas (400 Conflict/FK) */
    IF EXISTS (SELECT 1 FROM Sales.SalesOrderDetail WHERE ProductID = @ProductID)
       OR EXISTS (SELECT 1 FROM Purchasing.PurchaseOrderDetail WHERE ProductID = @ProductID)
       OR EXISTS (SELECT 1 FROM Production.TransactionHistory WHERE ProductID = @ProductID)
       OR EXISTS (SELECT 1 FROM Production.WorkOrder WHERE ProductID = @ProductID)
       OR EXISTS (SELECT 1 FROM Production.ProductInventory WHERE ProductID = @ProductID)
       OR EXISTS (SELECT 1 FROM Production.BillOfMaterials WHERE ProductAssemblyID = @ProductID OR ComponentID = @ProductID)
       OR EXISTS (SELECT 1 FROM Production.ProductListPriceHistory WHERE ProductID = @ProductID)
       OR EXISTS (SELECT 1 FROM Production.ProductCostHistory WHERE ProductID = @ProductID)
       OR EXISTS (SELECT 1 FROM Sales.SpecialOfferProduct WHERE ProductID = @ProductID)
       OR EXISTS (SELECT 1 FROM Purchasing.ProductVendor WHERE ProductID = @ProductID)
       OR EXISTS (SELECT 1 FROM Production.ProductProductPhoto WHERE ProductID = @ProductID)
       OR EXISTS (SELECT 1 FROM Production.ProductReview WHERE ProductID = @ProductID)
       OR EXISTS (SELECT 1 FROM Production.ProductDocument WHERE ProductID = @ProductID)
       OR EXISTS (SELECT 1 FROM Sales.ShoppingCartItem WHERE ProductID = @ProductID)
    BEGIN
        SET @Estado = 400;
        SET @Mensaje = N'Operación denegada: El producto con ID ' + CAST(@ProductID AS NVARCHAR(20)) 
                     + N' tiene registros históricos o transaccionales asociados (integridad referencial).';
        RETURN;
    END;

    /* Ejecución atómica de eliminación */
    BEGIN TRY
        BEGIN TRANSACTION;

            DELETE FROM Production.Product
            WHERE ProductID = @ProductID;

            IF @@ROWCOUNT = 0
            BEGIN
                ROLLBACK TRANSACTION;
                SET @Estado = 400;
                SET @Mensaje = N'No se pudo eliminar el registro; es posible que haya sido modificado concurrentemente.';
                RETURN;
            END;

        COMMIT TRANSACTION;

        SET @Estado = 200;
        SET @Mensaje = N'Producto con ID ' + CAST(@ProductID AS NVARCHAR(20)) + N' eliminado correctamente.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        /* Si ocurre violación de FK por alguna dependencia adicional no listada */
        IF ERROR_NUMBER() = 547
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = N'Conflicto de clave foránea (Error 547): El producto posee dependencias activas. Detalle: ' + ERROR_MESSAGE();
        END
        ELSE
        BEGIN
            SET @Estado = 500;
            SET @Mensaje = N'Error interno del servidor (Error ' + CAST(ERROR_NUMBER() AS NVARCHAR(10)) + N'): ' + ERROR_MESSAGE();
        END
    END CATCH
END;
GO