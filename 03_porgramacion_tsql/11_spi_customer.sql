EXEC AdventureWorks2014.sys.sp_executesql N'
CREATE OR ALTER PROCEDURE dbo.spi_customer
    @PersonID INT = NULL,
    @StoreID INT = NULL,
    @TerritoryID INT = NULL,
    @CustomerID INT OUTPUT,
    @status INT OUTPUT,
    @message NVARCHAR(250) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    SET @CustomerID = NULL;
    SET @status = 400;

    IF @PersonID IS NULL AND @StoreID IS NULL
    BEGIN
        SET @message = N''Indica una persona o una tienda.'';
        RETURN;
    END;

    BEGIN TRY
        IF @PersonID IS NOT NULL
           AND NOT EXISTS (
               SELECT 1 FROM Person.Person WHERE BusinessEntityID = @PersonID
           )
        BEGIN
            SET @message = N''La persona indicada no existe.'';
            RETURN;
        END;

        IF @StoreID IS NOT NULL
           AND NOT EXISTS (
               SELECT 1 FROM Sales.Store WHERE BusinessEntityID = @StoreID
           )
        BEGIN
            SET @message = N''La tienda indicada no existe.'';
            RETURN;
        END;

        IF @TerritoryID IS NOT NULL
           AND NOT EXISTS (
               SELECT 1 FROM Sales.SalesTerritory WHERE TerritoryID = @TerritoryID
           )
        BEGIN
            SET @message = N''El territorio indicado no existe.'';
            RETURN;
        END;

        INSERT INTO Sales.Customer (PersonID, StoreID, TerritoryID)
        VALUES (@PersonID, @StoreID, @TerritoryID);

        SET @CustomerID = CONVERT(INT, SCOPE_IDENTITY());
        SET @status = 200;
        SET @message = N''Cliente registrado correctamente.'';
    END TRY
    BEGIN CATCH
        SET @status = 500;
        SET @message = LEFT(ERROR_MESSAGE(), 250);
    END CATCH;
END;';

SELECT OBJECT_ID(N'AdventureWorks2014.dbo.spi_customer', N'P') AS IdProcedimiento;
