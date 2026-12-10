/*
Proyecto integrador ABD — Employee
Archivo: 06_sps_employee.sql
Equipo: Roa

Consultar empleados con edad calculada mediante HumanResources.sps_employee.

Precondiciones: dbo.fn_CalcularEdad creada.
Parámetros y resultados esperados: Filtros opcionales por ID, apellido y departamento; devuelve @Estado y @Mensaje.
Evidencia de ejecución: Notebook 02: consulta individual, general y sin coincidencias.
*/
USE AdventureWorks2014;
GO

DROP PROCEDURE IF EXISTS dbo.sps_Employee;
GO

CREATE OR ALTER PROCEDURE HumanResources.sps_employee
    @BusinessEntityID int          = NULL,
    @LastName         nvarchar(50) = NULL,
    @DepartmentID     smallint     = NULL,
    @Estado int OUTPUT,
    @Mensaje nvarchar(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Estado=200; SET @Mensaje=N'Consulta realizada correctamente.';
    SELECT e.BusinessEntityID, p.FirstName, p.LastName, e.NationalIDNumber,
           e.LoginID, e.JobTitle, e.BirthDate, e.MaritalStatus, e.Gender,
           e.HireDate, dbo.fn_CalcularEdad(e.BirthDate) AS Edad, d.Name AS Departamento
    FROM HumanResources.Employee e
    JOIN Person.Person p ON p.BusinessEntityID = e.BusinessEntityID
    LEFT JOIN HumanResources.EmployeeDepartmentHistory h
           ON h.BusinessEntityID = e.BusinessEntityID AND h.EndDate IS NULL
    LEFT JOIN HumanResources.Department d ON d.DepartmentID = h.DepartmentID
    WHERE (@BusinessEntityID IS NULL OR e.BusinessEntityID = @BusinessEntityID)
      AND (@LastName         IS NULL OR p.LastName LIKE @LastName + N'%')
      AND (@DepartmentID     IS NULL OR h.DepartmentID = @DepartmentID)
    ORDER BY p.LastName, p.FirstName;
END;
GO
