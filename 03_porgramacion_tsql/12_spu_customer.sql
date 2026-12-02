EXEC AdventureWorks2014.sys.sp_executesql N'
CREATE OR ALTER PROCEDURE dbo.spu_customer
    @CustomerID INT,
    @PersonID INT = NULL,
    @StoreID INT = NULL,
    @TerritoryID INT = NULL,
    @status INT OUTPUT,
    @message NVARCHAR(250) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    SET @status = 400;

    IF @CustomerID IS NULL
    BEGIN
        SET @message = N''Indica el ID del cliente.'';
        RETURN;
    END;

    IF @PersonID IS NULL AND @StoreID IS NULL AND @TerritoryID IS NULL
    BEGIN
        SET @message = N''Indica al menos un dato para actualizar.'';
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

        UPDATE Sales.Customer
        SET PersonID = COALESCE(@PersonID, PersonID),
            StoreID = COALESCE(@StoreID, StoreID),
            TerritoryID = COALESCE(@TerritoryID, TerritoryID),
            ModifiedDate = GETDATE()
        WHERE CustomerID = @CustomerID;

        IF @@ROWCOUNT = 0
        BEGIN
            SET @message = N''El cliente indicado no existe.'';
            RETURN;
        END;

        SET @status = 200;
        SET @message = N''Cliente actualizado correctamente.'';
    END TRY
    BEGIN CATCH
        SET @status = 500;
        SET @message = LEFT(ERROR_MESSAGE(), 250);
    END CATCH;
END;';

SELECT OBJECT_ID(N'AdventureWorks2014.dbo.spu_customer', N'P') AS IdProcedimiento;
