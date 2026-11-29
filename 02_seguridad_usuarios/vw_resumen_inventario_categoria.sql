CREATE OR ALTER VIEW dbo.vw_resumen_inventario_categoria
AS
SELECT 
    pc.ProductCategoryID AS id_categoria,
    pc.Name AS categoria,
    COUNT(DISTINCT p.ProductID) AS total_productos,
    ISNULL(SUM(dbo.ufnGetStock(p.ProductID)), 0) AS stock_total,
    ISNULL(SUM(ROUND(CAST(p.ListPrice AS DECIMAL(12, 2)) * ISNULL(dbo.ufnGetStock(p.ProductID), 0), 2)), 0.00) AS valor_total_inventario
FROM Production.ProductCategory pc
LEFT JOIN Production.ProductSubcategory ps ON pc.ProductCategoryID = ps.ProductCategoryID
LEFT JOIN Production.Product p ON ps.ProductSubcategoryID = p.ProductSubcategoryID 
    AND p.SellEndDate IS NULL 
    AND p.DiscontinuedDate IS NULL
GROUP BY 
    pc.ProductCategoryID,
    pc.Name;
GO