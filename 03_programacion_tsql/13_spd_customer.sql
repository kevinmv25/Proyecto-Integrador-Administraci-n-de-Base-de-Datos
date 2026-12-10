/*
Proyecto integrador ABD
Archivo: 03_porgramacion_tsql/13_spd_customer.sql
Equipo: Roa

Objeto: Sales.spd_customer (eliminar Customer)
Dependencias revisadas: Sales.SalesOrderHeader referencia Sales.Customer. Si el cliente
  tiene pedidos se rechaza con un error controlado (THROW 50005); no se borran pedidos.

Precondiciones: Customer de prueba identificado (creado dentro de la prueba).
Parametros y resultado esperado: @CustomerID; esperado: eliminacion si no tiene
  dependencias, rechazo controlado si tiene pedidos o no existe.
Evidencia de ejecucion: ver notebook 02 (caso valido y caso con dependencia).

Autor conservado: Roa (original implementation). Contrato integrado: Estado 200/400/500 y Mensaje OUTPUT.

Autor conservado: Roa (original implementation). Contrato integrado: Estado 200/400/500 y Mensaje OUTPUT.
*/
USE AdventureWorks2014;
GO

DROP PROCEDURE IF EXISTS dbo.spd_Customer;
GO

CREATE OR ALTER PROCEDURE Sales.spd_customer
    @CustomerID int,
    @Estado int OUTPUT,
    @Mensaje nvarchar(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    SET @Estado=400; SET @Mensaje=N'Validación no superada.';
    DECLARE @own bit = IIF(@@TRANCOUNT = 0, 1, 0);
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Sales.Customer WHERE CustomerID = @CustomerID)
            BEGIN SET @Estado=400; SET @Mensaje=N'El cliente no existe.'; RETURN; END;
        IF EXISTS (SELECT 1 FROM Sales.SalesOrderHeader WHERE CustomerID = @CustomerID)
            BEGIN SET @Estado=400; SET @Mensaje=N'No se puede eliminar: el cliente tiene pedidos.'; RETURN; END;

        IF @own = 1 BEGIN TRAN;
        DELETE FROM Sales.Customer WHERE CustomerID = @CustomerID;
        IF @own = 1 COMMIT;
        SET @Estado=200; SET @Mensaje=N'Cliente eliminado correctamente.';
    END TRY
    BEGIN CATCH
        IF @own = 1 AND @@TRANCOUNT > 0 ROLLBACK;
        SET @Estado=500; SET @Mensaje=LEFT(ERROR_MESSAGE(),4000);
    END CATCH
END;
GO
