SET NOCOUNT ON;


INSERT INTO dbo.Agents (Name)
SELECT 'Агент' + CAST(number AS NVARCHAR(10))
FROM master..spt_values
WHERE type='P' AND number BETWEEN 1 AND 15;


INSERT INTO dbo.Goods (Name)
SELECT N'Товар' + CAST(number AS NVARCHAR(10))
FROM master..spt_values
WHERE type='P' AND number BETWEEN 1 AND 10;


INSERT INTO dbo.Colors (Name)
VALUES (N'Цвет1'), (N'Цвет2'), (N'Цвет3');


DECLARE @AgentId INT, @OrderCount INT, @i INT, @j INT;
DECLARE @OrderId INT;
DECLARE @StartDate DATE = '2020-01-01', @EndDate DATE = '2023-03-31';
DECLARE @DaysDiff INT = DATEDIFF(DAY, @StartDate, @EndDate);
DECLARE @LineCount INT;

DECLARE agent_cursor CURSOR LOCAL FAST_FORWARD FOR
SELECT Id FROM dbo.Agents;

OPEN agent_cursor;
FETCH NEXT FROM agent_cursor INTO @AgentId;
WHILE @@FETCH_STATUS = 0
BEGIN
    
    SET @OrderCount = (ABS(CHECKSUM(NEWID())) % 31) + 10; -- 0..30 -> +10 => 10..40
    SET @i = 1;
    WHILE @i <= @OrderCount
    BEGIN
        
        DECLARE @randDays INT = (ABS(CHECKSUM(NEWID())) % (@DaysDiff + 1));
        DECLARE @CreateDate DATE = DATEADD(DAY, @randDays, @StartDate);

        INSERT INTO dbo.Orders (AgentId, CreateDate) VALUES (@AgentId, @CreateDate);
        SET @OrderId = SCOPE_IDENTITY();

     
        SET @LineCount = (ABS(CHECKSUM(NEWID())) % 5) + 1;

        INSERT INTO dbo.OrderDetails (OrderId, GoodId, GoodCount)
        SELECT TOP (@LineCount) @OrderId, g.Id, (ABS(CHECKSUM(NEWID())) % 10) + 1
        FROM dbo.Goods g
        ORDER BY NEWID();

        SET @i = @i + 1;
    END;

    FETCH NEXT FROM agent_cursor INTO @AgentId;
END;
CLOSE agent_cursor;
DEALLOCATE agent_cursor;


DELETE FROM dbo.GoodProperties;


INSERT INTO dbo.GoodProperties (GoodId, ColorId, Bdate, Edate) VALUES
(1, 1, '2019-01-01', '2020-06-30'),
(1, 2, '2020-07-01', '2021-12-31'),
(1, 3, '2022-01-01', NULL); -- current


INSERT INTO dbo.GoodProperties (GoodId, ColorId, Bdate, Edate) VALUES
(2, 2, '2020-03-15', '2020-12-31'),
(2, 1, '2021-01-01', '2021-12-31'),
(2, 3, '2022-01-01', NULL);
/
INSERT INTO dbo.GoodProperties (GoodId, ColorId, Bdate, Edate) VALUES
(3, 3, '2020-05-01', '2020-12-31'),
(3, 1, '2021-01-01', NULL);

INSERT INTO dbo.GoodProperties (GoodId, ColorId, Bdate, Edate) VALUES
(4, 1, '2020-01-01', '2021-06-30'),
(4, 2, '2021-06-01', '2022-12-31'), 
(4, 3, '2023-01-01', NULL);

