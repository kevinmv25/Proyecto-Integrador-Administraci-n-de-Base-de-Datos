/* Autoría según historial Git: Edgar Reyes.
   Integración de formato y requisitos: equipo. */
/* Autor: Edgar Reyes. Script de demostración en bases separadas; requiere permisos de restauración/backup y rutas válidas. Pendiente ejecución en laboratorio. */
/* Autor: Edgar Reyes. Script de demostración en bases separadas; requiere permisos de restauración/backup y rutas válidas. Pendiente ejecución en laboratorio. */
/* Autor: Edgar Reyes. Script de demostración en bases separadas; requiere permisos de restauración/backup y rutas válidas. Pendiente ejecución en laboratorio. */
-- Paso 1. Crear la copia de prueba con el respaldo inicial.
USE master;

IF DB_ID(N'AdventureWorks2014_PruebaRespaldo') IS NOT NULL
BEGIN
    THROW 50001, N'La copia de prueba ya existe.', 1;
END;

RESTORE DATABASE AdventureWorks2014_PruebaRespaldo
FROM DISK = N'/var/opt/mssql/backup/AdventureWorks2014.bak'
WITH
    MOVE N'AdventureWorks2014_Data' TO N'/var/opt/mssql/AdventureWorks2014_PruebaRespaldo.mdf',
    MOVE N'AdventureWorks2014_Log' TO N'/var/opt/mssql/AdventureWorks2014_PruebaRespaldo.ldf',
    RECOVERY,
    STATS = 10;

-- Paso 2. Respaldar, recuperar al punto elegido y comparar las dos copias.
USE master;

IF DB_ID(N'AdventureWorks2014_StopAt') IS NOT NULL
BEGIN
    THROW 50002, N'La base de destino ya existe.', 1;
END;

DECLARE @PruebaID UNIQUEIDENTIFIER = NEWID();
DECLARE @Prefijo NVARCHAR(260) =
    N'/var/opt/mssql/backup/AW2014_' + CONVERT(NVARCHAR(36), @PruebaID);
DECLARE @RutaFull NVARCHAR(260) = @Prefijo + N'_Full.bak';
DECLARE @RutaLog NVARCHAR(260) = @Prefijo + N'_Log.trn';
DECLARE @HoraStopAt DATETIME;

BEGIN TRY
    ALTER DATABASE AdventureWorks2014_PruebaRespaldo SET RECOVERY FULL;

    IF OBJECT_ID(N'AdventureWorks2014_PruebaRespaldo.dbo.PruebaStopAt', N'U') IS NULL
    BEGIN
        CREATE TABLE AdventureWorks2014_PruebaRespaldo.dbo.PruebaStopAt (
            PruebaID UNIQUEIDENTIFIER NOT NULL,
            Etapa INT NOT NULL,
            PRIMARY KEY (PruebaID, Etapa)
        );
    END;

    BACKUP DATABASE AdventureWorks2014_PruebaRespaldo
    TO DISK = @RutaFull
    WITH CHECKSUM, STATS = 10;

    INSERT INTO AdventureWorks2014_PruebaRespaldo.dbo.PruebaStopAt (PruebaID, Etapa)
    VALUES (@PruebaID, 1);

    WAITFOR DELAY '00:00:02';
    SET @HoraStopAt = GETDATE();
    WAITFOR DELAY '00:00:02';

    INSERT INTO AdventureWorks2014_PruebaRespaldo.dbo.PruebaStopAt (PruebaID, Etapa)
    VALUES (@PruebaID, 2);

    BACKUP LOG AdventureWorks2014_PruebaRespaldo
    TO DISK = @RutaLog
    WITH CHECKSUM;

    RESTORE DATABASE AdventureWorks2014_StopAt
    FROM DISK = @RutaFull
    WITH
        MOVE N'AdventureWorks2014_Data' TO N'/var/opt/mssql/AdventureWorks2014_StopAt.mdf',
        MOVE N'AdventureWorks2014_Log' TO N'/var/opt/mssql/AdventureWorks2014_StopAt.ldf',
        NORECOVERY,
        CHECKSUM;

    RESTORE LOG AdventureWorks2014_StopAt
    FROM DISK = @RutaLog
    WITH STOPAT = @HoraStopAt, RECOVERY, CHECKSUM;

    SELECT @HoraStopAt AS HoraDeRecuperacion;

    EXEC sys.sp_executesql N'
        SELECT N''Copia de prueba'' AS Base, Etapa
        FROM AdventureWorks2014_PruebaRespaldo.dbo.PruebaStopAt
        WHERE PruebaID = @ID
        UNION ALL
        SELECT N''Copia recuperada'' AS Base, Etapa
        FROM AdventureWorks2014_StopAt.dbo.PruebaStopAt
        WHERE PruebaID = @ID
        ORDER BY Base, Etapa;',
        N'@ID UNIQUEIDENTIFIER', @ID = @PruebaID;
END TRY
BEGIN CATCH
    THROW;
END CATCH;
