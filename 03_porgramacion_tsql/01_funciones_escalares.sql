--Funciones escalares: dbo.fn_CalcularEdad
-- Calcula los años cumplidos exactos evaluando si el cumpleaños ya pasó en el año actual.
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

    -- Validación de nulos o fechas futuras inválidas
    IF @FechaNacimiento IS NULL OR @FechaNacimiento > @Hoy
        RETURN NULL;

    -- Cálculo de diferencia de años ajustando si aún no llega el mes/día de cumpleaños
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
/*
Contribución: Ángel - Integrante 4

Objetivo: Calcular el precio de un producto
aplicando el IVA del 16%.

Precondiciones: AdventureWorks2014 disponible
y tipo de dato monetario definido.

Parámetros y resultados esperados:
@PrecioSinIVA MONEY.
Devuelve el precio con IVA en DECIMAL(19,4).
Los precios negativos y nulos devuelven NULL.

Evidencia de ejecución:
Precio de 1000 con resultado de 1160.0000.
Pruebas adicionales de cero, NULL y valor límite.
*/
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
    -- Validación de nulos o precios negativos
    IF @PrecioSinIVA IS NULL OR @PrecioSinIVA < 0
        RETURN NULL;

    RETURN ROUND(CAST(@PrecioSinIVA AS DECIMAL(19, 4)) * 1.16, 4);
END;
GO

-------------------------------------------------------------------------------------------------------------------
--Funcion escalar: dbo.fn_EvaluarCredito
--Evalúa el límite de crédito contra el umbral corporativo de 7500.00.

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