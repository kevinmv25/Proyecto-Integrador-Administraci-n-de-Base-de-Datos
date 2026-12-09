EXEC AdventureWorks2014.sys.sp_executesql N'
CREATE OR ALTER FUNCTION Sales.fn_credit_approval
(
    @CreditLimit DECIMAL(19, 2)
)
RETURNS VARCHAR(11)
AS
BEGIN
    RETURN CASE
        WHEN @CreditLimit >= 7500.00 THEN ''Aprobado''
        ELSE ''No aprobado''
    END;
END;';
