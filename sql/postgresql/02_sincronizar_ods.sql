-- PostgreSQL | Carga incremental da origem para a ODS
-- Representa em SQL o comportamento do Insert/Update do Pentaho.

INSERT INTO ods.compras_desnormalizado (
    id_compra, data_compra, id_cliente, nome_cliente, cpf_cliente,
    id_produto, nome_produto, preco_unitario, quantidade,
    id_forma_pagamento, descricao_pagamento, total_pago
)
SELECT
    id_compra,
    data_compra,
    id_cliente,
    TRIM(nome_cliente),
    NULLIF(TRIM(cpf_cliente), ''),
    id_produto,
    TRIM(nome_produto),
    preco_unitario,
    quantidade,
    id_forma_pagamento,
    TRIM(descricao_pagamento),
    total_pago
FROM public.compras_desnormalizado
WHERE id_compra IS NOT NULL
ON CONFLICT (id_compra)
DO UPDATE SET
    data_compra = EXCLUDED.data_compra,
    id_cliente = EXCLUDED.id_cliente,
    nome_cliente = EXCLUDED.nome_cliente,
    cpf_cliente = EXCLUDED.cpf_cliente,
    id_produto = EXCLUDED.id_produto,
    nome_produto = EXCLUDED.nome_produto,
    preco_unitario = EXCLUDED.preco_unitario,
    quantidade = EXCLUDED.quantidade,
    id_forma_pagamento = EXCLUDED.id_forma_pagamento,
    descricao_pagamento = EXCLUDED.descricao_pagamento,
    total_pago = EXCLUDED.total_pago;

