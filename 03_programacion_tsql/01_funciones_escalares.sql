/*
Proyecto integrador ABD — Funciones escalares
Archivo: 01_funciones_escalares.sql
Equipo: Roa, Ángel y Edgar Reyes
Integración del archivo compartido: Mario Javier Bonavides Alcalá.

Incluye fn_CalcularEdad, fn_CalcularPrecioConIVA (16%) y fn_EvaluarCredito (umbral 7500).

Precondiciones: AdventureWorks2014 restaurada. Aplicar antes de vistas y procedimientos que las invocan.
Parámetros y resultados esperados: Fechas, precios y CreditLimit; devuelve edad, precio con IVA y estado de crédito.
Evidencia de ejecución: Notebook 02: fechas límite, precio y límites NULL, 7499.99, 7500 y 7500.01.
*/
USE AdventureWorks2014;
GO

/*
Proyecto integrador ABD — Función fn_CalcularEdad
Archivo: 01_funciones_escalares.sql
Autor: Carlos Alessandro Roa Vázquez

Precondiciones: fecha de nacimiento válida.
Parámetros y resultados esperados: @FechaNacimiento; edad cumplida en años.
Evidencia de ejecución: Notebook 02, casos límite de fecha.
*/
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

GO

/* Proyecto integrador ABD — fn_CalcularPrecioConIVA | Archivo: 01_funciones_escalares.sql | Autor: Ángel de Jesús Nieto Hernández */
CREATE OR ALTER FUNCTION dbo.fn_CalcularPrecioConIVA (@PrecioSinIVA money)
RETURNS decimal(19,4)
AS
BEGIN
    IF @PrecioSinIVA IS NULL OR @PrecioSinIVA < 0 RETURN NULL;
    RETURN ROUND(CONVERT(decimal(19,4), @PrecioSinIVA) * 1.16, 4);
END;
GO

/* Proyecto integrador ABD — fn_EvaluarCredito | Archivo: 01_funciones_escalares.sql | Autor: Edgar Reyes Landa */
CREATE OR ALTER FUNCTION dbo.fn_EvaluarCredito (@CreditLimit decimal(19,2))
RETURNS varchar(11)
AS
BEGIN
    RETURN CASE WHEN @CreditLimit >= 7500.00 THEN 'Aprobado' ELSE 'No aprobado' END;
END;
GO
