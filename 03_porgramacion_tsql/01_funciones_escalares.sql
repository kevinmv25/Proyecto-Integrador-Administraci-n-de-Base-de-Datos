USE AdventureWorks2014;
GO

-------------------------------------------------------------------------------------------------------------------
-- Funcion escalar: dbo.fn_CalcularEdad
-- Calcula los anios cumplidos exactos evaluando si el cumpleanios ya paso en el anio actual.
-- Devuelve NULL si la fecha es NULL o futura.
IF OBJECT_ID('dbo.fn_CalcularEdad', 'FN') IS NOT NULL
    DROP FUNCTION dbo.fn_CalcularEdad;
GO

CREATE FUNCTION dbo.fn_CalcularEdad
(
    @FechaNacimiento DATE
)
RETURNS INT
AS
BEGIN
    DECLARE @Edad INT;
    DECLARE @Hoy DATE = CAST(GETDATE() AS DATE);

    -- Validacion de nulos o fechas futuras invalidas
    IF @FechaNacimiento IS NULL OR @FechaNacimiento > @Hoy
        RETURN NULL;

    -- Diferencia de anios ajustando si aun no llega el mes/dia de cumpleanios
    SET @Edad = DATEDIFF(YEAR, @FechaNacimiento, @Hoy)
                - CASE
                    WHEN (MONTH(@FechaNacimiento) > MONTH(@Hoy))
                      OR (MONTH(@FechaNacimiento) = MONTH(@Hoy) AND DAY(@FechaNacimiento) > DAY(@Hoy))
                    THEN 1
                    ELSE 0
                  END;

    RETURN @Edad;
END;
GO

-------------------------------------------------------------------------------------------------------------------
-- Funcion escalar: dbo.fn_CalcularPrecioConIVA
-- Aplica tasa general del 16% sobre montos monetarios no negativos.
IF OBJECT_ID('dbo.fn_CalcularPrecioConIVA', 'FN') IS NOT NULL
    DROP FUNCTION dbo.fn_CalcularPrecioConIVA;
GO

CREATE FUNCTION dbo.fn_CalcularPrecioConIVA
(
    @PrecioSinIVA MONEY
)
RETURNS DECIMAL(19, 4)
AS
BEGIN
    -- Validacion de nulos o precios negativos
    IF @PrecioSinIVA IS NULL OR @PrecioSinIVA < 0
        RETURN NULL;

    RETURN ROUND(CAST(@PrecioSinIVA AS DECIMAL(19, 4)) * 1.16, 4);
END;
GO

-------------------------------------------------------------------------------------------------------------------
-- Funcion escalar: dbo.fn_EvaluarCredito
-- Evalua el limite de credito contra el umbral corporativo de 7500.00.
IF OBJECT_ID('dbo.fn_EvaluarCredito', 'FN') IS NOT NULL
    DROP FUNCTION dbo.fn_EvaluarCredito;
GO

CREATE FUNCTION dbo.fn_EvaluarCredito
(
    @LimiteCredito MONEY
)
RETURNS VARCHAR(20)
AS
BEGIN
    IF @LimiteCredito IS NULL OR @LimiteCredito <= 0
        RETURN 'Sin límite';

    IF @LimiteCredito >= 7500.00
        RETURN 'Aprobado';

    RETURN 'Revisar';
END;
GO