-- SQL Server | Views para consulta e validação do Data Warehouse

USE compras_normalizada;
GO

CREATE OR ALTER VIEW DW.vw_fato_compras_detalhada
AS
SELECT
    f.id_fato_compra,
    f.id_compra_origem,
    d.data_completa,
    d.ano,
    d.trimestre,
    d.mes,
    c.id_cliente_origem,
    c.nome_cliente,
    p.id_produto_origem,
    p.nome_produto,
    pg.id_forma_pagamento_origem,
    pg.descricao_pagamento,
    f.quantidade,
    f.quantidade_compras,
    f.preco_unitario,
    f.valor_bruto,
    f.total_pago
FROM DW.fato_compras AS f
INNER JOIN DW.dim_data AS d ON d.id_data = f.id_data
INNER JOIN DW.dim_cliente AS c ON c.id_cliente_dw = f.id_cliente_dw
INNER JOIN DW.dim_produto AS p ON p.id_produto_dw = f.id_produto_dw
INNER JOIN DW.dim_forma_pagamento AS pg
    ON pg.id_forma_pagamento_dw = f.id_forma_pagamento_dw;
GO

CREATE OR ALTER VIEW DW.vw_resumo_compras
AS
SELECT
    COUNT_BIG(*) AS total_compras,
    SUM(CAST(quantidade AS BIGINT)) AS quantidade_itens,
    SUM(valor_bruto) AS valor_bruto,
    SUM(total_pago) AS faturamento_total
FROM DW.fato_compras;
GO

