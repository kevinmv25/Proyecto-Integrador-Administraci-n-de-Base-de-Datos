USE AdventureWorks2014;

IF COL_LENGTH(N'Sales.Customer', N'CreditLimit') IS NULL
BEGIN
    ALTER TABLE Sales.Customer
    ADD CreditLimit DECIMAL(19, 2) NULL;
END;
