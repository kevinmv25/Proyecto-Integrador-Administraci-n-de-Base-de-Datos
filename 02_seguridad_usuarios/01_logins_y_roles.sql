/*
Proyecto integrador ABD — Seguridad
Archivo: 02_seguridad_usuarios/01_logins_y_roles.sql
Equipo: Ángel

Crea logins, usuarios, roles y permisos por esquema para AdventureWorks2014.

Precondiciones: conectarse como sa o sysadmin; instancia SQL Server accesible y cinco contraseñas robustas configuradas localmente.
Parámetros y resultados esperados: configura logins de administración, RH, producción, ventas y respaldos; asigna permisos definidos en este archivo.
Evidencia de ejecución: Notebook 04, comprobar acceso permitido y denegado con cada usuario.
*/
USE master;
GO
DECLARE @PwdAdmin nvarchar(128)=N'CONFIGURE_LOCAL_1';
DECLARE @PwdRH nvarchar(128)=N'CONFIGURE_LOCAL_2';
DECLARE @PwdProd nvarchar(128)=N'CONFIGURE_LOCAL_3';
DECLARE @PwdVentas nvarchar(128)=N'CONFIGURE_LOCAL_4';
DECLARE @PwdBackup nvarchar(128)=N'CONFIGURE_LOCAL_5';
IF @PwdAdmin LIKE N'CONFIGURE_%' OR @PwdRH LIKE N'CONFIGURE_%' OR @PwdProd LIKE N'CONFIGURE_%' OR @PwdVentas LIKE N'CONFIGURE_%' OR @PwdBackup LIKE N'CONFIGURE_%'
    THROW 51000, N'Configure credenciales localmente y vuelva a ejecutar. No use marcadores.', 1;
IF LEN(@PwdAdmin)<12 OR LEN(@PwdRH)<12 OR LEN(@PwdProd)<12 OR LEN(@PwdVentas)<12 OR LEN(@PwdBackup)<12
    THROW 51001, N'Cada contraseña debe tener al menos 12 caracteres.',1;
DECLARE @sql nvarchar(max)=N'';
IF SUSER_ID(N'aw_admin') IS NULL BEGIN SET @sql=N'CREATE LOGIN aw_admin WITH PASSWORD='+NCHAR(39)+REPLACE(@PwdAdmin,NCHAR(39),NCHAR(39)+NCHAR(39))+NCHAR(39)+N', CHECK_POLICY=ON;'; EXEC(@sql); END;
IF SUSER_ID(N'aw_rh') IS NULL BEGIN SET @sql=N'CREATE LOGIN aw_rh WITH PASSWORD='+NCHAR(39)+REPLACE(@PwdRH,NCHAR(39),NCHAR(39)+NCHAR(39))+NCHAR(39)+N', CHECK_POLICY=ON;'; EXEC(@sql); END;
IF SUSER_ID(N'aw_produccion') IS NULL BEGIN SET @sql=N'CREATE LOGIN aw_produccion WITH PASSWORD='+NCHAR(39)+REPLACE(@PwdProd,NCHAR(39),NCHAR(39)+NCHAR(39))+NCHAR(39)+N', CHECK_POLICY=ON;'; EXEC(@sql); END;
IF SUSER_ID(N'aw_ventas') IS NULL BEGIN SET @sql=N'CREATE LOGIN aw_ventas WITH PASSWORD='+NCHAR(39)+REPLACE(@PwdVentas,NCHAR(39),NCHAR(39)+NCHAR(39))+NCHAR(39)+N', CHECK_POLICY=ON;'; EXEC(@sql); END;
IF SUSER_ID(N'aw_respaldos') IS NULL BEGIN SET @sql=N'CREATE LOGIN aw_respaldos WITH PASSWORD='+NCHAR(39)+REPLACE(@PwdBackup,NCHAR(39),NCHAR(39)+NCHAR(39))+NCHAR(39)+N', CHECK_POLICY=ON;'; EXEC(@sql); END;
GO
USE AdventureWorks2014;
GO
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
GO
GRANT SELECT,INSERT,UPDATE,DELETE ON SCHEMA::HumanResources TO rol_rh;
GRANT EXECUTE ON SCHEMA::HumanResources TO rol_rh;
GRANT SELECT,INSERT,UPDATE,DELETE ON SCHEMA::Production TO rol_produccion;
GRANT EXECUTE ON SCHEMA::Production TO rol_produccion;
GRANT SELECT,INSERT,UPDATE,DELETE ON SCHEMA::Sales TO rol_ventas;
GRANT EXECUTE ON SCHEMA::Sales TO rol_ventas;
-- Permiso de lectura de la vista de finanzas usado en 04_pruebas_permisos.ipynb.
GRANT SELECT ON OBJECT::dbo.vw_DirectorioPersonasFinanzas TO rol_ventas;
GO

-- Sin permisos adicionales fuera de los esquemas autorizados por la rúbrica.
-- Verificar si ownership chaining permite las llamadas a SP que consultan Person.
-- El acceso directo a esquemas ajenos debe seguir denegado.
-- aw_respaldos receives db_backupoperator only, no business-table DML grants.
DENY VIEW DEFINITION ON SCHEMA::Production TO rol_rh;
DENY VIEW DEFINITION ON SCHEMA::Sales TO rol_rh;
DENY VIEW DEFINITION ON SCHEMA::Purchasing TO rol_rh;
DENY VIEW DEFINITION ON SCHEMA::HumanResources TO rol_produccion;
DENY VIEW DEFINITION ON SCHEMA::Sales TO rol_produccion;
DENY VIEW DEFINITION ON SCHEMA::Purchasing TO rol_produccion;
DENY VIEW DEFINITION ON SCHEMA::HumanResources TO rol_ventas;
DENY VIEW DEFINITION ON SCHEMA::Production TO rol_ventas;
DENY VIEW DEFINITION ON SCHEMA::Purchasing TO rol_ventas;
GO
