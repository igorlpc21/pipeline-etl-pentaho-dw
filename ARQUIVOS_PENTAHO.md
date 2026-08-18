# Arquivos do Pentaho

Este repositório contém as transformações e o Job utilizados no projeto:

- `00_ods_postgres.ktr` — carga incremental da ODS;
- `01_carga_dimensoes.ktr` — carga das dimensões;
- `02_fato_compras.ktr` — construção da tabela fato;
- `03_csv_powerbi.ktr` — geração dos arquivos CSV;
- `04_carga_completa.kjb` — execução completa do pipeline.

Os arquivos `.ktr` e `.kjb` utilizam o formato XML do Pentaho Data Integration.