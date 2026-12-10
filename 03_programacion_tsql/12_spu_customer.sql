/*
Proyecto integrador ABD — Customer
Archivo: 12_spu_customer.sql
Equipo: Edgar Reyes

Actualizar cliente mediante Sales.spu_customer, incluido CreditLimit.

Precondiciones: Migración V001 aplicada; cliente y referencias válidas.
Parámetros y resultados esperados: CustomerID, datos modificables y CreditLimit; devuelve @Estado y @Mensaje.
Evidencia de ejecución: Notebook 01: actualización válida, límite e ID inexistente.
*/
USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE Sales.spu_customer
    @CustomerID int,
    @PersonID int=NULL,
    @StoreID int=NULL,
    @TerritoryID int=NULL,
    @CreditLimit decimal(19,2)=NULL,
    @ActualizarCreditLimit bit=0,
    @Estado int OUTPUT,
    @Mensaje nvarchar(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    SET @Estado=400; SET @Mensaje=N'Validación no superada.';
    BEGIN TRY
        IF @CustomerID IS NULL OR NOT EXISTS(SELECT 1 FROM Sales.Customer WHERE CustomerID=@CustomerID)
        BEGIN SET @Mensaje=N'El cliente indicado no existe.'; RETURN; END;
        IF @PersonID IS NOT NULL AND NOT EXISTS(SELECT 1 FROM Person.Person WHERE BusinessEntityID=@PersonID)
        BEGIN SET @Mensaje=N'La persona indicada no existe.'; RETURN; END;
        IF @StoreID IS NOT NULL AND NOT EXISTS(SELECT 1 FROM Sales.Store WHERE BusinessEntityID=@StoreID)
        BEGIN SET @Mensaje=N'La tienda indicada no existe.'; RETURN; END;
        IF @TerritoryID IS NOT NULL AND NOT EXISTS(SELECT 1 FROM Sales.SalesTerritory WHERE TerritoryID=@TerritoryID)
        BEGIN SET @Mensaje=N'El territorio indicado no existe.'; RETURN; END;
        IF @ActualizarCreditLimit=1 AND @CreditLimit<0
        BEGIN SET @Mensaje=N'CreditLimit no puede ser negativo.'; RETURN; END;
        BEGIN TRANSACTION;
        UPDATE Sales.Customer SET PersonID=COALESCE(@PersonID,PersonID), StoreID=COALESCE(@StoreID,StoreID),
            TerritoryID=COALESCE(@TerritoryID,TerritoryID),
            CreditLimit=CASE WHEN @ActualizarCreditLimit=1 THEN @CreditLimit ELSE CreditLimit END,
            ModifiedDate=GETDATE()
        WHERE CustomerID=@CustomerID;
        COMMIT;
        SET @Estado=200; SET @Mensaje=N'Cliente actualizado correctamente.';
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0 ROLLBACK;
        SET @Estado=500; SET @Mensaje=LEFT(ERROR_MESSAGE(),4000);
    END CATCH
END;
GO
