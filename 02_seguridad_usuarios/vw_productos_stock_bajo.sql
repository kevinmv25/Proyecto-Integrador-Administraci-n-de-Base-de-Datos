CREATE OR ALTER VIEW dbo.vw_productos_stock_bajo
AS
SELECT 
    p.ProductID AS id_producto,
    p.ProductNumber AS codigo,
    p.Name AS producto,
    ISNULL(pc.Name, 'Sin Categoría') AS categoria,
    p.ListPrice AS precio,
    ISNULL(dbo.ufnGetStock(p.ProductID), 0) AS stock,
    ROUND(CAST(p.ListPrice AS DECIMAL(12, 2)) * ISNULL(dbo.ufnGetStock(p.ProductID), 0), 2) AS valor_remanente
FROM Production.Product p
LEFT JOIN Production.ProductSubcategory ps ON p.ProductSubcategoryID = ps.ProductSubcategoryID
LEFT JOIN Production.ProductCategory pc ON ps.ProductCategoryID = pc.ProductCategoryID
WHERE p.SellEndDate IS NULL 
  AND p.DiscontinuedDate IS NULL
  AND ISNULL(dbo.ufnGetStock(p.ProductID), 0) <= 10;
GO