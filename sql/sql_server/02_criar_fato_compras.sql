-- SQL Server | Tabela fato de compras
-- Granularidade: uma linha por id_compra_origem.

USE compras_normalizada;
GO

IF OBJECT_ID(N'DW.fato_compras', N'U') IS NULL
BEGIN
    CREATE TABLE DW.fato_compras (
        id_fato_compra BIGINT IDENTITY(1,1) NOT NULL,
        id_compra_origem INT NOT NULL,
        id_data INT NOT NULL,
        id_cliente_dw INT NOT NULL,
        id_produto_dw INT NOT NULL,
        id_forma_pagamento_dw INT NOT NULL,
        quantidade INT NOT NULL,
        quantidade_compras INT NOT NULL
            CONSTRAINT DF_fato_quantidade_compras DEFAULT (1),
        preco_unitario DECIMAL(10,2) NOT NULL,
        valor_bruto DECIMAL(12,2) NOT NULL,
        total_pago DECIMAL(12,2) NOT NULL,
        CONSTRAINT PK_fato_compras PRIMARY KEY (id_fato_compra),
        CONSTRAINT UQ_fato_id_compra_origem UNIQUE (id_compra_origem),
        CONSTRAINT FK_fato_dim_data FOREIGN KEY (id_data)
            REFERENCES DW.dim_data (id_data),
        CONSTRAINT FK_fato_dim_cliente FOREIGN KEY (id_cliente_dw)
            REFERENCES DW.dim_cliente (id_cliente_dw),
        CONSTRAINT FK_fato_dim_produto FOREIGN KEY (id_produto_dw)
            REFERENCES DW.dim_produto (id_produto_dw),
        CONSTRAINT FK_fato_dim_forma_pagamento FOREIGN KEY (id_forma_pagamento_dw)
            REFERENCES DW.dim_forma_pagamento (id_forma_pagamento_dw),
        CONSTRAINT CK_fato_quantidade CHECK (quantidade > 0),
        CONSTRAINT CK_fato_quantidade_compras CHECK (quantidade_compras = 1),
        CONSTRAINT CK_fato_preco_unitario CHECK (preco_unitario >= 0),
        CONSTRAINT CK_fato_valor_bruto CHECK (valor_bruto >= 0),
        CONSTRAINT CK_fato_total_pago CHECK (total_pago >= 0)
    );
END;
GO

