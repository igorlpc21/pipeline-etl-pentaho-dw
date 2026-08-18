-- SQL Server | Dimensões do modelo estrela

USE compras_normalizada;
GO

IF OBJECT_ID(N'DW.dim_cliente', N'U') IS NULL
BEGIN
    CREATE TABLE DW.dim_cliente (
        id_cliente_dw INT IDENTITY(1,1) NOT NULL,
        id_cliente_origem INT NOT NULL,
        nome_cliente NVARCHAR(100) NOT NULL,
        cpf_cliente NVARCHAR(14) NULL,
        CONSTRAINT PK_dim_cliente PRIMARY KEY (id_cliente_dw),
        CONSTRAINT UQ_dim_cliente_origem UNIQUE (id_cliente_origem)
    );
END;
GO

IF OBJECT_ID(N'DW.dim_produto', N'U') IS NULL
BEGIN
    CREATE TABLE DW.dim_produto (
        id_produto_dw INT IDENTITY(1,1) NOT NULL,
        id_produto_origem INT NOT NULL,
        nome_produto NVARCHAR(100) NOT NULL,
        CONSTRAINT PK_dim_produto PRIMARY KEY (id_produto_dw),
        CONSTRAINT UQ_dim_produto_origem UNIQUE (id_produto_origem)
    );
END;
GO

IF OBJECT_ID(N'DW.dim_forma_pagamento', N'U') IS NULL
BEGIN
    CREATE TABLE DW.dim_forma_pagamento (
        id_forma_pagamento_dw INT IDENTITY(1,1) NOT NULL,
        id_forma_pagamento_origem INT NOT NULL,
        descricao_pagamento NVARCHAR(50) NOT NULL,
        CONSTRAINT PK_dim_forma_pagamento PRIMARY KEY (id_forma_pagamento_dw),
        CONSTRAINT UQ_dim_forma_pagamento_origem UNIQUE (id_forma_pagamento_origem)
    );
END;
GO

IF OBJECT_ID(N'DW.dim_data', N'U') IS NULL
BEGIN
    CREATE TABLE DW.dim_data (
        id_data INT NOT NULL,
        data_completa DATE NOT NULL,
        dia TINYINT NOT NULL,
        mes TINYINT NOT NULL,
        nome_mes NVARCHAR(20) NOT NULL,
        trimestre TINYINT NOT NULL,
        semestre TINYINT NOT NULL,
        ano SMALLINT NOT NULL,
        CONSTRAINT PK_dim_data PRIMARY KEY (id_data),
        CONSTRAINT UQ_dim_data_completa UNIQUE (data_completa),
        CONSTRAINT CK_dim_data_mes CHECK (mes BETWEEN 1 AND 12),
        CONSTRAINT CK_dim_data_trimestre CHECK (trimestre BETWEEN 1 AND 4),
        CONSTRAINT CK_dim_data_semestre CHECK (semestre BETWEEN 1 AND 2)
    );
END;
GO

