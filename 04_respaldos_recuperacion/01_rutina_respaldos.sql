/*
Proyecto integrador ABD — Respaldos
Archivo: 01_rutina_respaldos.sql
Autor: Edgar Reyes

Precondiciones: AdventureWorks2014 restaurada; aw_respaldos es login de la instancia y pertenece a db_backupoperator dentro de AdventureWorks2014; SQL Server Agent habilitado. El volumen persistente está montado en /var/opt/mssql/backups.

Parámetros y resultados esperados: modo FULL y trabajo semanal de SQL Server Agent cada viernes que genera respaldos completo, diferencial y de log fechados.

Evidencia de ejecución: historial del trabajo y archivos generados en el volumen. La recuperación STOPAT se demuestra por separado en 03_simulacro_restauracion.ipynb.
*/

-- FASE 1: conectarse como sa (o login sysadmin) para configurar la base y crear el trabajo
USE master;
GO

ALTER DATABASE [AdventureWorks2014] SET MULTI_USER;
ALTER DATABASE [AdventureWorks2014] SET RECOVERY FULL;
GO

IF SUSER_ID(N'aw_respaldos') IS NULL
BEGIN
    ;THROW 51001, N'No existe el login aw_respaldos. Ejecuta primero el script de seguridad.', 1;
END;
GO

USE [AdventureWorks2014];
GO

IF USER_ID(N'aw_respaldos') IS NULL
BEGIN
    ;THROW 51002, N'aw_respaldos no tiene usuario en AdventureWorks2014.', 1;
END;

IF ISNULL(IS_ROLEMEMBER(N'db_backupoperator', N'aw_respaldos'), 0) <> 1
BEGIN
    ;THROW 51003, N'aw_respaldos debe pertenecer a db_backupoperator en AdventureWorks2014.', 1;
END;
GO

USE msdb;
GO

IF EXISTS (SELECT 1 FROM dbo.sysjobs WHERE name = N'AdventureWorks2014_Backup_Semanal')
BEGIN
    ;THROW 51004, N'El trabajo AdventureWorks2014_Backup_Semanal ya existe.', 1;
END;

EXEC dbo.sp_add_job
    @job_name = N'AdventureWorks2014_Backup_Semanal',
    @enabled = 1,
    @description = N'Respaldos semanales cada viernes FULL, diferencial y de log en el volumen persistente.',
    @owner_login_name = N'aw_respaldos';

EXEC dbo.sp_add_jobstep
    @job_name = N'AdventureWorks2014_Backup_Semanal',
    @step_name = N'Respaldar AdventureWorks2014',
    @subsystem = N'TSQL',
    @database_name = N'AdventureWorks2014',
    @command = N'
DECLARE @Fecha char(8) = STUFF(STUFF(CONVERT(char(6), GETDATE(), 12), 3, 0, N''-''), 6, 0, N''-'');
DECLARE @RutaFull nvarchar(4000) = N''/var/opt/mssql/backups/AdventureWorks2014_FULL_'' + @Fecha + N''.bak'';
DECLARE @RutaDiferencial nvarchar(4000) = N''/var/opt/mssql/backups/AdventureWorks2014_DIF_'' + @Fecha + N''.bak'';
DECLARE @RutaLog nvarchar(4000) = N''/var/opt/mssql/backups/AdventureWorks2014_LOG_'' + @Fecha + N''.trn'';

BACKUP DATABASE [AdventureWorks2014]
TO DISK = @RutaFull
WITH INIT, NAME = N''AdventureWorks2014 - FULL'', STATS = 10;

BACKUP DATABASE [AdventureWorks2014]
TO DISK = @RutaDiferencial
WITH DIFFERENTIAL, INIT, NAME = N''AdventureWorks2014 - Diferencial'', STATS = 10;

BACKUP LOG [AdventureWorks2014]
TO DISK = @RutaLog
WITH INIT, NAME = N''AdventureWorks2014 - Log'', STATS = 10;
',
    @on_success_action = 1,
    @on_fail_action = 2,
    @retry_attempts = 2,
    @retry_interval = 5;

EXEC dbo.sp_add_schedule
    @schedule_name = N'AdventureWorks2014_Backup_Viernes_2300',
    @enabled = 1,
    @freq_type = 8,
    @freq_interval = 32,
    @freq_recurrence_factor = 1,
    @active_start_time = 230000;

EXEC dbo.sp_attach_schedule
    @job_name = N'AdventureWorks2014_Backup_Semanal',
    @schedule_name = N'AdventureWorks2014_Backup_Viernes_2300';

EXEC dbo.sp_add_jobserver
    @job_name = N'AdventureWorks2014_Backup_Semanal';
GO
