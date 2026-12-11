
/*
Instalación integrada de programación y seguridad.
Ejecutar conectado como sa (o con un login sysadmin) para crear los logins y configurar la base.
Configurar las contraseñas localmente; no guardarlas en Git.
Este archivo no restaura AdventureWorks ni ejecuta los notebooks.
*/
USE AdventureWorks2014;
GO

USE AdventureWorks2014;
GO
IF COL_LENGTH(N'Sales.Customer', N'CreditLimit') IS NULL
    ALTER TABLE Sales.Customer ADD CreditLimit decimal(19,2) NULL;
GO

USE AdventureWorks2014;
GO

CREATE OR ALTER FUNCTION dbo.fn_CalcularEdad (@FechaNacimiento date)
RETURNS int
AS
BEGIN
    DECLARE @Hoy date = CONVERT(date, GETDATE());
    IF @FechaNacimiento IS NULL OR @FechaNacimiento > @Hoy RETURN NULL;
    RETURN DATEDIFF(YEAR, @FechaNacimiento, @Hoy)
        - CASE WHEN DATEADD(YEAR, DATEDIFF(YEAR, @FechaNacimiento, @Hoy), @FechaNacimiento) > @Hoy THEN 1 ELSE 0 END;
END;
GO

GO

CREATE OR ALTER FUNCTION dbo.fn_CalcularPrecioConIVA (@PrecioSinIVA money)
RETURNS decimal(19,4)
AS
BEGIN
    IF @PrecioSinIVA IS NULL OR @PrecioSinIVA < 0 RETURN NULL;
    RETURN ROUND(CONVERT(decimal(19,4), @PrecioSinIVA) * 1.16, 4);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_EvaluarCredito (@CreditLimit decimal(19,2))
RETURNS varchar(11)
AS
BEGIN
    RETURN CASE WHEN @CreditLimit >= 7500.00 THEN 'Aprobado' ELSE 'No aprobado' END;
END;
GO

USE AdventureWorks2014;
GO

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
    e.HireDate AS FechaContratacion,
    dbo.fn_CalcularEdad(e.BirthDate) AS Edad
FROM HumanResources.Employee AS e
INNER JOIN Person.Person AS p 
    ON e.BusinessEntityID = p.BusinessEntityID
INNER JOIN HumanResources.EmployeeDepartmentHistory AS edh 
    ON e.BusinessEntityID = edh.BusinessEntityID
INNER JOIN HumanResources.Department AS d 
    ON edh.DepartmentID = d.DepartmentID
INNER JOIN HumanResources.Shift AS s 
    ON edh.ShiftID = s.ShiftID
WHERE edh.EndDate IS NULL          
  AND e.CurrentFlag = 1;          
GO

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

    CASE 
        WHEN cc.CardNumber IS NOT NULL
        THEN 'XXXX-XXXX-XXXX-' + RIGHT(cc.CardNumber, 4)
        ELSE 'Sin tarjeta registrada'
    END AS TarjetaEnmascarada,

    cc.ExpYear AS AnioExpiracion

FROM Person.Person AS p

OUTER APPLY (
    SELECT TOP 1 e.EmailAddress
    FROM Person.EmailAddress AS e
    WHERE e.BusinessEntityID = p.BusinessEntityID
    ORDER BY e.EmailAddressID ASC
) AS ea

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

USE AdventureWorks2014;
GO

DROP PROCEDURE IF EXISTS dbo.spi_Employee;
GO

