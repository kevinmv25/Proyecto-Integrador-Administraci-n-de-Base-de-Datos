EXEC AdventureWorks2014.sys.sp_executesql N'
CREATE OR ALTER PROCEDURE dbo.sps_customer
    @CustomerID INT = NULL,
    @status INT = NULL OUTPUT,
    @message NVARCHAR(250) = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        SELECT CustomerID, PersonID, StoreID, TerritoryID, AccountNumber, ModifiedDate, CreditLimit
        FROM Sales.Customer
        WHERE @CustomerID IS NULL OR CustomerID = @CustomerID
        ORDER BY CustomerID;

        IF @@ROWCOUNT = 0 AND @CustomerID IS NOT NULL
        BEGIN
            SET @status = 400;
            SET @message = N''El cliente indicado no existe.'';
            RETURN;
        END;

        SET @status = 200;
        SET @message = N''Consulta realizada correctamente.'';
    END TRY
    BEGIN CATCH
        SET @status = 500;
        SET @message = LEFT(ERROR_MESSAGE(), 250);
    END CATCH;
END;';

SELECT OBJECT_ID(N'AdventureWorks2014.dbo.sps_customer', N'P') AS IdProcedimiento;

