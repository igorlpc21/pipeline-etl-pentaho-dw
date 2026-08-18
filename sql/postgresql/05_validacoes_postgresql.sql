-- PostgreSQL | Validações da origem e da ODS

SELECT
    COUNT(*) AS total_linhas,
    COUNT(DISTINCT id_compra) AS compras_unicas
FROM ods.compras_desnormalizado;

SELECT id_compra, COUNT(*) AS quantidade
FROM ods.compras_desnormalizado
GROUP BY id_compra
HAVING COUNT(*) > 1
ORDER BY quantidade DESC, id_compra;

SELECT *
FROM ods.compras_desnormalizado
WHERE id_compra IS NULL
   OR data_compra IS NULL
   OR id_cliente IS NULL
   OR id_produto IS NULL
   OR id_forma_pagamento IS NULL;

SELECT
    COUNT(*) AS total_compras,
    SUM(quantidade) AS quantidade_itens,
    SUM(quantidade * preco_unitario) AS valor_bruto,
    SUM(total_pago) AS faturamento_total
FROM ods.compras_desnormalizado;

SELECT origem.id_compra
FROM public.compras_desnormalizado AS origem
LEFT JOIN ods.compras_desnormalizado AS destino
    ON destino.id_compra = origem.id_compra
WHERE destino.id_compra IS NULL
ORDER BY origem.id_compra;

