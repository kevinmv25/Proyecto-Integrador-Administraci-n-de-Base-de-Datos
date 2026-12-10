# T-SQL y dependencias

Orden: migración `migraciones/V001__agregar_credit_limit_a_customer.sql`; `01_funciones_escalares.sql`; `02_vistas.sql`; después `03_spi_employee.sql` a `14_sps_customer.sql` por número. 

Los objetos se organizan por entidad y autoría: Roa en Employee; Ángel en Product y parte de funciones/vistas; Edgar en Customer y crédito; las vistas son integraciones de contribuciones. `sps_customer` depende de V001 y `fn_EvaluarCredito`.
