USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE dbo.sps_Employee
    @BusinessEntityID int
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM HumanResources.Employee WHERE BusinessEntityID = @BusinessEntityID)
        THROW 50003, 'El empleado no existe.', 1;
    SELECT e.BusinessEntityID, p.FirstName, p.LastName, e.NationalIDNumber,
           e.LoginID, e.JobTitle, e.BirthDate, e.MaritalStatus, e.Gender, e.HireDate
    FROM HumanResources.Employee e
    JOIN Person.Person p ON p.BusinessEntityID = e.BusinessEntityID
    WHERE e.BusinessEntityID = @BusinessEntityID;
END;
GO