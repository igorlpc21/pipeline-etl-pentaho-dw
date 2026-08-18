# Pipeline ETL com Pentaho: PostgreSQL, ODS e Data Warehouse no SQL Server

Projeto de engenharia de dados desenvolvido para transformar uma tabela de compras desnormalizada em um Data Warehouse no modelo estrela. O processo utiliza PostgreSQL como origem e ODS, Pentaho Data Integration como ferramenta ETL e SQL Server como camada dimensional.

O projeto foi construído e testado localmente na pasta:

```text
C:\Users\igorl\Documents\Data Analytics\dw_pentaho
```

> O caminho acima documenta o ambiente de desenvolvimento. Dentro do Job, os arquivos devem ser chamados por caminhos relativos para que o projeto continue funcionando em outros computadores.

## Objetivos do projeto

- organizar os dados desnormalizados em dimensões e fato;
- preservar os códigos da origem e gerar chaves substitutas no DW;
- executar cargas incrementais sem duplicar registros;
- consultar dimensões com `Database Lookup`;
- validar contagens, unicidade, chaves e valores financeiros;
- gerar arquivos CSV separados para consumo analítico;
- organizar todo o processo em um Job executável.

## Arquitetura

```mermaid
flowchart TD
    A[PostgreSQL public] --> B[PostgreSQL ODS]
    B --> C[Pentaho Data Integration]
    C --> D[SQL Server - schema DW]
    D --> E[CSV por tabela]
```

## Modelo dimensional

```mermaid
erDiagram
    DIM_CLIENTE ||--o{ FATO_COMPRAS : cliente
    DIM_PRODUTO ||--o{ FATO_COMPRAS : produto
    DIM_FORMA_PAGAMENTO ||--o{ FATO_COMPRAS : pagamento
    DIM_DATA ||--o{ FATO_COMPRAS : data
```

Tabelas do Data Warehouse:

- `DW.dim_cliente`
- `DW.dim_produto`
- `DW.dim_forma_pagamento`
- `DW.dim_data`
- `DW.fato_compras`

A granularidade definida é **uma linha por compra**. A coluna `id_compra_origem` identifica a compra original e as colunas terminadas em `_dw` representam as chaves das dimensões.

## Estrutura do repositório

```text
dw_pentaho/
├── 00_ods_postgres.ktr
├── 01_carga_dimensoes.ktr
├── 02_fato_compras.ktr
├── 03_csv_powerbi.ktr
├── 04_carga_completa.kjb
├── ARQUIVOS_PENTAHO.md
├── sql/
│   ├── postgresql/
│   │   ├── 00_criar_origem_e_ods.sql
│   │   ├── 01_limpar_duplicidades_ods.sql
│   │   ├── 02_sincronizar_ods.sql
│   │   ├── 03_consultas_table_input.sql
│   │   ├── 04_teste_incremental.sql
│   │   └── 05_validacoes_postgresql.sql
│   └── sql_server/
│       ├── 00_criar_banco_e_schema.sql
│       ├── 01_criar_dimensoes.sql
│       ├── 02_criar_fato_compras.sql
│       ├── 03_criar_views_analiticas.sql
│       └── 04_validacoes_sql_server.sql
└── docs/images/
```

Os arquivos `.ktr` e `.kjb` precisam ser copiados da sua pasta original para a raiz do repositório antes da publicação.

## Ordem de execução

| Ordem | Componente | Responsabilidade |
|---:|---|---|
| 1 | SQL PostgreSQL | Criar e proteger a origem e a ODS |
| 2 | SQL Server | Criar banco, schema, dimensões, fato e views |
| 3 | `00_ods_postgres.ktr` | Atualizar a ODS a partir de `public` |
| 4 | `01_carga_dimensoes.ktr` | Atualizar cliente, produto, pagamento e data |
| 5 | `02_fato_compras.ktr` | Buscar as chaves dimensionais e gravar a fato |
| 6 | `03_csv_powerbi.ktr` | Gerar os arquivos CSV |
| 7 | `04_carga_completa.kjb` | Orquestrar as transformações na ordem correta |

## SQL PostgreSQL

Os scripts em [`sql/postgresql`](sql/postgresql) cuidam da origem, da ODS, das consultas usadas nos passos `Table Input`, do teste incremental e das validações.

Ordem recomendada:

1. `00_criar_origem_e_ods.sql`
2. `01_limpar_duplicidades_ods.sql`
3. `02_sincronizar_ods.sql`
4. `03_consultas_table_input.sql`
5. `04_teste_incremental.sql`, somente para teste
6. `05_validacoes_postgresql.sql`

## SQL Server

Os scripts em [`sql/sql_server`](sql/sql_server) criam o banco `compras_normalizada`, o schema `DW`, as quatro dimensões, a tabela fato, as restrições e duas views analíticas.

Ordem recomendada:

1. `00_criar_banco_e_schema.sql`
2. `01_criar_dimensoes.sql`
3. `02_criar_fato_compras.sql`
4. `03_criar_views_analiticas.sql`
5. `04_validacoes_sql_server.sql`

## Database Lookup e construção da fato

Cada `Database Lookup` recebe um código de origem, consulta a dimensão correspondente no SQL Server e acrescenta a chave do DW à linha da compra:

