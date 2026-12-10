/*
Proyecto integrador ABD — Product
Archivo: 08_spu_product.sql
Equipo: Ángel

Actualizar producto mediante Production.spu_product.

Precondiciones: Producto existente y referencias opcionales válidas.
Parámetros y resultados esperados: ProductID y datos actualizables; devuelve @Estado y @Mensaje.
Evidencia de ejecución: Notebook 01: actualización correcta e ID inexistente.
*/
CREATE OR ALTER PROCEDURE Production.spu_product
    @ProductID INT,
    @Name NVARCHAR(50),
    @ProductNumber NVARCHAR(25),
    @SafetyStockLevel SMALLINT,
    @ReorderPoint SMALLINT,
    @StandardCost MONEY,
    @ListPrice MONEY,
    @DaysToManufacture INT,
    @Color NVARCHAR(15),
    @ProductSubcategoryID INT,
    @ProductModelID INT,
    @Estado INT OUTPUT,
    @Mensaje NVARCHAR(4000) OUTPUT
AS
BEGIN

    BEGIN TRY

        -- Comprobar que exista el producto
        IF NOT EXISTS (
            SELECT 1
            FROM Production.Product
            WHERE ProductID = @ProductID
        )
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'El producto no existe';
            RETURN;
        END;

        -- Validar los datos
        IF ISNULL(@Name, '') = ''
        OR ISNULL(@ProductNumber, '') = ''
        OR ISNULL(@StandardCost, -1) < 0
        OR ISNULL(@ListPrice, -1) < 0
        OR ISNULL(@SafetyStockLevel, 0) <= 0
        OR ISNULL(@ReorderPoint, 0) <= 0
        OR ISNULL(@DaysToManufacture, -1) < 0
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'Datos incorrectos';
            RETURN;
        END;

        -- Comprobar productos duplicados
        IF EXISTS (
            SELECT 1
            FROM Production.Product
            WHERE (Name = @Name
            OR ProductNumber = @ProductNumber)
            AND ProductID <> @ProductID
        )
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'El producto ya existe';
            RETURN;
        END;

        -- Validar subcategoria
        IF @ProductSubcategoryID IS NOT NULL
        AND NOT EXISTS (
            SELECT 1
            FROM Production.ProductSubcategory
            WHERE ProductSubcategoryID = @ProductSubcategoryID
        )
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'Subcategoria inexistente';
            RETURN;
        END;

        -- Validar modelo
        IF @ProductModelID IS NOT NULL
        AND NOT EXISTS (
            SELECT 1
            FROM Production.ProductModel
            WHERE ProductModelID = @ProductModelID
        )
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'Modelo inexistente';
            RETURN;
        END;

        BEGIN TRANSACTION;

        UPDATE Production.Product
        SET Name = @Name,
            ProductNumber = @ProductNumber,
            SafetyStockLevel = @SafetyStockLevel,
            ReorderPoint = @ReorderPoint,
            StandardCost = @StandardCost,
            ListPrice = @ListPrice,
            DaysToManufacture = @DaysToManufacture,
            Color = @Color,
            ProductSubcategoryID = @ProductSubcategoryID,
            ProductModelID = @ProductModelID,
            ModifiedDate = GETDATE()
        WHERE ProductID = @ProductID;

        COMMIT;

        SET @Estado = 200;
        SET @Mensaje = 'Producto actualizado correctamente';

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK;

        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();

    END CATCH;

END;
GO