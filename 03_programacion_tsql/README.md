# T-SQL y dependencias

Para instalar todo de una vez, abre `00_instalacion_completa.sql` en SQL Server Management Studio, configura localmente las cinco contraseñas marcadas y ejecútalo como administrador con F5. No guardes contraseñas en el archivo ni en Git. Como alternativa, instala manualmente en este orden: migración `migraciones/V001__agregar_credit_limit_a_customer.sql`; `01_funciones_escalares.sql`; `02_vistas.sql`; después los scripts numerados `03` a `14` por número; por último `02_seguridad_usuarios/01_logins_y_roles.sql`. Ejecuta el archivo integrado o la secuencia manual, no ambos en la misma instalación.

Los objetos se organizan por entidad y autoría: Roa en Employee; Ángel en Product y parte de funciones/vistas; Edgar en Customer y crédito; las vistas son integraciones de contribuciones. `sps_customer` depende de V001 y `fn_EvaluarCredito`.


El instalador integrado no restaura la base AdventureWorks ni ejecuta las pruebas de los notebooks.
