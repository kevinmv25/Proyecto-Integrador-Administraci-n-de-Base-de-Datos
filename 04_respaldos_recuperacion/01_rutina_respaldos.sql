/*
Proyecto integrador ABD — Respaldos
Archivo: 01_rutina_respaldos.sql
Autor: Edgar Reyes

Precondiciones: AdventureWorks2014 restaurada; aw_respaldos pertenece a db_backupoperator y el proceso de SQL Server puede escribir en /var/opt/mssql/backups.

Parámetros y resultados esperados: recuperación FULL; cada viernes se ejecutan respaldos FULL, diferencial y de log con la fecha en el nombre.

Evidencia de ejecución: archivos .bak y .trn. La recuperación STOPAT se muestra en 03_simulacro_restauracion.ipynb.
*/

-- FASE 1: conectado como sa, ejecutar este bloque una vez. Después conectar como aw_respaldos.
USE master;
GO
ALTER DATABASE AdventureWorks2014 SET MULTI_USER;
ALTER DATABASE AdventureWorks2014 SET RECOVERY FULL;
GO

-- FASE 2: conectado como aw_respaldos, ejecutar desde USE AdventureWorks2014 hasta el final.
USE AdventureWorks2014;
GO
DECLARE @Fecha varchar(8) = FORMAT(GETDATE(), 'yy-MM-dd');
DECLARE @RutaFull nvarchar(260) = N'/var/opt/mssql/backups/AdventureWorks2014_FULL_' + @Fecha + N'.bak';
DECLARE @RutaDiferencial nvarchar(260) = N'/var/opt/mssql/backups/AdventureWorks2014_DIF_' + @Fecha + N'.bak';
DECLARE @RutaLog nvarchar(260) = N'/var/opt/mssql/backups/AdventureWorks2014_LOG_' + @Fecha + N'.trn';

BACKUP DATABASE AdventureWorks2014
TO DISK = @RutaFull
WITH FORMAT, INIT, NAME = N'AdventureWorks2014 - Completo', STATS = 10;

BACKUP DATABASE AdventureWorks2014
TO DISK = @RutaDiferencial
WITH DIFFERENTIAL, INIT, NAME = N'AdventureWorks2014 - Diferencial', STATS = 10;

BACKUP LOG AdventureWorks2014
TO DISK = @RutaLog
WITH INIT, NAME = N'AdventureWorks2014 - Log', STATS = 10;
GO
