# Administración, Seguridad y Optimización de AdventureWorks2014

Proyecto integrador de la experiencia educativa **Administración de Bases de Datos**. El equipo configura y administra AdventureWorks2014 en SQL Server 2022, implementa seguridad por esquemas, objetos T-SQL, pruebas y una rutina de respaldo y recuperación.

## Equipo y roles operativos

Las matrículas se transcriben con prefijo `S`, como indicaste. Los roles describen las responsabilidades para el proyecto y la exposición; la columna de aportes resume la autoría observada en el historial de Git.

| Integrante | Matrícula | Rol operativo | Aportes identificados en Git |
| --- | --- | --- | --- |
| **Bonavides Alcalá, Mario Javier** | `S24013334` | **Ingeniero de programación T-SQL — Product e integración** | Funciones, vistas y primeras consultas de productos; aportes iniciales de seguridad e inventario. |
| **García Montane, Kevin Miguel** | `S24013405` | **DBA líder / Arquitectura** | Estructura del repositorio, restauración y limpieza; integración y correcciones finales de T-SQL y notebooks; revisión de respaldos y recuperación. |
| **Reyes Landa, Edgar** | `S24021896` | **Ingeniero de programación T-SQL — Sales.Customer y crédito** | CRUD de Customer, `CreditLimit`, migración V001 y preparación de la rutina/evidencias de respaldo y recuperación. La autoría de sus aportes se conserva en Git. |
| **Roa Vázquez, Carlos Alessandro** | `S24013331` | **Ingeniero de programación T-SQL — HumanResources.Employee y pruebas** | Procedimientos de Employee, función de edad, vistas y pruebas de Employee/Customer. |
| **Nieto Hernández, Ángel de Jesús** | `S24013348` | **Especialista en seguridad, usuarios y roles** | Logins, usuarios, roles y permisos; CRUD de Product, función de IVA, vistas y pruebas de permisos/productos. |

**Docente:** pendiente de confirmar

**Fecha de entrega:** pendiente de confirmar

**Enlace público al ZIP final con el respaldo configurado:** pendiente de publicar y comprobar: `[agregar enlace directo aquí]`

## Estructura de entrega

```text
01_restauracion/                 Restauración, limpieza y documentación del respaldo base
02_seguridad_usuarios/           Logins, usuarios, roles y permisos por esquema
03_programacion_tsql/            Funciones, vistas, procedimientos y migración de crédito
04_respaldos_recuperacion/       Rutina programada de respaldos
05_notebooks/                    Pruebas y simulacro de restauración
06_entrega_final/                Reporte final en PDF
```

La estructura sigue la plantilla del profesor. El respaldo base `.bak` no está incluido actualmente en el repositorio; revisa [`01_restauracion/README.md`](01_restauracion/README.md) para obtenerlo y verificar su origen. El reporte `06_entrega_final/reporte-final.pdf` y el enlace al ZIP final todavía deben añadirse cuando estén listos.

## Requisitos y decisiones implementadas

- **Crédito:** la migración [`V001__agregar_credit_limit_a_customer.sql`](03_programacion_tsql/migraciones/V001__agregar_credit_limit_a_customer.sql) agrega `CreditLimit` a `Sales.Customer` mediante `ALTER TABLE`. `dbo.fn_EvaluarCredito` recibe ese valor como parámetro; devuelve `Aprobado` cuando es mayor o igual a 7500 y `No aprobado` cuando es menor o `NULL`. `Sales.sps_customer` devuelve también `CreditLimit`.
- **Seguridad:** [`01_logins_y_roles.sql`](02_seguridad_usuarios/01_logins_y_roles.sql) define las cuentas y permisos por esquema de acuerdo con la matriz del proyecto. La cuenta de respaldos se asigna a `db_backupoperator` y no recibe permisos DML sobre tablas de negocio. Configura las contraseñas localmente; no publiques contraseñas en Git ni en salidas de notebooks.
- **Respaldo:** [`01_rutina_respaldos.sql`](04_respaldos_recuperacion/01_rutina_respaldos.sql) configura el modelo `FULL` y un trabajo semanal para viernes a las 23:00, hora del servidor, con copias completas, diferenciales y de log. La rutina requiere SQL Server Agent y una ruta persistente de respaldo válida en el servidor o contenedor. El historial del trabajo y una restauración `STOPAT` deben verificarse en el entorno de exposición.
- **Pruebas:** los cuatro notebooks de [`05_notebooks/`](05_notebooks/) agrupan pruebas de transacciones, consultas, recuperación y permisos. La indicación del profesor de que la plantilla no trae resultados precargados describe los archivos iniciales; la entrega puede conservar salidas de pruebas realmente ejecutadas como evidencia. No agregues resultados que no se hayan obtenido y elimina cualquier secreto antes de publicar.

