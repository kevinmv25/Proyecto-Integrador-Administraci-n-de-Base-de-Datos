USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE dbo.spu_Employee
    @BusinessEntityID int,
    @FirstName nvarchar(50) = NULL, @LastName nvarchar(50) = NULL,
    @JobTitle nvarchar(50) = NULL, @MaritalStatus nchar(1) = NULL
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @own bit = IIF(@@TRANCOUNT = 0, 1, 0);
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM HumanResources.Employee WHERE BusinessEntityID = @BusinessEntityID)
            THROW 50003, 'El empleado no existe.', 1;
        IF @own = 1 BEGIN TRAN;
        UPDATE HumanResources.Employee
           SET JobTitle = ISNULL(@JobTitle, JobTitle),
               MaritalStatus = ISNULL(@MaritalStatus, MaritalStatus),
               ModifiedDate = GETDATE()
         WHERE BusinessEntityID = @BusinessEntityID;
        UPDATE Person.Person
           SET FirstName = ISNULL(@FirstName, FirstName),
               LastName = ISNULL(@LastName, LastName),
               ModifiedDate = GETDATE()
         WHERE BusinessEntityID = @BusinessEntityID;
        IF @own = 1 COMMIT;
    END TRY
    BEGIN CATCH
        IF @own = 1 AND @@TRANCOUNT > 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO