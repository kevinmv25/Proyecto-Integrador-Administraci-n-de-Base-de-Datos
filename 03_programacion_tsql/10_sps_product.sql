/*
Proyecto integrador ABD
Archivo: 03_porgramacion_tsql/10_sps_product.sql
Equipo: - Integrante 4

Objetivo: Consultar uno o todos los productos
incluyendo su precio con IVA.

Precondiciones: Tabla Production.Product disponible
y función dbo.fn_CalcularPrecioConIVA creada.

Parámetros y resultados esperados:
ProductID como parámetro opcional.
Si es NULL, se consultan todos los productos.
Si se proporciona un ID, se consulta ese producto.

Evidencia de ejecución:
Consulta general, consulta individual y consulta
de un producto inexistente.
Estados esperados: 200 y 400.
*/

-- Autor conservado: Ángel (Integrante 4); contrato @Estado/@Mensaje OUTPUT, 200/400/500.
CREATE OR ALTER PROCEDURE Production.sps_product
    @ProductID INT = NULL,
    @Estado INT OUTPUT,
    @Mensaje NVARCHAR(4000) OUTPUT
AS
BEGIN

    BEGIN TRY

        -- Comprobar que exista el producto
        IF @ProductID IS NOT NULL
        AND NOT EXISTS (
            SELECT 1
            FROM Production.Product
            WHERE ProductID = @ProductID
        )
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'El producto no existe';
            RETURN;
        END;

        BEGIN TRANSACTION;

        SELECT
            ProductID AS Id,
            Name,
            ProductNumber,
            dbo.fn_CalcularPrecioConIVA(ListPrice)
                AS PrecioConIVA
        FROM Production.Product
        WHERE ProductID = ISNULL(@ProductID, ProductID);
        --aqui es donde si consultamos un ide nos da ese, si es null, nos da todos

        COMMIT;

        SET @Estado = 200;
        SET @Mensaje = 'Consulta realizada correctamente';

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK;

        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();

    END CATCH;

END;
GO