CREATE OR ALTER PROCEDURE HumanResources.spi_employee
    @FirstName        nvarchar(50),
    @LastName         nvarchar(50),
    @NationalIDNumber nvarchar(15),
    @LoginID          nvarchar(256),
    @JobTitle         nvarchar(50),
    @BirthDate        date,
    @MaritalStatus    nchar(1),
    @Gender           nchar(1),
    @HireDate         date,
    @DepartmentID     smallint,
    @ShiftID          tinyint = 1,
    @NuevoID          int OUTPUT,
    @Estado int OUTPUT,
    @Mensaje nvarchar(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    SET @NuevoID=NULL; SET @Estado=400; SET @Mensaje=N'Validación no superada.';
    DECLARE @own bit = IIF(@@TRANCOUNT = 0, 1, 0);
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM HumanResources.Employee
                   WHERE NationalIDNumber = @NationalIDNumber OR LoginID = @LoginID)
            BEGIN SET @Estado=400; SET @Mensaje=N'NationalIDNumber o LoginID duplicado.'; RETURN; END;
        IF NOT EXISTS (SELECT 1 FROM HumanResources.Department WHERE DepartmentID = @DepartmentID)
            BEGIN SET @Estado=400; SET @Mensaje=N'El departamento no existe.'; RETURN; END;

        IF @own = 1 BEGIN TRAN;
        INSERT Person.BusinessEntity DEFAULT VALUES;
        SET @NuevoID = SCOPE_IDENTITY();

        INSERT Person.Person (BusinessEntityID, PersonType, FirstName, LastName)
        VALUES (@NuevoID, N'EM', @FirstName, @LastName);

        INSERT HumanResources.Employee
            (BusinessEntityID, NationalIDNumber, LoginID, JobTitle,
             BirthDate, MaritalStatus, Gender, HireDate)
        VALUES (@NuevoID, @NationalIDNumber, @LoginID, @JobTitle,
                @BirthDate, @MaritalStatus, @Gender, @HireDate);

        INSERT HumanResources.EmployeeDepartmentHistory
            (BusinessEntityID, DepartmentID, ShiftID, StartDate)
        VALUES (@NuevoID, @DepartmentID, @ShiftID, @HireDate);
        IF @own = 1 COMMIT;
        SET @Estado=200; SET @Mensaje=N'Empleado insertado correctamente.';
    END TRY
    BEGIN CATCH
        IF @own = 1 AND @@TRANCOUNT > 0 ROLLBACK;
        SET @Estado=500; SET @Mensaje=LEFT(ERROR_MESSAGE(),4000);
    END CATCH
END;
GO

USE AdventureWorks2014;
GO

DROP PROCEDURE IF EXISTS dbo.spu_Employee;
GO

CREATE OR ALTER PROCEDURE HumanResources.spu_employee
    @BusinessEntityID int,
    @FirstName        nvarchar(50) = NULL,
    @LastName         nvarchar(50) = NULL,
    @JobTitle         nvarchar(50) = NULL,
    @MaritalStatus    nchar(1)     = NULL,
    @Estado int OUTPUT,
    @Mensaje nvarchar(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    SET @Estado=400; SET @Mensaje=N'Validación no superada.';
    DECLARE @own bit = IIF(@@TRANCOUNT = 0, 1, 0);
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM HumanResources.Employee
                       WHERE BusinessEntityID = @BusinessEntityID)
            BEGIN SET @Estado=400; SET @Mensaje=N'El empleado no existe.'; RETURN; END;

        IF @own = 1 BEGIN TRAN;
        UPDATE HumanResources.Employee
           SET JobTitle      = ISNULL(@JobTitle, JobTitle),
               MaritalStatus = ISNULL(@MaritalStatus, MaritalStatus),
               ModifiedDate  = GETDATE()
         WHERE BusinessEntityID = @BusinessEntityID;

        UPDATE Person.Person
           SET FirstName    = ISNULL(@FirstName, FirstName),
               LastName     = ISNULL(@LastName, LastName),
               ModifiedDate = GETDATE()
         WHERE BusinessEntityID = @BusinessEntityID;
        IF @own = 1 COMMIT;
        SET @Estado=200; SET @Mensaje=N'Empleado actualizado correctamente.';
    END TRY
    BEGIN CATCH
        IF @own = 1 AND @@TRANCOUNT > 0 ROLLBACK;
        SET @Estado=500; SET @Mensaje=LEFT(ERROR_MESSAGE(),4000);
    END CATCH
