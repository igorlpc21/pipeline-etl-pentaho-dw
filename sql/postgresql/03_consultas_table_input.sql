-- PostgreSQL | Consultas usadas nos passos Table Input do Pentaho
-- Execute cada SELECT separadamente no passo correspondente.

-- DIM_CLIENTE
SELECT DISTINCT
    id_cliente AS id_cliente_origem,
    TRIM(nome_cliente) AS nome_cliente,
    NULLIF(TRIM(cpf_cliente), '') AS cpf_cliente
FROM ods.compras_desnormalizado
WHERE id_cliente IS NOT NULL
ORDER BY id_cliente_origem;

-- DIM_PRODUTO
SELECT DISTINCT
    id_produto AS id_produto_origem,
    TRIM(nome_produto) AS nome_produto
FROM ods.compras_desnormalizado
WHERE id_produto IS NOT NULL
ORDER BY id_produto_origem;

-- DIM_FORMA_PAGAMENTO
SELECT DISTINCT
    id_forma_pagamento AS id_forma_pagamento_origem,
    TRIM(descricao_pagamento) AS descricao_pagamento
FROM ods.compras_desnormalizado
WHERE id_forma_pagamento IS NOT NULL
ORDER BY id_forma_pagamento_origem;

-- DIM_DATA
SELECT DISTINCT
    CAST(TO_CHAR(data_compra, 'YYYYMMDD') AS INTEGER) AS id_data,
    data_compra AS data_completa,
    EXTRACT(DAY FROM data_compra)::INTEGER AS dia,
    EXTRACT(MONTH FROM data_compra)::INTEGER AS mes,
    CASE EXTRACT(MONTH FROM data_compra)::INTEGER
        WHEN 1 THEN 'Janeiro' WHEN 2 THEN 'Fevereiro'
        WHEN 3 THEN 'Marco' WHEN 4 THEN 'Abril'
        WHEN 5 THEN 'Maio' WHEN 6 THEN 'Junho'
        WHEN 7 THEN 'Julho' WHEN 8 THEN 'Agosto'
        WHEN 9 THEN 'Setembro' WHEN 10 THEN 'Outubro'
        WHEN 11 THEN 'Novembro' WHEN 12 THEN 'Dezembro'
    END AS nome_mes,
    EXTRACT(QUARTER FROM data_compra)::INTEGER AS trimestre,
    CASE WHEN EXTRACT(MONTH FROM data_compra) <= 6 THEN 1 ELSE 2 END AS semestre,
    EXTRACT(YEAR FROM data_compra)::INTEGER AS ano
FROM ods.compras_desnormalizado
WHERE data_compra IS NOT NULL
ORDER BY id_data;

-- FATO_COMPRAS
SELECT DISTINCT
    id_compra AS id_compra_origem,
    CAST(TO_CHAR(data_compra, 'YYYYMMDD') AS INTEGER) AS id_data,
    id_cliente AS id_cliente_origem,
    id_produto AS id_produto_origem,
    id_forma_pagamento AS id_forma_pagamento_origem,
    quantidade,
    1::INTEGER AS quantidade_compras,
    preco_unitario,
    ROUND(quantidade * preco_unitario, 2) AS valor_bruto,
    total_pago
FROM ods.compras_desnormalizado
WHERE id_compra IS NOT NULL
  AND data_compra IS NOT NULL
  AND id_cliente IS NOT NULL
  AND id_produto IS NOT NULL
  AND id_forma_pagamento IS NOT NULL
ORDER BY id_compra_origem;

