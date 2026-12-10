/*
Proyecto integrador ABD
Archivo: 03_porgramacion_tsql/07_spi_product.sql
Equipo: No me acuerdo cual somos jajaj Integrante 4

Objetivo: Insertar un producto en Production.Product.

Precondiciones: AdventureWorks2014 disponible   

Parámetros y resultados esperados:
Nombre, número de producto, costo, precio,
inventario, días de fabricación, fecha de venta,
color, subcategoría y modelo.
Se devuelve el ID, estado y mensaje de la operación.

Evidencia de ejecución:
Prueba de inserción correcta con estado 200 y
producto duplicado con estado 400.
*/

-- Autor conservado: Ángel (Integrante 4); contrato @Estado/@Mensaje OUTPUT, 200/400/500.
CREATE OR ALTER PROCEDURE Production.spi_product
    @Name NVARCHAR(50),
    @ProductNumber NVARCHAR(25),
    @SafetyStockLevel SMALLINT,
    @ReorderPoint SMALLINT,
    @StandardCost MONEY,
    @ListPrice MONEY,
    @DaysToManufacture INT,
    @SellStartDate DATETIME,
    @Color NVARCHAR(15) = NULL,
    @ProductSubcategoryID INT = NULL,
    @ProductModelID INT = NULL,
    @ProductID INT OUTPUT,
    @Estado INT OUTPUT,
    @Mensaje NVARCHAR(4000) OUTPUT
AS
BEGIN

    SET @ProductID = NULL;

    BEGIN TRY

        -- Validar los datos
        IF ISNULL(@Name, '') = ''
        OR ISNULL(@ProductNumber, '') = ''
        OR ISNULL(@StandardCost, -1) < 0
        OR ISNULL(@ListPrice, -1) < 0
        OR ISNULL(@SafetyStockLevel, 0) <= 0
        OR ISNULL(@ReorderPoint, 0) <= 0
        OR ISNULL(@DaysToManufacture, -1) < 0
        OR @SellStartDate IS NULL
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'Datos incorrectos';
            RETURN;
        END;

        -- Comprobar si existe el producto
        IF EXISTS (
            SELECT 1
            FROM Production.Product
            WHERE Name = @Name
            OR ProductNumber = @ProductNumber
        )
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'El producto ya existe';
            RETURN;
        END;

        -- Comprobar la subcategoria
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

        -- Comprobar el modelo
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

        INSERT INTO Production.Product
        (
            Name,
            ProductNumber,
            SafetyStockLevel,
            ReorderPoint,
            StandardCost,
            ListPrice,
            DaysToManufacture,
            SellStartDate,
            Color,
            ProductSubcategoryID,
            ProductModelID
        )
        VALUES
        (
            @Name,
            @ProductNumber,
            @SafetyStockLevel,
            @ReorderPoint,
            @StandardCost,
            @ListPrice,
            @DaysToManufacture,
            @SellStartDate,
            @Color,
            @ProductSubcategoryID,
            @ProductModelID
        );

        SET @ProductID = SCOPE_IDENTITY();

        COMMIT;

        SET @Estado = 200;
        SET @Mensaje = 'Producto registrado correctamente';

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK;

        SET @ProductID = NULL;
        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();

    END CATCH;

END;
GO