## Despliegue desde cero

Ejecuta los scripts desde una cuenta administradora de SQL Server, salvo cuando la prueba indique expresamente conectarse con una cuenta de área. Verifica primero servidor, base destino, rutas y nombres lógicos del respaldo. No ejecutes una restauración sobre una base existente sin revisar el destino.

1. Prepara SQL Server 2022 local o en Docker y un cliente compatible. Si usas Docker, comprueba el contenedor y que el volumen de respaldos sea persistente.
2. Descarga el respaldo base indicado en [`01_restauracion/README.md`](01_restauracion/README.md). Comprueba sus nombres lógicos con `RESTORE FILELISTONLY` y ajusta la ruta en `01_restore_adventureworks.sql` al almacenamiento visible desde SQL Server.
3. Ejecuta [`01_restore_adventureworks.sql`](01_restauracion/01_restore_adventureworks.sql) para restaurar `AdventureWorks2014`; después inspecciona y ejecuta [`02_limpieza_objetos.sql`](01_restauracion/02_limpieza_objetos.sql) en la base restaurada.
4. En `03_programacion_tsql/`, ejecuta en este orden: migración `migraciones/V001__agregar_credit_limit_a_customer.sql`; `01_funciones_escalares.sql`; `02_vistas.sql`; y los procedimientos `03` a `14` en orden numérico. La migración debe ejecutarse antes de los objetos de Customer que usan `CreditLimit`.
5. Configura las cinco contraseñas válidas localmente y ejecuta [`01_logins_y_roles.sql`](02_seguridad_usuarios/01_logins_y_roles.sql) como administrador. No guardes contraseñas reales en este repositorio. `00_instalacion_completa.sql` es una alternativa integrada para la parte de programación/seguridad; contiene marcadores de contraseña y **no restaura** AdventureWorks ni ejecuta los notebooks. No ejecutes la instalación integrada y los mismos scripts individuales dos veces en una misma preparación.
6. Ejecuta los notebooks en [`05_notebooks/`](05_notebooks/) con una conexión a una base de laboratorio. Valida los estados `200`, `400` y `500`, las consultas de uno/todos, los permisos permitidos y denegados y los resultados de las pruebas. No presentes salidas no ejecutadas como evidencia.
7. Ajusta ruta y condiciones del servidor en [`01_rutina_respaldos.sql`](04_respaldos_recuperacion/01_rutina_respaldos.sql) y ejecútalo como administrador para instalar el trabajo de SQL Server Agent. Comprueba su historial y los archivos `.bak`/`.trn`. Para la presentación, ejecuta el simulacro de borrado/modificación y recuperación `STOPAT` en una base de laboratorio, siguiendo [`03_simulacro_restauracion.ipynb`](05_notebooks/03_simulacro_restauracion.ipynb).
8. Completa `06_entrega_final/reporte-final.pdf`, sube el ZIP final que contenga el respaldo configurado y reemplaza el marcador del enlace de arriba por un enlace directo accesible. Verifica el acceso al enlace antes de entregar.

## Organización de las pruebas

| Notebook | Contenido |
| --- | --- |
| `01_test_transactions.ipynb` | Pruebas transaccionales de Employee (Roa), Product (Ángel) y Customer (Edgar/Roa). |
| `02_test_selects.ipynb` | Consultas, funciones y vistas de Employee, Product y Customer. |
| `03_simulacro_restauracion.ipynb` | Respaldo y recuperación `STOPAT`; los commits de evidencia inicial corresponden a Edgar. |
| `04_pruebas_permisos.ipynb` | Pruebas de logins, roles, accesos y denegaciones por área. |


