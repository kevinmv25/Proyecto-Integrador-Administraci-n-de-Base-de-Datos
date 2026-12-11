/*
Proyecto integrador ABD — Seguridad
Archivo: 02_seguridad_usuarios/01_logins_y_roles.sql
Autor: Ángel Nieto

Crea los logins, usuarios, roles y permisos por esquema para AdventureWorks2014.
Copia este archivo como 01_logins_y_roles.local.sql, sustituye ahí las contraseñas y ejecuta la copia una vez como sa o sysadmin.
*/
USE master;
GO
CREATE LOGIN aw_admin WITH PASSWORD = N'<REEMPLAZAR_LOCAL_AW_ADMIN>';
CREATE LOGIN aw_rh WITH PASSWORD = N'<REEMPLAZAR_LOCAL_AW_RH>';
CREATE LOGIN aw_produccion WITH PASSWORD = N'<REEMPLAZAR_LOCAL_AW_PRODUCCION>';
CREATE LOGIN aw_ventas WITH PASSWORD = N'<REEMPLAZAR_LOCAL_AW_VENTAS>';
CREATE LOGIN aw_respaldos WITH PASSWORD = N'<REEMPLAZAR_LOCAL_AW_RESPALDOS>';
GO

USE AdventureWorks2014;
GO
CREATE USER aw_admin FOR LOGIN aw_admin;
CREATE USER aw_rh FOR LOGIN aw_rh;
CREATE USER aw_produccion FOR LOGIN aw_produccion;
CREATE USER aw_ventas FOR LOGIN aw_ventas;
CREATE USER aw_respaldos FOR LOGIN aw_respaldos;
GO

CREATE ROLE rol_rh;
CREATE ROLE rol_produccion;
CREATE ROLE rol_ventas;
ALTER ROLE db_owner ADD MEMBER aw_admin;
ALTER ROLE rol_rh ADD MEMBER aw_rh;
ALTER ROLE rol_produccion ADD MEMBER aw_produccion;
ALTER ROLE rol_ventas ADD MEMBER aw_ventas;
ALTER ROLE db_backupoperator ADD MEMBER aw_respaldos;
GO

GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::HumanResources TO rol_rh;
GRANT EXECUTE ON SCHEMA::HumanResources TO rol_rh;
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::Production TO rol_produccion;
GRANT EXECUTE ON SCHEMA::Production TO rol_produccion;
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::Sales TO rol_ventas;
GRANT EXECUTE ON SCHEMA::Sales TO rol_ventas;
GRANT SELECT ON OBJECT::dbo.vw_DirectorioPersonasFinanzas TO rol_ventas;
GO

DENY VIEW DEFINITION ON SCHEMA::Production TO rol_rh;
DENY VIEW DEFINITION ON SCHEMA::Sales TO rol_rh;
DENY VIEW DEFINITION ON SCHEMA::HumanResources TO rol_produccion;
DENY VIEW DEFINITION ON SCHEMA::Sales TO rol_produccion;
DENY VIEW DEFINITION ON SCHEMA::HumanResources TO rol_ventas;
DENY VIEW DEFINITION ON SCHEMA::Production TO rol_ventas;
GO
