/*
Proyecto integrador ABD — Migración de Customer
Archivo: migraciones/V001__agregar_credit_limit_a_customer.sql
Equipo: Edgar Reyes

Agrega CreditLimit a Sales.Customer mediante ALTER TABLE, de forma versionada e idempotente.

Precondiciones: AdventureWorks2014 restaurada.
Parámetros y resultados esperados: no recibe parámetros; Sales.Customer incluye CreditLimit decimal(19,2) NULL.
Evidencia de ejecución: validar la columna y ejecutar la migración dos veces en SQL Server.
*/
USE AdventureWorks2014;
GO
IF COL_LENGTH(N'Sales.Customer', N'CreditLimit') IS NULL
    ALTER TABLE Sales.Customer ADD CreditLimit decimal(19,2) NULL;
GO
