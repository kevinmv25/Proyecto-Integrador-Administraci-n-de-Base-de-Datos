USE AdventureWorks2014;
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.sp_registrar_producto
    @codigo NVARCHAR(25),
    @nombre NVARCHAR(50),
    @color NVARCHAR(15) = NULL,
    @id_subcategoria INT = NULL,
    @costo_estandar MONEY = 0.00,
    @precio MONEY,
    @stock SMALLINT = 0,
    @location_id SMALLINT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        IF NULLIF(LTRIM(RTRIM(@codigo)), '') IS NULL OR NULLIF(LTRIM(RTRIM(@nombre)), '') IS NULL
            THROW 50001, 'El código y el nombre del producto son obligatorios.', 1;

        IF ISNULL(@precio, -1) < 0 OR ISNULL(@stock, -1) < 0
            THROW 50002, 'El precio y el stock inicial no pueden ser negativos.', 1;

        IF EXISTS (SELECT 1 FROM Production.Product WHERE ProductNumber = @codigo OR Name = @nombre)
            THROW 50003, 'Ya existe un producto con ese código o nombre.', 1;

        BEGIN TRANSACTION;

        INSERT INTO Production.Product (
            Name, ProductNumber, MakeFlag, FinishedGoodsFlag, Color,
            SafetyStockLevel, ReorderPoint, StandardCost, ListPrice,
            DaysToManufacture, ProductSubcategoryID, SellStartDate, ModifiedDate
        )
        VALUES (
            @nombre, @codigo, 1, 1, @color,
            100, 75, @costo_estandar, @precio,
            1, @id_subcategoria, GETDATE(), GETDATE()
        );

        DECLARE @nuevo_id INT = SCOPE_IDENTITY();

        IF @stock > 0
        BEGIN
            INSERT INTO Production.ProductInventory (ProductID, LocationID, Shelf, Bin, Quantity, ModifiedDate)
            VALUES (@nuevo_id, @location_id, 'A', 1, @stock, GETDATE());
        END

        COMMIT TRANSACTION;

        SELECT @nuevo_id AS id_producto_creado, 'Producto registrado exitosamente.' AS mensaje;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO