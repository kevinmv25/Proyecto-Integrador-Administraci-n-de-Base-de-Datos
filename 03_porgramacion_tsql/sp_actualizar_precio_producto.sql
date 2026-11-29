CREATE OR ALTER PROCEDURE dbo.sp_actualizar_precio_producto
    @id_producto INT,
    @nuevo_precio MONEY
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        IF ISNULL(@nuevo_precio, 0) <= 0
            THROW 50010, 'El nuevo precio debe ser mayor a 0.', 1;

        UPDATE Production.Product
        SET ListPrice = @nuevo_precio,
            ModifiedDate = GETDATE()
        WHERE ProductID = @id_producto 
          AND SellEndDate IS NULL 
          AND DiscontinuedDate IS NULL;

        IF @@ROWCOUNT = 0
            THROW 50011, 'El producto no existe o no está activo en venta.', 1;

        SELECT @id_producto AS id_producto, @nuevo_precio AS precio_actualizado, 'Precio actualizado correctamente.' AS mensaje;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO