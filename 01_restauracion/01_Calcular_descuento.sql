--Calcula el precio final aplicando porcentaje de descuento
CREATE OR ALTER FUNCTION dbo.fn_calcular_descuento (
    @precio MONEY,
    @porcentaje_descuento DECIMAL(5, 2)
)
RETURNS DECIMAL(10, 2)
AS
BEGIN
    DECLARE @precio_final DECIMAL(10, 2);

    IF @precio IS NULL OR @precio < 0
        RETURN 0.00;

    IF @porcentaje_descuento IS NULL OR @porcentaje_descuento <= 0
        SET @precio_final = CAST(@precio AS DECIMAL(10, 2));
    ELSE IF @porcentaje_descuento >= 100
        SET @precio_final = 0.00;
    ELSE
        SET @precio_final = CAST(@precio AS DECIMAL(10, 2)) - (CAST(@precio AS DECIMAL(10, 2)) * (@porcentaje_descuento / 100.0));

    RETURN ROUND(@precio_final, 2);
END;
GO