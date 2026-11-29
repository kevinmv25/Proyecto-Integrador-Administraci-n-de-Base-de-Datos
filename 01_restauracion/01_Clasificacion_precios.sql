--Clasifica el precio y devuelve 'Económico', 'Estándar' o 'Premium'

CREATE OR ALTER FUNCTION dbo.fn_clasificar_precio (
    @precio MONEY
)
RETURNS VARCHAR(20)
AS
BEGIN
    DECLARE @categoria VARCHAR(20);

    IF @precio IS NULL OR @precio < 0
        SET @categoria = 'No Definido';
    ELSE IF @precio < 50.00
        SET @categoria = 'Económico';
    ELSE IF @precio > 50.00 AND @precio < 200.00
        SET @categoria = 'Estándar';
    ELSE IF @precio > 200.00
        SET @categoria = 'Premium';

    RETURN @categoria;
END;
GO