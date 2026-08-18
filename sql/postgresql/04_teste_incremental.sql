-- PostgreSQL | Registro identificável para teste ponta a ponta
-- O WHERE NOT EXISTS permite repetir o teste sem duplicar.

INSERT INTO public.compras_desnormalizado (
    data_compra, id_cliente, nome_cliente, cpf_cliente,
    id_produto, nome_produto, preco_unitario, quantidade,
    id_forma_pagamento, descricao_pagamento, total_pago
)
SELECT
    DATE '2026-08-17',
    9991,
    'Cliente Teste ETL',
    '000.000.000-00',
    9991,
    'Produto Teste ETL',
    250.00,
    2,
    4,
    'PIX',
    500.00
WHERE NOT EXISTS (
    SELECT 1
    FROM public.compras_desnormalizado
    WHERE data_compra = DATE '2026-08-17'
      AND id_cliente = 9991
      AND id_produto = 9991
      AND total_pago = 500.00
);

SELECT
    id_compra, data_compra, nome_cliente, nome_produto,
    quantidade, preco_unitario, total_pago
FROM public.compras_desnormalizado
WHERE id_cliente = 9991
  AND id_produto = 9991
ORDER BY id_compra DESC;

