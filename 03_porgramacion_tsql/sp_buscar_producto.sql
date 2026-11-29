CREATE OR ALTER PROCEDURE dbo.sp_buscar_productos
    @nombre NVARCHAR(50) = NULL,
    @id_categoria INT = NULL,
    @precio_min MONEY = NULL,
    @precio_max MONEY = NULL,
    @solo_activos BIT = 1
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        p.ProductID AS id_producto,
        p.ProductNumber AS codigo,
        p.Name AS producto,
        p.Color AS color,
        ISNULL(pc.Name, 'Sin Categoría') AS categoria,
        p.ListPrice AS precio,
        CASE 
            WHEN p.ListPrice < 50.00 THEN 'Económico'
            WHEN p.ListPrice <= 200.00 THEN 'Estándar'
            ELSE 'Premium'
        END AS clasificacion,
        ISNULL(dbo.ufnGetStock(p.ProductID), 0) AS stock,
        ROUND(CAST(p.ListPrice AS DECIMAL(12, 2)) * ISNULL(dbo.ufnGetStock(p.ProductID), 0), 2) AS valor_total,
        IIF(p.SellEndDate IS NULL AND p.DiscontinuedDate IS NULL, 1, 0) AS activo
    FROM Production.Product p
    LEFT JOIN Production.ProductSubcategory ps ON p.ProductSubcategoryID = ps.ProductSubcategoryID
    LEFT JOIN Production.ProductCategory pc ON ps.ProductCategoryID = pc.ProductCategoryID
    WHERE (@nombre IS NULL OR p.Name LIKE '%' + @nombre + '%')
      AND (@id_categoria IS NULL OR pc.ProductCategoryID = @id_categoria)
      AND (@precio_min IS NULL OR p.ListPrice >= @precio_min)
      AND (@precio_max IS NULL OR p.ListPrice <= @precio_max)
      AND (ISNULL(@solo_activos, 0) = 0 OR (p.SellEndDate IS NULL AND p.DiscontinuedDate IS NULL))
    ORDER BY p.Name ASC;
END;
GO