END;
GO

USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE HumanResources.spd_employee
    @BusinessEntityID int,
    @Estado int OUTPUT,
    @Mensaje nvarchar(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    SET @Estado=400; SET @Mensaje=N'Validación no superada.';
    DECLARE @own bit = IIF(@@TRANCOUNT = 0, 1, 0);
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM HumanResources.Employee
                       WHERE BusinessEntityID=@BusinessEntityID AND CurrentFlag=1)
        BEGIN
            IF EXISTS (SELECT 1 FROM HumanResources.Employee WHERE BusinessEntityID=@BusinessEntityID)
                SET @Mensaje=N'El empleado ya está marcado como no vigente.';
            ELSE
                SET @Mensaje=N'El empleado no existe.';
            RETURN;
        END;

        IF @own = 1 BEGIN TRANSACTION;
        UPDATE HumanResources.Employee
           SET CurrentFlag=0,
               ModifiedDate=GETDATE()
         WHERE BusinessEntityID=@BusinessEntityID AND CurrentFlag=1;

        IF @@ROWCOUNT=0
        BEGIN
            IF @own=1 AND @@TRANCOUNT>0 ROLLBACK;
            SET @Estado=400;
            SET @Mensaje=N'El empleado ya está marcado como no vigente.';
            RETURN;
        END;

        IF @own = 1 COMMIT;
        SET @Estado=200; SET @Mensaje=N'Empleado marcado como no vigente correctamente.';
    END TRY
    BEGIN CATCH
        IF @own=1 AND @@TRANCOUNT>0 ROLLBACK;
        SET @Estado=500; SET @Mensaje=LEFT(ERROR_MESSAGE(),4000);
    END CATCH
END;
GO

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

CREATE OR ALTER PROCEDURE Production.spi_product
    @Name NVARCHAR(50),
    @ProductNumber NVARCHAR(25),
    @SafetyStockLevel SMALLINT,
    @ReorderPoint SMALLINT,
    @StandardCost MONEY,
    @ListPrice MONEY,
    @DaysToManufacture INT,
    @SellStartDate DATETIME,
    @Color NVARCHAR(15) = NULL,
    @ProductSubcategoryID INT = NULL,
    @ProductModelID INT = NULL,
    @ProductID INT OUTPUT,
    @Estado INT OUTPUT,
    @Mensaje NVARCHAR(4000) OUTPUT
AS
BEGIN

    SET @ProductID = NULL;

    BEGIN TRY

        IF ISNULL(@Name, '') = ''
        OR ISNULL(@ProductNumber, '') = ''
        OR ISNULL(@StandardCost, -1) < 0
        OR ISNULL(@ListPrice, -1) < 0
        OR ISNULL(@SafetyStockLevel, 0) <= 0
        OR ISNULL(@ReorderPoint, 0) <= 0
        OR ISNULL(@DaysToManufacture, -1) < 0
        OR @SellStartDate IS NULL
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'Datos incorrectos';
            RETURN;
        END;

        IF EXISTS (
            SELECT 1
            FROM Production.Product
            WHERE Name = @Name
            OR ProductNumber = @ProductNumber
        )
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'El producto ya existe';
            RETURN;
        END;

        IF @ProductSubcategoryID IS NOT NULL
        AND NOT EXISTS (
            SELECT 1
            FROM Production.ProductSubcategory
            WHERE ProductSubcategoryID = @ProductSubcategoryID
        )
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'Subcategoria inexistente';
            RETURN;
        END;

        IF @ProductModelID IS NOT NULL
        AND NOT EXISTS (
            SELECT 1
            FROM Production.ProductModel
            WHERE ProductModelID = @ProductModelID
        )
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'Modelo inexistente';
            RETURN;
        END;

        BEGIN TRANSACTION;

        INSERT INTO Production.Product
        (
            Name,
            ProductNumber,
            SafetyStockLevel,
            ReorderPoint,
            StandardCost,
            ListPrice,
            DaysToManufacture,
            SellStartDate,
            Color,
            ProductSubcategoryID,
            ProductModelID
        )
        VALUES
        (
            @Name,
            @ProductNumber,
            @SafetyStockLevel,
            @ReorderPoint,
            @StandardCost,
            @ListPrice,
            @DaysToManufacture,
            @SellStartDate,
            @Color,
            @ProductSubcategoryID,
            @ProductModelID
        );

        SET @ProductID = SCOPE_IDENTITY();

        COMMIT;

        SET @Estado = 200;
        SET @Mensaje = 'Producto registrado correctamente';

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK;

        SET @ProductID = NULL;
        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();

    END CATCH;

