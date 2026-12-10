/* Autoría según historial Git: Roa y Ángel; Edgar integró vw_ClientesTerritorios.
   Integración de formato y requisitos: equipo. */
USE AdventureWorks2014;
GO

/*
vista: dbo.vw_EmpleadosDepartamento
Muestra empleados activos y su departamento/turno actual (sin historial cerrado).
*/

IF OBJECT_ID('dbo.vw_EmpleadosDepartamento', 'V') IS NOT NULL
    DROP VIEW dbo.vw_EmpleadosDepartamento;
GO

CREATE VIEW dbo.vw_EmpleadosDepartamento
AS
SELECT 
    e.BusinessEntityID AS IDEmpleado,
    p.FirstName + ' ' + ISNULL(p.MiddleName + ' ', '') + p.LastName AS NombreCompleto,
    e.JobTitle AS Puesto,
    d.DepartmentID AS IDDepartamento,
    d.Name AS Departamento,
    d.GroupName AS AreaCorporativa,
    s.Name AS Turno,
    edh.StartDate AS FechaAsignacionActual,
    e.HireDate AS FechaContratacion
FROM HumanResources.Employee AS e
INNER JOIN Person.Person AS p 
    ON e.BusinessEntityID = p.BusinessEntityID
INNER JOIN HumanResources.EmployeeDepartmentHistory AS edh 
    ON e.BusinessEntityID = edh.BusinessEntityID
INNER JOIN HumanResources.Department AS d 
    ON edh.DepartmentID = d.DepartmentID
INNER JOIN HumanResources.Shift AS s 
    ON edh.ShiftID = s.ShiftID
WHERE edh.EndDate IS NULL          -- Garantiza cardinalidad 1:1 (solo asignación vigente)
  AND e.CurrentFlag = 1;          -- Solo empleados activos
GO

/*
/*
Contribución: Ángel - Integrante 4

Objetivo: Consultar la información de las personas,
sus medios de contacto y tarjetas de crédito.

Precondiciones: Tablas de los esquemas Person
y Sales disponibles y relaciones identificadas.

Parámetros y resultados esperados:
No recibe parámetros.
Muestra el nombre, correo, teléfono, tipo de teléfono,
tipo de tarjeta, tarjeta enmascarada y año de expiración.

Se utiliza OUTER APPLY para obtener un registro
por persona y evitar múltiples combinaciones.

Evidencia de ejecución:
Consulta general de la vista, personas con tarjeta
y comparación del total de registros con el total
de personas distintas.
*/
*/

CREATE OR ALTER VIEW dbo.vw_DirectorioPersonasFinanzas
AS
SELECT
    p.BusinessEntityID AS IDPersona,
    p.PersonType AS TipoPersona,
    p.FirstName + ' ' + p.LastName AS NombreCompleto,
    ea.EmailAddress AS CorreoPrincipal,
    tel.PhoneNumber AS TelefonoPrincipal,
    tel.TipoTelefono,
    cc.CardType AS TipoTarjeta,

    CASE --funciona como la condicion de por si la persona tiene tarjeta 
        WHEN cc.CardNumber IS NOT NULL
        THEN 'XXXX-XXXX-XXXX-' + RIGHT(cc.CardNumber, 4)
        ELSE 'Sin tarjeta registrada'
    END AS TarjetaEnmascarada,

    cc.ExpYear AS AnioExpiracion

FROM Person.Person AS p

-- Obtener un correo de la persona

OUTER APPLY (
    SELECT TOP 1 e.EmailAddress
    FROM Person.EmailAddress AS e
    WHERE e.BusinessEntityID = p.BusinessEntityID
    ORDER BY e.EmailAddressID ASC
) AS ea

-- Obtener un telefono y su tipo

OUTER APPLY (
    SELECT TOP 1
        pp.PhoneNumber,
        pt.Name AS TipoTelefono
    FROM Person.PersonPhone AS pp
    INNER JOIN Person.PhoneNumberType AS pt
        ON pp.PhoneNumberTypeID = pt.PhoneNumberTypeID
    WHERE pp.BusinessEntityID = p.BusinessEntityID
    ORDER BY pp.ModifiedDate DESC,
             pp.PhoneNumber ASC,
             pp.PhoneNumberTypeID ASC
) AS tel

-- Obtener una tarjeta de la persona

OUTER APPLY (
    SELECT TOP 1
        c.CardType,
        c.CardNumber,
        c.ExpYear
    FROM Sales.PersonCreditCard AS pc
    INNER JOIN Sales.CreditCard AS c
        ON pc.CreditCardID = c.CreditCardID
    WHERE pc.BusinessEntityID = p.BusinessEntityID
    ORDER BY c.ExpYear DESC,
             c.ExpMonth DESC,
             c.CreditCardID ASC
) AS cc;
GO

/*
Vista: dbo.vw_ClientesTerritorios
Relaciona clientes (personas físicas o tiendas) con su territorio de ventas.
*/

IF OBJECT_ID('dbo.vw_ClientesTerritorios', 'V') IS NOT NULL
    DROP VIEW dbo.vw_ClientesTerritorios;
GO

CREATE VIEW dbo.vw_ClientesTerritorios
AS
SELECT 
    c.CustomerID AS IDCliente,
    c.AccountNumber AS NumeroCuenta,
    CASE 
        WHEN c.PersonID IS NOT NULL THEN 'Individual'
        WHEN c.StoreID IS NOT NULL THEN 'Tienda / Corporativo'
        ELSE 'No clasificado'
    END AS TipoCliente,
    COALESCE(p.FirstName + ' ' + p.LastName, s.Name, 'Sin nombre') AS NombreClienteOTienda,
    st.TerritoryID AS IDTerritorio,
    st.Name AS Territorio,
    st.CountryRegionCode AS CodigoPais,
    st.[Group] AS RegionGlobal
FROM Sales.Customer AS c
LEFT JOIN Person.Person AS p 
    ON c.PersonID = p.BusinessEntityID
LEFT JOIN Sales.Store AS s 
    ON c.StoreID = s.BusinessEntityID
LEFT JOIN Sales.SalesTerritory AS st 
    ON c.TerritoryID = st.TerritoryID;
GO