# Respaldo base AdventureWorks2014

Descarga el respaldo base desde el [enlace proporcionado por el profesor](https://drive.google.com/file/d/1lwila-guUwA1A6WOgP9HbKcHP0winRps/view?usp=sharing). Colócalo en una ruta visible para SQL Server. El script de restauración usa la ruta Linux de Docker `/var/opt/mssql/backup/AdventureWorks2014.bak` y los nombres lógicos `AdventureWorks2014_Data` y `AdventureWorks2014_Log`; compruébalos con `RESTORE FILELISTONLY` y ajusta las rutas `MOVE` antes de ejecutar.
