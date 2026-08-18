-- SQL Server | Validações das dimensões e da tabela fato

USE compras_normalizada;
GO

SELECT 'dim_cliente' AS tabela, COUNT(*) AS quantidade FROM DW.dim_cliente
UNION ALL
SELECT 'dim_produto', COUNT(*) FROM DW.dim_produto
UNION ALL
SELECT 'dim_forma_pagamento', COUNT(*) FROM DW.dim_forma_pagamento
UNION ALL
SELECT 'dim_data', COUNT(*) FROM DW.dim_data
UNION ALL
SELECT 'fato_compras', COUNT(*) FROM DW.fato_compras;

SELECT id_compra_origem, COUNT(*) AS quantidade
FROM DW.fato_compras
GROUP BY id_compra_origem
HAVING COUNT(*) > 1;

SELECT *
FROM DW.fato_compras
WHERE id_data IS NULL
   OR id_cliente_dw IS NULL
   OR id_produto_dw IS NULL
   OR id_forma_pagamento_dw IS NULL;

SELECT
    COUNT(*) AS total_compras,
    SUM(quantidade) AS quantidade_itens,
    SUM(valor_bruto) AS valor_bruto,
    SUM(total_pago) AS faturamento_total
FROM DW.fato_compras;

SELECT *
FROM DW.vw_fato_compras_detalhada
WHERE id_cliente_origem = 9991
  AND id_produto_origem = 9991;

