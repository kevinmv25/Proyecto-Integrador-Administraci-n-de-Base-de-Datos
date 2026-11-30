USE AdventureWorks2014;
GO

-- fn_CalcularEdad  (01_funciones_escalares.sql)
CREATE OR ALTER FUNCTION dbo.fn_CalcularEdad (@FechaNacimiento date)
RETURNS int
AS
BEGIN
    DECLARE @hoy date = CAST(GETDATE() AS date);
    RETURN DATEDIFF(YEAR, @FechaNacimiento, @hoy)
         - CASE WHEN DATEADD(YEAR, DATEDIFF(YEAR, @FechaNacimiento, @hoy), @FechaNacimiento) > @hoy
                THEN 1 ELSE 0 END;
END;
GO