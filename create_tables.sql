SET NOCOUNT ON;
-- Drop existing objects if they exist (useful for reruns)
IF OBJECT_ID('dbo.OrderDetails', 'U') IS NOT NULL DROP TABLE dbo.OrderDetails;
IF OBJECT_ID('dbo.Orders', 'U') IS NOT NULL DROP TABLE dbo.Orders;
IF OBJECT_ID('dbo.GoodProperties', 'U') IS NOT NULL DROP TABLE dbo.GoodProperties;
IF OBJECT_ID('dbo.Goods', 'U') IS NOT NULL DROP TABLE dbo.Goods;
IF OBJECT_ID('dbo.Colors', 'U') IS NOT NULL DROP TABLE dbo.Colors;
IF OBJECT_ID('dbo.Agents', 'U') IS NOT NULL DROP TABLE dbo.Agents;

-- Agents
CREATE TABLE dbo.Agents (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(200) NOT NULL
);

-- Goods
CREATE TABLE dbo.Goods (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(200) NOT NULL
);

-- Colors
CREATE TABLE dbo.Colors (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(200) NOT NULL
);

-- Orders
CREATE TABLE dbo.Orders (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    AgentId INT NOT NULL,
    CreateDate DATE NOT NULL,
    CONSTRAINT FK_Orders_Agents FOREIGN KEY (AgentId) REFERENCES dbo.Agents(Id)
);

-- OrderDetails
CREATE TABLE dbo.OrderDetails (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    OrderId INT NOT NULL,
    GoodId INT NOT NULL,
    GoodCount INT NOT NULL CHECK (GoodCount >= 1),
    CONSTRAINT FK_OrderDetails_Orders FOREIGN KEY (OrderId) REFERENCES dbo.Orders(Id),
    CONSTRAINT FK_OrderDetails_Goods FOREIGN KEY (GoodId) REFERENCES dbo.Goods(Id)
);

-- GoodProperties (color history for goods)
CREATE TABLE dbo.GoodProperties (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    GoodId INT NOT NULL,
    ColorId INT NOT NULL,
    Bdate DATE NOT NULL, -- begin date inclusive
    Edate DATE NULL,     -- end date inclusive; NULL means current/ongoing
    CONSTRAINT FK_GP_Goods FOREIGN KEY (GoodId) REFERENCES dbo.Goods(Id),
    CONSTRAINT FK_GP_Colors FOREIGN KEY (ColorId) REFERENCES dbo.Colors(Id)
);

-- Useful indexes (basic suggestions; final recommendations in README)
CREATE INDEX IX_Orders_Agent_CreateDate ON dbo.Orders(AgentId, CreateDate);
CREATE INDEX IX_OrderDetails_OrderId ON dbo.OrderDetails(OrderId);
CREATE INDEX IX_OrderDetails_GoodId ON dbo.OrderDetails(GoodId);
CREATE INDEX IX_GP_Good_Bdate_Edate ON dbo.GoodProperties(GoodId, Bdate, Edate);