```text
id_cliente_origem          -> DW.dim_cliente          -> id_cliente_dw
id_produto_origem          -> DW.dim_produto          -> id_produto_dw
id_forma_pagamento_origem  -> DW.dim_forma_pagamento  -> id_forma_pagamento_dw
id_data                    -> DW.dim_data              -> id_data_dw
```

Os lookups precisam ficar em sequência. Assim, a linha chega ao `Insert/Update` da fato contendo todas as chaves necessárias.

![Fluxo final da tabela fato](docs/images/02_fluxo_fato_concluido.png)

## Mapeamento da tabela fato

| Coluna no SQL Server | Campo recebido pelo Pentaho |
|---|---|
| `id_compra_origem` | `id_compra_origem` |
| `id_data` | `id_data_dw` |
| `id_cliente_dw` | `id_cliente_dw` |
| `id_produto_dw` | `id_produto_dw` |
| `id_forma_pagamento_dw` | `id_forma_pagamento_dw` |
| `quantidade` | `quantidade` |
| `quantidade_compras` | `quantidade_compras` |
| `preco_unitario` | `preco_unitario` |
| `valor_bruto` | `valor_bruto` |
| `total_pago` | `total_pago` |

![Exemplo do mapeamento que precisou ser corrigido](docs/images/03_erro_mapeamento_fato.png)

## Principais dificuldades e soluções

| Problema | Causa | Solução aplicada |
|---|---|---|
| Pentaho conectava ao `master`, mas não encontrava o banco do projeto | SQL Server local e container Docker eram instâncias diferentes | Usar a mesma instância e confirmar servidor, porta e banco |
| Pentaho sugeria remover a chave `IDENTITY` | O botão **SQL** comparava a tabela com os campos do fluxo | Deixar a chave sob controle do SQL Server e executar a transformação normalmente |
| Código de origem chegava nulo no `Insert/Update` | A chave estava somente na área de pesquisa | Incluir o campo também na gravação com `Update = N` |
| A fato não recebia os registros | Campos físicos e campos do fluxo estavam misturados | Corrigir o mapeamento conforme a tabela anterior |
| A ODS chegou a 560 linhas para 70 compras | `Table Output` reinseria todos os registros | Limpar duplicidades, criar unicidade e usar carga incremental |
| A compra existia em `public`, mas não em `ods` | Os schemas representam camadas diferentes | Executar primeiro a carga da ODS |

![Diagnóstico da duplicidade na ODS](docs/images/04_duplicidade_ods.png)

## Teste incremental

Foi criada uma compra identificável com cliente e produto de teste, quantidade 2, preço unitário de 250,00 e total de 500,00. Após o Job, o registro foi localizado na origem, na ODS e na fato.

![Registro na origem PostgreSQL](docs/images/06_teste_origem.png)

![Registro na ODS](docs/images/07_teste_ods.png)

![Registro gravado na fato](docs/images/08_teste_fato.png)

O teste de idempotência consiste em executar novamente o mesmo Job sem alterar a origem. As contagens devem permanecer iguais.

## Resultados validados

Antes do teste incremental:

- 70 compras;
- 132 itens;
- 44.378,58 de faturamento.

Depois da nova compra, o resultado esperado passou para:

- 71 compras;
- 134 itens;
- 44.878,58 de faturamento.

![Métricas verificadas no Data Warehouse](docs/images/09_metricas_dw.png)

## Como configurar os caminhos no Job

Embora o projeto esteja salvo em:

```text
C:\Users\igorl\Documents\Data Analytics\dw_pentaho
```

utilize esta variável nas entradas do Job:

```text
${Internal.Entry.Current.Directory}/00_ods_postgres.ktr
${Internal.Entry.Current.Directory}/01_carga_dimensoes.ktr
${Internal.Entry.Current.Directory}/02_fato_compras.ktr
${Internal.Entry.Current.Directory}/03_csv_powerbi.ktr
```

Isso evita que o Job fique preso ao nome do usuário ou à estrutura de pastas de uma única máquina.

## Segurança

Este repositório não contém senhas. Para publicar com segurança:

- revise as conexões salvas nos arquivos `.ktr` e `.kjb`;
- não publique arquivos `.env`, `.properties` ou configurações com credenciais;
- substitua senhas por variáveis de ambiente ou parâmetros do Pentaho;
- nunca escreva a senha do PostgreSQL ou do usuário `sa` no README;
- mantenha apenas host, porta e nome do banco quando forem necessários para documentação.

Exemplo sem credenciais:

```text
Conexão PostgreSQL: postgres_ods
Banco PostgreSQL: compras
Conexão SQL Server: sqlserver_dw
Banco SQL Server: compras_normalizada
Schema de destino: DW
```

## Como exportar o projeto Pentaho em XML

Os arquivos do Pentaho já utilizam XML:

- `.ktr`: transformação;
- `.kjb`: Job.

Com o Job principal aberto no Spoon:

1. salve todos os arquivos na pasta `dw_pentaho`;
2. use caminhos relativos nas entradas do Job;
3. acesse **File > Export all linked resources to XML**;
4. gere o arquivo ZIP;
5. confirme que o `.kjb` e todos os `.ktr` foram incluídos.

## Autor

Francisco Igor Monteiro Silva

- GitHub: [igorlpc21](https://github.com/igorlpc21)
- Medium: [igorl-analistadedados.medium.com](https://igorl-analistadedados.medium.com/)
- LinkedIn: [linkedin.com/in/igor-analistadedados](https://www.linkedin.com/in/igor-analistadedados) 

