/*
Proyecto integrador ABD
Archivo: 03_porgramacion_tsql/06_sps_employee.sql
Equipo: Roa

Objeto: HumanResources.sps_employee (consultar Employee)
Filtros (todos opcionales, se combinan con AND):
  @BusinessEntityID  coincidencia exacta
  @LastName          coincide al inicio del apellido (LIKE 'texto%')
  @DepartmentID      departamento actual (EndDate IS NULL)
  Sin filtros: devuelve todos los empleados.
  (Filtros propuestos por Roa; confirmar con el equipo si piden otros.)

Precondiciones: AdventureWorks2014 restaurada.
Parametros y resultado esperado: filtro definido; esperado: filas coincidentes.
  Sin coincidencia devuelve 0 filas (no es error).
Evidencia de ejecucion: ver notebook 01 (caso con coincidencia y caso sin coincidencia).
*/
USE AdventureWorks2014;
GO

DROP PROCEDURE IF EXISTS dbo.sps_Employee;
GO

CREATE OR ALTER PROCEDURE HumanResources.sps_employee
    @BusinessEntityID int          = NULL,
    @LastName         nvarchar(50) = NULL,
    @DepartmentID     smallint     = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.BusinessEntityID, p.FirstName, p.LastName, e.NationalIDNumber,
           e.LoginID, e.JobTitle, e.BirthDate, e.MaritalStatus, e.Gender,
           e.HireDate, d.Name AS Departamento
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
