/*
Migración V001 — Edgar Reyes
Agrega el límite directamente a Sales.Customer conforme a la decisión del equipo.
Reversible de forma no destructiva solo si antes no había datos en la columna.
*/
USE AdventureWorks2014;
GO
IF COL_LENGTH(N'Sales.Customer', N'CreditLimit') IS NULL
    ALTER TABLE Sales.Customer ADD CreditLimit decimal(19,2) NULL;
GO
