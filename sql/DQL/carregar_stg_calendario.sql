DECLARE @DataInicial DATE = '${DATA_INICIAL}';
DECLARE @DataFinal DATE = '${DATA_FINAL}';

;WITH Calendario AS (
    SELECT @DataInicial AS data

    UNION ALL

    SELECT DATEADD(DAY, 1, data)
    FROM Calendario
    WHERE data < @DataFinal
)

SELECT
    data
FROM Calendario
OPTION (MAXRECURSION 0);