/*
Proyecto integrador ABD — Customer
Archivo: 14_sps_customer.sql
Equipo: Edgar Reyes

Consultar clientes y devolver CreditLimit y EstatusCredito mediante Sales.sps_customer.

Precondiciones: Migración V001 y dbo.fn_EvaluarCredito creadas.
Parámetros y resultados esperados: CustomerID opcional; devuelve @Estado y @Mensaje.
Evidencia de ejecución: Notebook 02: consulta individual, general, ID inexistente y valores límite de crédito.
*/
USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE Sales.sps_customer
    @CustomerID int = NULL,
    @Estado int OUTPUT,
    @Mensaje nvarchar(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF @CustomerID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Sales.Customer WHERE CustomerID = @CustomerID)
        BEGIN SET @Estado=400; SET @Mensaje=N'El cliente indicado no existe.'; RETURN; END;
        SELECT c.CustomerID AS Id, c.PersonID, c.StoreID, c.TerritoryID,
               p.FirstName, p.MiddleName, c.AccountNumber, c.CreditLimit,
               dbo.fn_EvaluarCredito(c.CreditLimit) AS EstatusCredito
        FROM Sales.Customer AS c
        LEFT JOIN Person.Person AS p ON p.BusinessEntityID=c.PersonID
        WHERE c.CustomerID=ISNULL(@CustomerID,c.CustomerID)
        ORDER BY c.CustomerID;
        SET @Estado=200; SET @Mensaje=N'Consulta realizada correctamente.';
    END TRY
    BEGIN CATCH
        SET @Estado=500; SET @Mensaje=LEFT(ERROR_MESSAGE(),4000);
    END CATCH
END;
GO
