/*
Proyecto integrador ABD
Archivo: 02_seguridad_usuarios/01_logins_y_roles.sql
Equipo:  - Integrante 4

Objetivo: Crear logins, usuarios, roles y permisos
para las diferentes áreas de AdventureWorks2014.

Precondiciones: Ejecutar como administrador,
verificar usuarios y roles existentes.
No almacenar contraseñas en GitHub.

Parámetros y resultados esperados:
Usuarios de administración, recursos humanos,
producción, ventas y respaldos.
Cada usuario tendrá los permisos de su área.

Evidencia de ejecución:
Consulta autorizada de Production.Product.
Consulta rechazada de HumanResources.Employee
mediante el usuario aw_produccion.
Resultado obtenido: error 229 en acceso denegado.

-- Asignacion de cuentas a los integrantes

-- aw_admin: 
-- aw_rh: 
-- aw_produccion: Angel
-- aw_ventas: 
-- aw_respaldos: 

*/

-- Administrador
IF SUSER_ID('aw_admin') IS NULL
    CREATE LOGIN aw_admin
    WITH PASSWORD = 'REPLACE_WITH_SECURE_PASSWORD_1';

-- Recursos Humanos
IF SUSER_ID('aw_rh') IS NULL
    CREATE LOGIN aw_rh
    WITH PASSWORD = 'REPLACE_WITH_SECURE_PASSWORD_2';

-- Produccion
IF SUSER_ID('aw_produccion') IS NULL
    CREATE LOGIN aw_produccion
    WITH PASSWORD = 'REPLACE_WITH_SECURE_PASSWORD_3';

-- Ventas
IF SUSER_ID('aw_ventas') IS NULL
    CREATE LOGIN aw_ventas
    WITH PASSWORD = 'REPLACE_WITH_SECURE_PASSWORD_4';

-- Respaldos
IF SUSER_ID('aw_respaldos') IS NULL
    CREATE LOGIN aw_respaldos
    WITH PASSWORD = 'REPLACE_WITH_SECURE_PASSWORD_5';
GO


USE AdventureWorks2014;
GO

-- creacion de usuarios

IF USER_ID('aw_admin') IS NULL
    CREATE USER aw_admin FOR LOGIN aw_admin;

IF USER_ID('aw_rh') IS NULL
    CREATE USER aw_rh FOR LOGIN aw_rh;

IF USER_ID('aw_produccion') IS NULL
    CREATE USER aw_produccion FOR LOGIN aw_produccion;

IF USER_ID('aw_ventas') IS NULL
    CREATE USER aw_ventas FOR LOGIN aw_ventas;

IF USER_ID('aw_respaldos') IS NULL
    CREATE USER aw_respaldos FOR LOGIN aw_respaldos;
GO


-- Creacion de roles 

IF DATABASE_PRINCIPAL_ID('rol_rh') IS NULL
    CREATE ROLE rol_rh;

IF DATABASE_PRINCIPAL_ID('rol_produccion') IS NULL
    CREATE ROLE rol_produccion;

IF DATABASE_PRINCIPAL_ID('rol_ventas') IS NULL
    CREATE ROLE rol_ventas;
GO


-- Asignacion de usuarios a los roles

-- Administrador
IF IS_ROLEMEMBER('db_owner', 'aw_admin') = 0
    ALTER ROLE db_owner ADD MEMBER aw_admin;

-- Recursos Humanos
IF IS_ROLEMEMBER('rol_rh', 'aw_rh') = 0
    ALTER ROLE rol_rh ADD MEMBER aw_rh;

-- Produccion
IF IS_ROLEMEMBER('rol_produccion', 'aw_produccion') = 0
    ALTER ROLE rol_produccion ADD MEMBER aw_produccion;

-- Ventas
IF IS_ROLEMEMBER('rol_ventas', 'aw_ventas') = 0
    ALTER ROLE rol_ventas ADD MEMBER aw_ventas;

-- Respaldos
IF IS_ROLEMEMBER('db_backupoperator', 'aw_respaldos') = 0
    ALTER ROLE db_backupoperator ADD MEMBER aw_respaldos;
GO


-- Permisos de recursos humanos

GRANT SELECT, INSERT, UPDATE, DELETE
ON SCHEMA::HumanResources
TO rol_rh;

GRANT EXECUTE
ON SCHEMA::HumanResources
TO rol_rh;
GO


-- Permisos de produccion 

GRANT SELECT, INSERT, UPDATE, DELETE
ON SCHEMA::Production
TO rol_produccion;

GRANT EXECUTE
ON SCHEMA::Production
TO rol_produccion;
GO


-- Permisos de ventas 

GRANT SELECT, INSERT, UPDATE, DELETE
ON SCHEMA::Sales
TO rol_ventas;

GRANT EXECUTE
ON SCHEMA::Sales
TO rol_ventas;
GO

-- Permiso para consultar la vista de finanzas

GRANT SELECT
ON OBJECT::dbo.vw_DirectorioPersonasFinanzas
TO rol_ventas;
GO


-- RESTRICCIONES DE RECURSOS HUMANOS

DENY VIEW DEFINITION ON SCHEMA::Production TO rol_rh;
DENY VIEW DEFINITION ON SCHEMA::Sales TO rol_rh;
DENY VIEW DEFINITION ON SCHEMA::Person TO rol_rh;
DENY VIEW DEFINITION ON SCHEMA::Purchasing TO rol_rh;
GO


-- RESTRICCIONES DE PRODUCCION

DENY VIEW DEFINITION ON SCHEMA::HumanResources TO rol_produccion;
DENY VIEW DEFINITION ON SCHEMA::Sales TO rol_produccion;
DENY VIEW DEFINITION ON SCHEMA::Person TO rol_produccion;
DENY VIEW DEFINITION ON SCHEMA::Purchasing TO rol_produccion;
GO


-- RESTRICCIONES DE VENTAS

DENY VIEW DEFINITION ON SCHEMA::HumanResources TO rol_ventas;
DENY VIEW DEFINITION ON SCHEMA::Production TO rol_ventas;
DENY VIEW DEFINITION ON SCHEMA::Person TO rol_ventas;
DENY VIEW DEFINITION ON SCHEMA::Purchasing TO rol_ventas;
GO