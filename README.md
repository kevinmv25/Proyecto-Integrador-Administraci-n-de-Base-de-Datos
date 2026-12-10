# Proyecto integrador: Administración de Bases de Datos

## Equipo y autoría identificada en Git

| Integrante / cuenta Git | Aportes principales |
| --- | --- |
| Kevin (kevinmv25) | Estructura inicial, restauración, limpieza y coordinación de archivos. |
| Ángel (AngelN77) | Seguridad, roles, vistas, funciones de IVA y CRUD Product; pruebas de permisos/productos. |
| Edgar (Edgar060919) | CRUD Customer, CreditLimit, migración V001, respaldos/STOPAT y capturas de integración. |
| Roa (Roabeibi) | Employee SPI/SPU/SPS, SPD Customer, función de edad, vista y notebooks Employee/Customer. |
| Mario (Mario-Alcala) | Aportes iniciales de seguridad y scripts de producto/inventario, posteriormente reorganizados. |

La autoría se atribuye por commits y archivos conservados; las modificaciones de integración aparecen en comentarios. No se borraron los notebooks originales ni las capturas existentes.

## Estructura alineada con la plantilla

- `01_restauracion/`: `01_restore_adventureworks.sql`, `02_limpieza_objetos.sql`, esquema GIF. El `.bak` no está incluido; agréguese o publiquen un enlace autorizado.
- `02_seguridad_usuarios/01_logins_y_roles.sql`
- `03_programacion_tsql/`: funciones, vistas y CRUD de Employee, Product y Customer, más migraciones.
- `04_respaldos_recuperacion/01_rutina_respaldos.sql`
- `05_notebooks/`: cuatro notebooks oficiales con pruebas agrupadas por entidad y autor; los archivos originales se guardan en un ZIP de respaldo junto al repositorio.
- `06_entrega_final/`: pendiente `reporte-final.pdf`.

## Orden recomendado de despliegue

1. Restaurar AdventureWorks2014 con `01_restauracion/01_restore_adventureworks.sql` como administrador. Verificar logical names/rutas del `.bak`.
2. Ejecutar `01_restauracion/02_limpieza_objetos.sql` tras revisar el inventario.
3. Como administrador de BD, ejecutar `03_programacion_tsql/migraciones/V001__agregar_credit_limit_a_customer.sql`.
4. Ejecutar en orden: `01_funciones_escalares.sql`, `02_vistas.sql`, y luego los scripts numerados `03` a `14` para los doce SP.
5. Ejecutar `02_seguridad_usuarios/01_logins_y_roles.sql` con cinco contraseñas locales robustas, sin guardar credenciales en Git. Ejecutar como sysadmin/db_owner.
6. Abrir `05_notebooks/01_test_transactions.ipynb`, `02_test_selects.ipynb`, `03_simulacro_restauracion.ipynb`, `04_pruebas_permisos.ipynb` y ejecutar contra SQL Server de laboratorio.
7. Ejecutar la rutina de respaldos con rutas del servidor correctas y permisos adecuados.

## Decisión de crédito integrada

`CreditLimit` vive en `Sales.Customer` y lo agrega la migración V001 mediante `ALTER TABLE`. `dbo.fn_EvaluarCredito(@CreditLimit)` devuelve `Aprobado` para valores >= 7500 y `No aprobado` para valores menores o NULL. `Sales.sps_customer` devuelve `CreditLimit` y `EstatusCredito`.

## Pendiente para la entrega

La plantilla del profesor exige además `AdventureWorks2014.bak` o enlace en `01_restauracion/README.md`, datos completos del equipo, capturas Docker, resultados visibles de estados 200/400/500, recuperación STOPAT demostrada y `06_entrega_final/reporte-final.pdf`. La cuenta aw_* se crea solo después de configurar contraseñas válidas localmente. Los permisos se conservan por esquema como exige la rúbrica; queda probar la ejecución real de los SP que consultan `Person`. No se ejecutó SQL en esta revisión: Docker no tiene daemon activo.
