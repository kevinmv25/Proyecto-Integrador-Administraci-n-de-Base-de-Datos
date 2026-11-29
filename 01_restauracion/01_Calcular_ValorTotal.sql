--Calcula el valor total de un producto en inventario (precio * stock)
CREATE OR ALTER FUNCTION dbo.fn_valor_inventario (
    @precio MONEY,
    @stock INT
)
RETURNS DECIMAL(12, 2)
AS
BEGIN
    IF @precio IS NULL OR @precio < 0 OR @stock IS NULL OR @stock <= 0
        RETURN 0.00;

    RETURN ROUND(CAST(@precio AS DECIMAL(12, 2)) * @stock, 2);
END;
GO