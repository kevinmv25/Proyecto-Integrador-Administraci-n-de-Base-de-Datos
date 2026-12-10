/*
Proyecto integrador ABD — Customer
Archivo: 11_spi_customer.sql
Equipo: Edgar Reyes

Insertar cliente mediante Sales.spi_customer.

Precondiciones: Debe existir exactamente una persona o tienda indicada.
Parámetros y resultados esperados: PersonID o StoreID; devuelve CustomerID, @Estado y @Mensaje.
Evidencia de ejecución: Notebook 01: caso válido y datos inválidos.
*/
USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE Sales.spi_customer
    @PersonID int=NULL,
    @StoreID int=NULL,
    @TerritoryID int=NULL,
    @CustomerID int OUTPUT,
    @Estado int OUTPUT,
    @Mensaje nvarchar(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    SET @CustomerID=NULL; SET @Estado=400; SET @Mensaje=N'Validación no superada.';
    BEGIN TRY
        IF (@PersonID IS NULL AND @StoreID IS NULL) OR (@PersonID IS NOT NULL AND @StoreID IS NOT NULL)
        BEGIN SET @Mensaje=N'Indica exactamente una persona o una tienda.'; RETURN; END;
        IF @PersonID IS NOT NULL AND NOT EXISTS(SELECT 1 FROM Person.Person WHERE BusinessEntityID=@PersonID)
        BEGIN SET @Mensaje=N'La persona indicada no existe.'; RETURN; END;
        IF @PersonID IS NOT NULL AND EXISTS(SELECT 1 FROM Sales.Customer WHERE PersonID=@PersonID)
        BEGIN SET @Mensaje=N'La persona ya está registrada como cliente.'; RETURN; END;
        IF @StoreID IS NOT NULL AND NOT EXISTS(SELECT 1 FROM Sales.Store WHERE BusinessEntityID=@StoreID)
        BEGIN SET @Mensaje=N'La tienda indicada no existe.'; RETURN; END;
        IF @StoreID IS NOT NULL AND EXISTS(SELECT 1 FROM Sales.Customer WHERE StoreID=@StoreID)
        BEGIN SET @Mensaje=N'La tienda ya está registrada como cliente.'; RETURN; END;
        IF @TerritoryID IS NOT NULL AND NOT EXISTS(SELECT 1 FROM Sales.SalesTerritory WHERE TerritoryID=@TerritoryID)
        BEGIN SET @Mensaje=N'El territorio indicado no existe.'; RETURN; END;
        BEGIN TRANSACTION;
        INSERT Sales.Customer(PersonID,StoreID,TerritoryID) VALUES(@PersonID,@StoreID,@TerritoryID);
        SET @CustomerID=CONVERT(int,SCOPE_IDENTITY());
        COMMIT;
        SET @Estado=200; SET @Mensaje=N'Cliente registrado correctamente.';
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0 ROLLBACK;
        SET @CustomerID=NULL; SET @Estado=500; SET @Mensaje=LEFT(ERROR_MESSAGE(),4000);
    END CATCH
END;
GO
