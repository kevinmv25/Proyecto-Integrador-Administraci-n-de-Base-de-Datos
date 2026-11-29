USE AdventureWorks2014;
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.sp_desactivar_producto
    @id_producto INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        UPDATE Production.Product
        SET SellEndDate = GETDATE(),
            ModifiedDate = GETDATE()
        WHERE ProductID = @id_producto 
          AND SellEndDate IS NULL;

        IF @@ROWCOUNT = 0
            THROW 50030, 'El producto no existe o ya se encuentra desactivado.', 1;

        SELECT @id_producto AS id_producto, 'Producto desactivado exitosamente.' AS mensaje;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO