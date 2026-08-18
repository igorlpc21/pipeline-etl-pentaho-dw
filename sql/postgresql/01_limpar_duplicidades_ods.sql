-- PostgreSQL | Limpeza da ODS e proteção contra duplicidades
-- Faça backup antes de executar em um ambiente real.

BEGIN;

CREATE TABLE IF NOT EXISTS ods.compras_desnormalizado_backup AS
SELECT * FROM ods.compras_desnormalizado;

WITH duplicadas AS (
    SELECT
        ctid,
        ROW_NUMBER() OVER (
            PARTITION BY id_compra
            ORDER BY ctid
        ) AS numero
    FROM ods.compras_desnormalizado
)
DELETE FROM ods.compras_desnormalizado AS origem
USING duplicadas
WHERE origem.ctid = duplicadas.ctid
  AND duplicadas.numero > 1;

DELETE FROM ods.compras_desnormalizado
WHERE id_compra IS NULL;

ALTER TABLE ods.compras_desnormalizado
    ALTER COLUMN id_compra SET NOT NULL;

CREATE UNIQUE INDEX IF NOT EXISTS ux_ods_compras_id_compra
    ON ods.compras_desnormalizado (id_compra);

COMMIT;

SELECT
    COUNT(*) AS total_linhas,
    COUNT(DISTINCT id_compra) AS compras_unicas
FROM ods.compras_desnormalizado;