END;
GO

CREATE OR ALTER PROCEDURE Production.spu_product
    @ProductID INT,
    @Name NVARCHAR(50),
    @ProductNumber NVARCHAR(25),
    @SafetyStockLevel SMALLINT,
    @ReorderPoint SMALLINT,
    @StandardCost MONEY,
    @ListPrice MONEY,
    @DaysToManufacture INT,
    @Color NVARCHAR(15),
    @ProductSubcategoryID INT,
    @ProductModelID INT,
    @Estado INT OUTPUT,
    @Mensaje NVARCHAR(4000) OUTPUT
AS
BEGIN

    BEGIN TRY

        IF NOT EXISTS (
            SELECT 1
            FROM Production.Product
            WHERE ProductID = @ProductID
        )
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'El producto no existe';
            RETURN;
        END;

        IF ISNULL(@Name, '') = ''
        OR ISNULL(@ProductNumber, '') = ''
        OR ISNULL(@StandardCost, -1) < 0
        OR ISNULL(@ListPrice, -1) < 0
        OR ISNULL(@SafetyStockLevel, 0) <= 0
        OR ISNULL(@ReorderPoint, 0) <= 0
        OR ISNULL(@DaysToManufacture, -1) < 0
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'Datos incorrectos';
            RETURN;
        END;

        IF EXISTS (
            SELECT 1
            FROM Production.Product
            WHERE (Name = @Name
            OR ProductNumber = @ProductNumber)
            AND ProductID <> @ProductID
        )
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'El producto ya existe';
            RETURN;
        END;

        IF @ProductSubcategoryID IS NOT NULL
        AND NOT EXISTS (
            SELECT 1
            FROM Production.ProductSubcategory
            WHERE ProductSubcategoryID = @ProductSubcategoryID
        )
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'Subcategoria inexistente';
            RETURN;
        END;

        IF @ProductModelID IS NOT NULL
        AND NOT EXISTS (
            SELECT 1
            FROM Production.ProductModel
            WHERE ProductModelID = @ProductModelID
        )
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'Modelo inexistente';
            RETURN;
        END;

        BEGIN TRANSACTION;

        UPDATE Production.Product
        SET Name = @Name,
            ProductNumber = @ProductNumber,
            SafetyStockLevel = @SafetyStockLevel,
            ReorderPoint = @ReorderPoint,
            StandardCost = @StandardCost,
            ListPrice = @ListPrice,
            DaysToManufacture = @DaysToManufacture,
            Color = @Color,
            ProductSubcategoryID = @ProductSubcategoryID,
            ProductModelID = @ProductModelID,
            ModifiedDate = GETDATE()
        WHERE ProductID = @ProductID;

        COMMIT;

        SET @Estado = 200;
        SET @Mensaje = 'Producto actualizado correctamente';

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK;

        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();

    END CATCH;

END;
GO

USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE Production.spd_product
    @ProductID int,
    @Estado int OUTPUT,
    @Mensaje nvarchar(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRY
        IF NOT EXISTS(SELECT 1 FROM Production.Product WHERE ProductID=@ProductID)
        BEGIN SET @Estado=400; SET @Mensaje=N'El producto no existe.'; RETURN; END;
        IF EXISTS(SELECT 1 FROM Production.TransactionHistory WHERE ProductID=@ProductID)
           OR EXISTS(SELECT 1 FROM Production.ProductInventory WHERE ProductID=@ProductID)
           OR EXISTS(SELECT 1 FROM Sales.SalesOrderDetail WHERE ProductID=@ProductID)
        BEGIN SET @Estado=400; SET @Mensaje=N'No se elimina: el producto tiene referencias relacionadas.'; RETURN; END;
        BEGIN TRANSACTION;
        DELETE FROM Production.Product WHERE ProductID=@ProductID;
        COMMIT;
        SET @Estado=200; SET @Mensaje=N'Producto eliminado correctamente.';
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0 ROLLBACK;
        SET @Estado=500; SET @Mensaje=LEFT(ERROR_MESSAGE(),4000);
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE Production.sps_product
    @ProductID INT = NULL,
    @Estado INT OUTPUT,
    @Mensaje NVARCHAR(4000) OUTPUT
AS
BEGIN

    BEGIN TRY

        IF @ProductID IS NOT NULL
        AND NOT EXISTS (
            SELECT 1
            FROM Production.Product
            WHERE ProductID = @ProductID
        )
        BEGIN
            SET @Estado = 400;
            SET @Mensaje = 'El producto no existe';
            RETURN;
        END;

        BEGIN TRANSACTION;

        SELECT
            ProductID AS Id,
            Name,
            ProductNumber,
            dbo.fn_CalcularPrecioConIVA(ListPrice)
                AS PrecioConIVA
        FROM Production.Product
        WHERE ProductID = ISNULL(@ProductID, ProductID);

        COMMIT;

        SET @Estado = 200;
        SET @Mensaje = 'Consulta realizada correctamente';

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK;

        SET @Estado = 500;
        SET @Mensaje = ERROR_MESSAGE();

    END CATCH;

END;
GO

USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE Sales.spi_customer
    @PersonID int=NULL,
    @StoreID int=NULL,
    @TerritoryID int=NULL,
    @CustomerID int OUTPUT,
    @Estado int OUTPUT,
    @Mensaje nvarchar(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    SET @CustomerID=NULL; SET @Estado=400; SET @Mensaje=N'Validación no superada.';
    BEGIN TRY
        IF (@PersonID IS NULL AND @StoreID IS NULL) OR (@PersonID IS NOT NULL AND @StoreID IS NOT NULL)
        BEGIN SET @Mensaje=N'Indica exactamente una persona o una tienda.'; RETURN; END;
        IF @PersonID IS NOT NULL AND NOT EXISTS(SELECT 1 FROM Person.Person WHERE BusinessEntityID=@PersonID)
        BEGIN SET @Mensaje=N'La persona indicada no existe.'; RETURN; END;
        IF @PersonID IS NOT NULL AND EXISTS(SELECT 1 FROM Sales.Customer WHERE PersonID=@PersonID)
        BEGIN SET @Mensaje=N'La persona ya está registrada como cliente.'; RETURN; END;
        IF @StoreID IS NOT NULL AND NOT EXISTS(SELECT 1 FROM Sales.Store WHERE BusinessEntityID=@StoreID)
        BEGIN SET @Mensaje=N'La tienda indicada no existe.'; RETURN; END;
        IF @StoreID IS NOT NULL AND EXISTS(SELECT 1 FROM Sales.Customer WHERE StoreID=@StoreID)
        BEGIN SET @Mensaje=N'La tienda ya está registrada como cliente.'; RETURN; END;
        IF @TerritoryID IS NOT NULL AND NOT EXISTS(SELECT 1 FROM Sales.SalesTerritory WHERE TerritoryID=@TerritoryID)
        BEGIN SET @Mensaje=N'El territorio indicado no existe.'; RETURN; END;
        BEGIN TRANSACTION;
        INSERT Sales.Customer(PersonID,StoreID,TerritoryID) VALUES(@PersonID,@StoreID,@TerritoryID);
        SET @CustomerID=CONVERT(int,SCOPE_IDENTITY());
        COMMIT;
        SET @Estado=200; SET @Mensaje=N'Cliente registrado correctamente.';
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0 ROLLBACK;
        SET @CustomerID=NULL; SET @Estado=500; SET @Mensaje=LEFT(ERROR_MESSAGE(),4000);
    END CATCH
END;
GO

USE AdventureWorks2014;
GO
CREATE OR ALTER PROCEDURE Sales.spu_customer
    @CustomerID int,
    @PersonID int=NULL,
    @StoreID int=NULL,
    @TerritoryID int=NULL,
    @CreditLimit decimal(19,2)=NULL,
    @ActualizarCreditLimit bit=0,
    @Estado int OUTPUT,
    @Mensaje nvarchar(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    SET @Estado=400; SET @Mensaje=N'Validación no superada.';
    BEGIN TRY
        IF @CustomerID IS NULL OR NOT EXISTS(SELECT 1 FROM Sales.Customer WHERE CustomerID=@CustomerID)
        BEGIN SET @Mensaje=N'El cliente indicado no existe.'; RETURN; END;
        IF @PersonID IS NOT NULL AND NOT EXISTS(SELECT 1 FROM Person.Person WHERE BusinessEntityID=@PersonID)
        BEGIN SET @Mensaje=N'La persona indicada no existe.'; RETURN; END;
        IF @StoreID IS NOT NULL AND NOT EXISTS(SELECT 1 FROM Sales.Store WHERE BusinessEntityID=@StoreID)
        BEGIN SET @Mensaje=N'La tienda indicada no existe.'; RETURN; END;
        IF @TerritoryID IS NOT NULL AND NOT EXISTS(SELECT 1 FROM Sales.SalesTerritory WHERE TerritoryID=@TerritoryID)
        BEGIN SET @Mensaje=N'El territorio indicado no existe.'; RETURN; END;
        IF @ActualizarCreditLimit=1 AND @CreditLimit<0
        BEGIN SET @Mensaje=N'CreditLimit no puede ser negativo.'; RETURN; END;
        BEGIN TRANSACTION;
        UPDATE Sales.Customer SET PersonID=COALESCE(@PersonID,PersonID), StoreID=COALESCE(@StoreID,StoreID),
            TerritoryID=COALESCE(@TerritoryID,TerritoryID),
            CreditLimit=CASE WHEN @ActualizarCreditLimit=1 THEN @CreditLimit ELSE CreditLimit END,
            ModifiedDate=GETDATE()
        WHERE CustomerID=@CustomerID;
        COMMIT;
        SET @Estado=200; SET @Mensaje=N'Cliente actualizado correctamente.';
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0 ROLLBACK;
        SET @Estado=500; SET @Mensaje=LEFT(ERROR_MESSAGE(),4000);
    END CATCH
END;
GO

USE AdventureWorks2014;
GO

DROP PROCEDURE IF EXISTS dbo.spd_Customer;
GO

CREATE OR ALTER PROCEDURE Sales.spd_customer
    @CustomerID int,
    @Estado int OUTPUT,
    @Mensaje nvarchar(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    SET @Estado=400; SET @Mensaje=N'Validación no superada.';
    DECLARE @own bit = IIF(@@TRANCOUNT = 0, 1, 0);
    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM Sales.Customer WHERE CustomerID = @CustomerID)
            BEGIN SET @Estado=400; SET @Mensaje=N'El cliente no existe.'; RETURN; END;
        IF EXISTS (SELECT 1 FROM Sales.SalesOrderHeader WHERE CustomerID = @CustomerID)
            BEGIN SET @Estado=400; SET @Mensaje=N'No se puede eliminar: el cliente tiene pedidos.'; RETURN; END;

        IF @own = 1 BEGIN TRAN;
        DELETE FROM Sales.Customer WHERE CustomerID = @CustomerID;
        IF @own = 1 COMMIT;
        SET @Estado=200; SET @Mensaje=N'Cliente eliminado correctamente.';
    END TRY
    BEGIN CATCH
        IF @own = 1 AND @@TRANCOUNT > 0 ROLLBACK;
        SET @Estado=500; SET @Mensaje=LEFT(ERROR_MESSAGE(),4000);
    END CATCH
END;
GO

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

USE master;
GO
DECLARE @PwdAdmin nvarchar(128)=N'CONFIGURE_LOCAL_1';
DECLARE @PwdRH nvarchar(128)=N'CONFIGURE_LOCAL_2';
DECLARE @PwdProd nvarchar(128)=N'CONFIGURE_LOCAL_3';
DECLARE @PwdVentas nvarchar(128)=N'CONFIGURE_LOCAL_4';
DECLARE @PwdBackup nvarchar(128)=N'CONFIGURE_LOCAL_5';
IF @PwdAdmin LIKE N'CONFIGURE_%' OR @PwdRH LIKE N'CONFIGURE_%' OR @PwdProd LIKE N'CONFIGURE_%' OR @PwdVentas LIKE N'CONFIGURE_%' OR @PwdBackup LIKE N'CONFIGURE_%'
   OR LEN(@PwdAdmin)<12 OR LEN(@PwdRH)<12 OR LEN(@PwdProd)<12 OR LEN(@PwdVentas)<12 OR LEN(@PwdBackup)<12
    PRINT N'Seguridad omitida: reemplace los cinco marcadores por contraseñas únicas de al menos 12 caracteres y vuelva a ejecutar el instalador.';
ELSE
BEGIN
    DECLARE @sql nvarchar(max)=N'';
    IF SUSER_ID(N'aw_admin') IS NULL BEGIN SET @sql=N'CREATE LOGIN aw_admin WITH PASSWORD='+NCHAR(39)+REPLACE(@PwdAdmin,NCHAR(39),NCHAR(39)+NCHAR(39))+NCHAR(39)+N', CHECK_POLICY=ON;'; EXEC(@sql); END;
    IF SUSER_ID(N'aw_rh') IS NULL BEGIN SET @sql=N'CREATE LOGIN aw_rh WITH PASSWORD='+NCHAR(39)+REPLACE(@PwdRH,NCHAR(39),NCHAR(39)+NCHAR(39))+NCHAR(39)+N', CHECK_POLICY=ON;'; EXEC(@sql); END;
    IF SUSER_ID(N'aw_produccion') IS NULL BEGIN SET @sql=N'CREATE LOGIN aw_produccion WITH PASSWORD='+NCHAR(39)+REPLACE(@PwdProd,NCHAR(39),NCHAR(39)+NCHAR(39))+NCHAR(39)+N', CHECK_POLICY=ON;'; EXEC(@sql); END;
    IF SUSER_ID(N'aw_ventas') IS NULL BEGIN SET @sql=N'CREATE LOGIN aw_ventas WITH PASSWORD='+NCHAR(39)+REPLACE(@PwdVentas,NCHAR(39),NCHAR(39)+NCHAR(39))+NCHAR(39)+N', CHECK_POLICY=ON;'; EXEC(@sql); END;
    IF SUSER_ID(N'aw_respaldos') IS NULL BEGIN SET @sql=N'CREATE LOGIN aw_respaldos WITH PASSWORD='+NCHAR(39)+REPLACE(@PwdBackup,NCHAR(39),NCHAR(39)+NCHAR(39))+NCHAR(39)+N', CHECK_POLICY=ON;'; EXEC(@sql); END;
END;
GO
USE AdventureWorks2014;
GO
IF SUSER_ID(N'aw_admin') IS NULL OR SUSER_ID(N'aw_rh') IS NULL OR SUSER_ID(N'aw_produccion') IS NULL OR SUSER_ID(N'aw_ventas') IS NULL OR SUSER_ID(N'aw_respaldos') IS NULL
    PRINT N'Usuarios, roles y permisos omitidos porque faltan logins. Corrija las contraseñas y vuelva a ejecutar el instalador.';
ELSE
BEGIN
    IF USER_ID(N'aw_admin') IS NULL CREATE USER aw_admin FOR LOGIN aw_admin;
    IF USER_ID(N'aw_rh') IS NULL CREATE USER aw_rh FOR LOGIN aw_rh;
    IF USER_ID(N'aw_produccion') IS NULL CREATE USER aw_produccion FOR LOGIN aw_produccion;
    IF USER_ID(N'aw_ventas') IS NULL CREATE USER aw_ventas FOR LOGIN aw_ventas;
    IF USER_ID(N'aw_respaldos') IS NULL CREATE USER aw_respaldos FOR LOGIN aw_respaldos;
    IF DATABASE_PRINCIPAL_ID(N'rol_rh') IS NULL CREATE ROLE rol_rh;
    IF DATABASE_PRINCIPAL_ID(N'rol_produccion') IS NULL CREATE ROLE rol_produccion;
    IF DATABASE_PRINCIPAL_ID(N'rol_ventas') IS NULL CREATE ROLE rol_ventas;
    IF IS_ROLEMEMBER(N'db_owner',N'aw_admin')=0 ALTER ROLE db_owner ADD MEMBER aw_admin;
    IF IS_ROLEMEMBER(N'rol_rh',N'aw_rh')=0 ALTER ROLE rol_rh ADD MEMBER aw_rh;
    IF IS_ROLEMEMBER(N'rol_produccion',N'aw_produccion')=0 ALTER ROLE rol_produccion ADD MEMBER aw_produccion;
    IF IS_ROLEMEMBER(N'rol_ventas',N'aw_ventas')=0 ALTER ROLE rol_ventas ADD MEMBER aw_ventas;
    IF IS_ROLEMEMBER(N'db_backupoperator',N'aw_respaldos')=0 ALTER ROLE db_backupoperator ADD MEMBER aw_respaldos;
    GRANT SELECT,INSERT,UPDATE,DELETE ON SCHEMA::HumanResources TO rol_rh;
    GRANT EXECUTE ON SCHEMA::HumanResources TO rol_rh;
    GRANT SELECT,INSERT,UPDATE,DELETE ON SCHEMA::Production TO rol_produccion;
    GRANT EXECUTE ON SCHEMA::Production TO rol_produccion;
    GRANT SELECT,INSERT,UPDATE,DELETE ON SCHEMA::Sales TO rol_ventas;
    GRANT EXECUTE ON SCHEMA::Sales TO rol_ventas;
    GRANT SELECT ON OBJECT::dbo.vw_DirectorioPersonasFinanzas TO rol_ventas;
    DENY VIEW DEFINITION ON SCHEMA::Production TO rol_rh;
    DENY VIEW DEFINITION ON SCHEMA::Sales TO rol_rh;
    DENY VIEW DEFINITION ON SCHEMA::Purchasing TO rol_rh;
    DENY VIEW DEFINITION ON SCHEMA::HumanResources TO rol_produccion;
    DENY VIEW DEFINITION ON SCHEMA::Sales TO rol_produccion;
    DENY VIEW DEFINITION ON SCHEMA::Purchasing TO rol_produccion;
    DENY VIEW DEFINITION ON SCHEMA::HumanResources TO rol_ventas;
    DENY VIEW DEFINITION ON SCHEMA::Production TO rol_ventas;
    DENY VIEW DEFINITION ON SCHEMA::Purchasing TO rol_ventas;
END;
GO
