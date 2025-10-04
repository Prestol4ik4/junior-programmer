DECLARE @CheckDate DATE = '2021-05-10'; 
DECLARE @GoodName NVARCHAR(200) = N'Товар1';
DECLARE @ColorName NVARCHAR(200) = N'Цвет2';

-- 1) Список товаров, у которых на заданную дату не задан цвет.
SELECT g.Id AS GoodId, g.Name AS GoodName
FROM dbo.Goods g
LEFT JOIN dbo.GoodProperties gp
    ON gp.GoodId = g.Id
    AND gp.Bdate <= @CheckDate
    AND (gp.Edate IS NULL OR gp.Edate >= @CheckDate)
WHERE gp.Id IS NULL
ORDER BY g.Id;

-- 2) Проверка корректности: у каждого товара на любом периоде должен быть только один цвет.
SELECT DISTINCT gp1.GoodId, g.Name AS GoodName, gp1.Id AS GP1_Id, gp1.ColorId AS GP1_Color, gp1.Bdate AS GP1_Bdate, gp1.Edate AS GP1_Edate,
                               gp2.Id AS GP2_Id, gp2.ColorId AS GP2_Color, gp2.Bdate AS GP2_Bdate, gp2.Edate AS GP2_Edate
FROM dbo.GoodProperties gp1
JOIN dbo.GoodProperties gp2
    ON gp1.GoodId = gp2.GoodId
    AND gp1.Id < gp2.Id 
JOIN dbo.Goods g ON g.Id = gp1.GoodId
WHERE
    ISNULL(gp1.Edate, '9999-12-31') >= gp2.Bdate
    AND ISNULL(gp2.Edate, '9999-12-31') >= gp1.Bdate
ORDER BY gp1.GoodId, gp1.Id, gp2.Id;

-- 3) Список агентов, количество заказов которых за 2022 год более 10.
SELECT a.Id AS AgentId, a.Name AS AgentName, COUNT(o.Id) AS OrdersIn2022
FROM dbo.Agents a
JOIN dbo.Orders o ON o.AgentId = a.Id
    AND o.CreateDate >= '2022-01-01' AND o.CreateDate <= '2022-12-31'
GROUP BY a.Id, a.Name
HAVING COUNT(o.Id) > 10
ORDER BY OrdersIn2022 DESC;

-- 4) Список агентов, у которых в последнем заказе не было Товара1 Цветом2.

;WITH LastOrderPerAgent AS (
    SELECT o.AgentId, o.Id AS OrderId, o.CreateDate,
           ROW_NUMBER() OVER (PARTITION BY o.AgentId ORDER BY o.CreateDate DESC, o.Id DESC) AS rn
    FROM dbo.Orders o
)
, LastOrders AS (
    SELECT la.AgentId, la.OrderId, la.CreateDate
    FROM LastOrderPerAgent la WHERE la.rn = 1
)
, LastOrderTotals AS (
    SELECT lo.AgentId, lo.OrderId, lo.CreateDate, SUM(od.GoodCount) AS TotalUnits
    FROM LastOrders lo
    LEFT JOIN dbo.OrderDetails od ON od.OrderId = lo.OrderId
    GROUP BY lo.AgentId, lo.OrderId, lo.CreateDate
)
SELECT a.Id AS AgentId, a.Name AS AgentName, lot.OrderId AS LastOrderId, lot.CreateDate AS LastOrderDate, lot.TotalUnits
FROM LastOrderTotals lot
JOIN dbo.Agents a ON a.Id = lot.AgentId
WHERE NOT EXISTS (
   
    SELECT 1 FROM dbo.OrderDetails od
    JOIN dbo.Goods g ON g.Id = od.GoodId AND g.Name = @GoodName
    JOIN dbo.GoodProperties gp ON gp.GoodId = od.GoodId
        AND gp.Bdate <= lot.CreateDate AND (gp.Edate IS NULL OR gp.Edate >= lot.CreateDate)
    JOIN dbo.Colors c ON c.Id = gp.ColorId AND c.Name = @ColorName
    WHERE od.OrderId = lot.OrderId
)
ORDER BY a.Id;

-- 5) Количество купленных товаров накопительным итогом помесячно за период с 01.01.2023 по 31.03.2023.

WITH Months AS (
    SELECT CAST('2023-01-31' AS DATE) AS MonthEnd
    UNION ALL SELECT CAST('2023-02-28' AS DATE)
    UNION ALL SELECT CAST('2023-03-31' AS DATE)
), Monthly AS (
    SELECT m.MonthEnd, g.Id AS GoodId, g.Name AS GoodName,
           SUM(od.GoodCount) AS QtyInMonth
    FROM Months m
    CROSS JOIN dbo.Goods g
    LEFT JOIN dbo.OrderDetails od
        ON od.GoodId = g.Id
    LEFT JOIN dbo.Orders o ON o.Id = od.OrderId
        AND o.CreateDate >= DATEADD(DAY,1, EOMONTH(DATEADD(MONTH, -1, m.MonthEnd))) -- first day of month
        AND o.CreateDate <= m.MonthEnd
    WHERE 1=1
    GROUP BY m.MonthEnd, g.Id, g.Name
)
SELECT m.MonthEnd AS [Дата], m.GoodName AS [Наименование], COALESCE(m.QtyInMonth,0) AS [Кол-во в месяце],
       SUM(COALESCE(m.QtyInMonth,0)) OVER (PARTITION BY m.GoodId ORDER BY m.MonthEnd ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS [Итог]
FROM Monthly m
ORDER BY m.GoodName, m.MonthEnd;

