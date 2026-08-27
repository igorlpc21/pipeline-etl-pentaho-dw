<div align="center">

# 🔄 ETL & Data Warehouse com Pentaho

### PostgreSQL • Pentaho Data Integration • SQL Server • ODS • Star Schema

Pipeline ETL desenvolvido para transformar dados transacionais desnormalizados em um **Data Warehouse dimensional**, utilizando PostgreSQL como origem e ODS, Pentaho para integração e SQL Server como camada analítica.

</div>

---

## 🎯 Visão do projeto

Este projeto representa um cenário completo de integração de dados, partindo de uma base operacional de compras e chegando a uma estrutura dimensional preparada para análise.

O pipeline foi construído para demonstrar competências em:

`ETL` `Data Warehouse` `SQL` `Pentaho` `PostgreSQL` `SQL Server` `Modelagem Dimensional` `Data Quality`

---

## 🏗️ Arquitetura

```mermaid
flowchart LR
    A[(PostgreSQL<br>Origem)] --> B[(ODS)]
    B --> C[Pentaho<br>Data Integration]
    C --> D[(SQL Server<br>Data Warehouse)]
    D --> E[Views Analíticas]
    D --> F[Arquivos CSV]
```

### Fluxo

```text
Dados operacionais
       ↓
PostgreSQL
       ↓
ODS
       ↓
Pentaho Data Integration
       ↓
Transformação + Lookup
       ↓
Data Warehouse
       ↓
Validação e consumo analítico
```

---

## 🧠 Competências demonstradas

| Competência | Aplicação no projeto |
|---|---|
| ETL | Extração, transformação e carga entre bancos |
| SQL | Criação, consulta, validação e controle de dados |
| ODS | Camada intermediária entre origem e DW |
| Data Warehouse | Estrutura analítica no SQL Server |
| Star Schema | Modelagem com dimensões e tabela fato |
| Surrogate Keys | Geração e utilização de chaves dimensionais |
| Database Lookup | Resolução de chaves no Pentaho |
| Incremental Load | Processamento sem recarga completa |
| Data Quality | Validação de contagens, duplicidades e valores |
| Idempotência | Execuções repetidas sem duplicação |

---

## ⭐ Modelo dimensional

```mermaid
erDiagram
    DIM_CLIENTE ||--o{ FATO_COMPRAS : cliente
    DIM_PRODUTO ||--o{ FATO_COMPRAS : produto
    DIM_FORMA_PAGAMENTO ||--o{ FATO_COMPRAS : pagamento
    DIM_DATA ||--o{ FATO_COMPRAS : data
```

### Dimensões

```text
dim_cliente
dim_produto
dim_forma_pagamento
dim_data
```

### Tabela fato

```text
fato_compras
```

Granularidade:

> Uma linha representa uma compra registrada no processo analítico.

---

## ⚙️ Pipeline ETL

O processo foi dividido em transformações independentes e posteriormente orquestrado por um Job principal.

```text
00_ods_postgres.ktr
        ↓
01_carga_dimensoes.ktr
        ↓
02_fato_compras.ktr
        ↓
03_csv_powerbi.ktr
        ↓
04_carga_completa.kjb
```

### Responsabilidades

| Etapa | Responsabilidade |
|---|---|
| ODS | Sincronizar dados da origem |
| Dimensões | Carregar entidades dimensionais |
| Fato | Resolver FKs e carregar métricas |
| Exportação | Gerar arquivos analíticos |
| Job | Orquestrar todo o processo |

---

## 🔎 Resolução de chaves dimensionais

Para construção da tabela fato, o Pentaho utiliza `Database Lookup`.

```text
id_cliente_origem
        ↓
dim_cliente
        ↓
id_cliente_dw
```

O mesmo processo é aplicado a:

```text
cliente
produto
forma de pagamento
data
```

Após os Lookups, o registro chega à tabela fato contendo todas as referências dimensionais.

---

## 📊 Medidas da fato

A tabela `fato_compras` mantém informações como:

```text
quantidade
quantidade_compras
preco_unitario
valor_bruto
total_pago
```

Essas métricas permitem análises posteriores de volume, ticket, faturamento e comportamento de compra.

---

## 🔄 Carga incremental

Um dos principais objetivos do pipeline foi evitar a reinserção completa dos dados.

A estratégia permite:

```text
Nova compra
   ↓
Origem
   ↓
ODS
   ↓
Dimensões
   ↓
Fato
```

Registros já processados permanecem inalterados.

Isso torna o processo mais próximo de um cenário real de integração.

---

## ✅ Validação do pipeline

Foram realizados testes de:

- contagem de registros;
- unicidade;
- integridade das chaves;
- duplicidade;
- valores financeiros;
- carregamento incremental;
- idempotência.

### Teste incremental

Antes:

```text
70 compras
132 itens
R$ 44.378,58
```

Após inclusão de uma nova compra:

```text
71 compras
134 itens
R$ 44.878,58
```

A execução subsequente do Job manteve as mesmas contagens, confirmando o comportamento idempotente.

---

## 🧯 Problemas investigados

Durante o desenvolvimento foram tratados problemas reais de integração.

| Problema | Solução |
|---|---|
| Instâncias SQL Server diferentes | Padronização da conexão |
| Duplicidade na ODS | Restrição de unicidade + carga incremental |
| Campos nulos na fato | Correção dos mappings |
| Chaves não resolvidas | Ajuste de Database Lookup |
| Job dependente do computador | Uso de caminhos relativos |

Esses cenários ajudaram a trabalhar não apenas a construção do pipeline, mas também **diagnóstico e troubleshooting de dados**.

---

## 📂 Estrutura

```text
pipeline-etl-pentaho-dw/
│
├── 00_ods_postgres.ktr
├── 01_carga_dimensoes.ktr
├── 02_fato_compras.ktr
├── 03_csv_powerbi.ktr
├── 04_carga_completa.kjb
│
├── sql/
│   ├── postgresql/
│   └── sql_server/
│
└── docs/
    └── images/
```

---

## 🛠️ Stack

<div align="center">

<img src="https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white"/>
<img src="https://img.shields.io/badge/Pentaho-ETL-005BA1?style=for-the-badge"/>
<img src="https://img.shields.io/badge/SQL%20Server-CC2927?style=for-the-badge"/>
<img src="https://img.shields.io/badge/SQL-Data-4479A1?style=for-the-badge"/>
<img src="https://img.shields.io/badge/Data%20Warehouse-Star%20Schema-181717?style=for-the-badge"/>

</div>

---

## 💡 Principais aprendizados

Este projeto consolidou conhecimentos de:

- ETL;
- integração entre diferentes SGBDs;
- ODS;
- Data Warehouse;
- modelagem dimensional;
- Star Schema;
- surrogate keys;
- incremental load;
- Database Lookup;
- validação de dados;
- troubleshooting;
- idempotência.

Mais do que mover dados entre bancos, o projeto demonstra a construção de um fluxo controlado, reproduzível e preparado para consumo analítico.

---

<div align="center">

### Igor Monteiro

**Data Analytics • Business Intelligence • Data Engineering**

[LinkedIn](https://www.linkedin.com/in/igor-analistadedados) •
[GitHub](https://github.com/igorlpc21)

</div>
