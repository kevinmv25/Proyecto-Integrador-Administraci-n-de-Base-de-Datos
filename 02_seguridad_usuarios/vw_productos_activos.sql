CREATE OR ALTER VIEW dbo.vw_productos_activos
AS
SELECT 
    p.ProductID AS id_producto,
    p.ProductNumber AS codigo,
    p.Name AS producto,
    p.Color AS color,
    pc.ProductCategoryID AS id_categoria,
    ISNULL(pc.Name, 'Sin Categoría') AS categoria,
    ISNULL(ps.Name, 'Sin Subcategoría') AS subcategoria,
    p.ListPrice AS precio,
    CASE 
        WHEN p.ListPrice < 50.00 THEN 'Económico'
        WHEN p.ListPrice > 50.00 AND p.ListPrice < 200.00 THEN 'Estándar'
        ELSE 'Premium'
    END AS rango_precio,
    ISNULL(dbo.ufnGetStock(p.ProductID), 0) AS stock,
    ROUND(CAST(p.ListPrice AS DECIMAL(12, 2)) * ISNULL(dbo.ufnGetStock(p.ProductID), 0), 2) AS valor_inventario,
    p.SellStartDate AS fecha_inicio_venta
FROM Production.Product p
LEFT JOIN Production.ProductSubcategory ps ON p.ProductSubcategoryID = ps.ProductSubcategoryID
LEFT JOIN Production.ProductCategory pc ON ps.ProductCategoryID = pc.ProductCategoryID
WHERE p.SellEndDate IS NULL 
  AND p.DiscontinuedDate IS NULL;
GO