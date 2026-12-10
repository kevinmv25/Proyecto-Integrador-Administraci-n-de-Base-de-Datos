/*
Proyecto integrador ABD — Funciones escalares
Autores conservados: Roa (fn_CalcularEdad); Ángel (fn_CalcularPrecioConIVA);
Edgar (función de crédito, migración CreditLimit).
Contrato integrado: fn_EvaluarCredito recibe CreditLimit; >= 7500 => Aprobado;
menor o NULL => No aprobado.
*/
USE AdventureWorks2014;
GO

CREATE OR ALTER FUNCTION dbo.fn_CalcularEdad (@FechaNacimiento date)
RETURNS int
AS
BEGIN
    DECLARE @Hoy date = CONVERT(date, GETDATE());
    IF @FechaNacimiento IS NULL OR @FechaNacimiento > @Hoy RETURN NULL;
    RETURN DATEDIFF(YEAR, @FechaNacimiento, @Hoy)
        - CASE WHEN DATEADD(YEAR, DATEDIFF(YEAR, @FechaNacimiento, @Hoy), @FechaNacimiento) > @Hoy THEN 1 ELSE 0 END;
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_CalcularPrecioConIVA (@PrecioSinIVA money)
RETURNS decimal(19,4)
AS
BEGIN
    IF @PrecioSinIVA IS NULL OR @PrecioSinIVA < 0 RETURN NULL;
    RETURN ROUND(CONVERT(decimal(19,4), @PrecioSinIVA) * 1.16, 4);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_EvaluarCredito (@CreditLimit decimal(19,2))
RETURNS varchar(11)
AS
BEGIN
    RETURN CASE WHEN @CreditLimit >= 7500.00 THEN 'Aprobado' ELSE 'No aprobado' END;
END;
GO
