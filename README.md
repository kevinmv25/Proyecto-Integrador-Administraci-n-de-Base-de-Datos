# Administración, Seguridad y Optimización de AdventureWorks2014

Proyecto integrador de **Administración de Bases de Datos**. El equipo configura y administra AdventureWorks2014 en SQL Server 2022, implementa seguridad por esquemas, objetos T-SQL, pruebas y una rutina de respaldo y recuperación.

**Respaldo de AdventureWorks2014 en Google Drive:** [respaldo de AdventureWorks2014](https://drive.google.com/file/d/1ZZaBP2_8OC0gcEv9DtTif6difAt6dZYW/view?usp=drive_link).

## Equipo y roles operativos

Las matrículas se transcriben con prefijo `S`, como indicaste. Los roles describen las responsabilidades para el proyecto y la exposición; la columna de aportes resume la autoría observada en el historial de Git.

| Integrante | Matrícula | Rol operativo | Aportes identificados en Git |
| --- | --- | --- | --- |
| **Bonavides Alcalá, Mario Javier** | `S24013334` | **Ingeniero de programación T-SQL — Product e integración** | Funciones, vistas y primeras consultas de productos; aportes iniciales de seguridad e inventario. |
| **García Montane, Kevin Miguel** | `S24013405` | **DBA líder / Arquitectura** | Estructura del repositorio, restauración y limpieza; integración y correcciones finales de T-SQL y notebooks; revisión de respaldos y recuperación. |
| **Reyes Landa, Edgar** | `S24021896` | **Ingeniero de programación T-SQL — Sales.Customer y crédito** | CRUD de Customer, `CreditLimit`, migración V001 y preparación de la rutina/evidencias de respaldo y recuperación. La autoría de sus aportes se conserva en Git. |
| **Roa Vázquez, Carlos Alessandro** | `S24013331` | **Ingeniero de programación T-SQL — HumanResources.Employee y pruebas** | Procedimientos de Employee, función de edad, vistas y pruebas de Employee/Customer. |
| **Nieto Hernández, Ángel de Jesús** | `S24013348` | **Especialista en seguridad, usuarios y roles** | Logins, usuarios, roles y permisos; CRUD de Product, función de IVA, vistas y pruebas de permisos/productos. |

## Estructura de entrega

```text
01_restauracion/                 Restauración, limpieza y documentación del respaldo base
02_seguridad_usuarios/           Logins, usuarios, roles y permisos por esquema
03_programacion_tsql/            Funciones, vistas, procedimientos y migración de crédito
04_respaldos_recuperacion/       Rutina manual de respaldos
05_notebooks/                    Pruebas y simulacro de restauración
06_entrega_final/                Reporte final en PDF
```

## Requisitos y decisiones implementadas

- **Crédito:** la migración [`V001__agregar_credit_limit_a_customer.sql`](03_programacion_tsql/migraciones/V001__agregar_credit_limit_a_customer.sql) agrega `CreditLimit` a `Sales.Customer` mediante `ALTER TABLE`. `dbo.fn_EvaluarCredito` recibe ese valor como parámetro; devuelve `Aprobado` cuando es mayor o igual a 7500 y `No aprobado` cuando es menor o `NULL`. `Sales.sps_customer` devuelve también `CreditLimit`.
- **Seguridad:** [`01_logins_y_roles.sql`](02_seguridad_usuarios/01_logins_y_roles.sql) define las cuentas, roles y permisos por esquema. La cuenta de respaldos se asigna a `db_backupoperator` y no recibe permisos DML sobre tablas de negocio. Los roles de área reciben `DENY VIEW DEFINITION` sobre los otros esquemas.
- **Respaldo:** [`01_rutina_respaldos.sql`](04_respaldos_recuperacion/01_rutina_respaldos.sql) configura el modelo `FULL` y permite ejecutar manualmente cada viernes respaldos completos, diferenciales y de log con fecha en sus nombres. Se usa la ruta persistente `/var/opt/mssql/backups` del servidor o contenedor. La recuperación `STOPAT` se muestra aparte en el notebook 03.
- **Pruebas:** los cuatro notebooks de [`05_notebooks/`](05_notebooks/) agrupan pruebas de transacciones, consultas, recuperación y permisos. 

## Despliegue desde cero

Conéctate como `sa` para crear los logins y configurar la base. También puede usarse otro login con rol `sysadmin`. `aw_admin` administra la base de datos, pero no sustituye a `sa` para estas operaciones. Usa las cuentas de área en las pruebas que así lo indiquen.

1. Prepara SQL Server 2022 local o en Docker y un cliente compatible. Si usas Docker, comprueba el contenedor y que el volumen de respaldos sea persistente.
2. Descarga el respaldo base indicado en [`01_restauracion/README.md`](01_restauracion/README.md). Comprueba sus nombres lógicos con `RESTORE FILELISTONLY` y ajusta la ruta en `01_restore_adventureworks.sql` al almacenamiento visible desde SQL Server.
3. Ejecuta [`01_restore_adventureworks.sql`](01_restauracion/01_restore_adventureworks.sql) para restaurar `AdventureWorks2014`; después inspecciona y ejecuta [`02_limpieza_objetos.sql`](01_restauracion/02_limpieza_objetos.sql) en la base restaurada.
4. En `03_programacion_tsql/`, ejecuta en este orden: migración `migraciones/V001__agregar_credit_limit_a_customer.sql`; `01_funciones_escalares.sql`; `02_vistas.sql`; y los procedimientos `03` a `14` en orden numérico. La migración debe ejecutarse antes de los objetos de Customer que usan `CreditLimit`.
5. Haz una copia local del script de seguridad y cambia allí las cinco contraseñas:

   ```powershell
   Copy-Item .\02_seguridad_usuarios\01_logins_y_roles.sql .\02_seguridad_usuarios\01_logins_y_roles.local.sql
   ```

   Las contraseñas se guardan en el archivo local `.env` de la raíz del proyecto, excluido de Git. Copia sus valores en la copia `.local.sql`, sustituyendo los marcadores `REEMPLAZAR_LOCAL`; T-SQL no carga `.env` automáticamente. Usa contraseñas de al menos 12 caracteres con mayúsculas, minúsculas y números. No cambies las claves en el archivo versionado ni subas la copia local. Ejecuta la copia una sola vez como `sa` o `sysadmin`; el script crea `aw_admin` como miembro de `db_owner`.
6. Ejecuta los notebooks en [`05_notebooks/`](05_notebooks/) con una conexión a una base de laboratorio. Valida los estados `200`, `400` y `500`, las consultas de uno/todos, los permisos permitidos y denegados y los resultados de las pruebas. No presentes salidas no ejecutadas como evidencia.
7. Ejecuta la Fase 1 de [`01_rutina_respaldos.sql`](04_respaldos_recuperacion/01_rutina_respaldos.sql) como `sa` para dejar la base en modo `FULL` y `MULTI_USER`. Después conecta con `aw_respaldos` y ejecuta la Fase 2 para generar los archivos `.bak` y `.trn`. Repite los respaldos cada viernes. Ejecuta el simulacro de recuperación `STOPAT` en una base de laboratorio, siguiendo [`03_simulacro_restauracion.ipynb`](05_notebooks/03_simulacro_restauracion.ipynb).
8. Prepara `06_entrega_final/reporte-final.pdf`. Coloca en la carpeta compartida de Google Drive el ZIP que contiene el respaldo FULL final y comparte el enlace incluido abajo. El profesor necesita el `.bak` dentro del ZIP, SQL Server y el script de restauración para abrir la base configurada.

## Respaldo para restaurar

El archivo que aparece actualmente en la carpeta es `Bak.rar` (25.1 MB). La plantilla del profesor solicita que el README enlace directamente a un `.ZIP` que contenga el `.bak` FULL final; por eso, para la entrega cambia ese archivo por un `.ZIP` con el `.bak` adentro y usa el enlace directo al archivo ZIP.

El respaldo completo `.bak` es el que se usa para la primera restauración. El diferencial y el log se usan después del respaldo completo para una secuencia de recuperación.

Para restaurar ese respaldo en Docker:

1. Descarga el archivo comprimido compartido y extrae el archivo FULL `.bak` en Windows.
2. Copia el archivo al contenedor con el nombre que espera el script:

   ```powershell
   docker cp "C:\ruta\AdventureWorks2014_FULL_fecha.bak" MSQLSRVHP:/var/opt/mssql/backup/AdventureWorks2014.bak
   ```

   Sustituye `C:\ruta\AdventureWorks2014_FULL_fecha.bak` por la ubicación y el nombre reales del archivo extraído.

3. Conéctate a `MSQLSRVHP` como `sa`, confirma que no exista una base llamada `AdventureWorks2014` y ejecuta [`01_restore_adventureworks.sql`](01_restauracion/01_restore_adventureworks.sql). El script restaura la base configurada que contiene ese `.bak`; no vuelvas a ejecutar después los scripts de instalación sobre esa misma base.

Para generar otro juego de respaldos desde la base activa, ejecuta la Fase 1 de [`01_rutina_respaldos.sql`](04_respaldos_recuperacion/01_rutina_respaldos.sql) como `sa`; después conecta como `aw_respaldos` y ejecuta la Fase 2 completa. Los archivos se generan en `/var/opt/mssql/backups`. Coloca el respaldo FULL final dentro del ZIP que se comparta para la entrega.

## Organización de las pruebas

| Notebook | Contenido |
| --- | --- |
| `01_test_transactions.ipynb` | Pruebas transaccionales de Employee (Roa), Product (Ángel) y Customer (Edgar/Roa). |
| `02_test_selects.ipynb` | Consultas, funciones y vistas de Employee, Product y Customer. |
| `03_simulacro_restauracion.ipynb` | Respaldo y recuperación `STOPAT`; los commits de evidencia inicial corresponden a Edgar. |
| `04_pruebas_permisos.ipynb` | Pruebas de logins, roles, accesos y denegaciones por área. |


