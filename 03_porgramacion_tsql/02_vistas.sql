-- vw_EmpleadosDepartamento  (02_vistas.sql)
CREATE OR ALTER VIEW dbo.vw_EmpleadosDepartamento
AS
SELECT e.BusinessEntityID, p.FirstName, p.LastName, e.JobTitle,
       d.Name AS Departamento, d.GroupName,
       dbo.fn_CalcularEdad(e.BirthDate) AS Edad
FROM HumanResources.Employee e
JOIN Person.Person p ON p.BusinessEntityID = e.BusinessEntityID
JOIN HumanResources.EmployeeDepartmentHistory h
     ON h.BusinessEntityID = e.BusinessEntityID AND h.EndDate IS NULL
JOIN HumanResources.Department d ON d.DepartmentID = h.DepartmentID;
GO