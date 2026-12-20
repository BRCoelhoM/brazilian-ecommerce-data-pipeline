# Dicionário de Dados — Brazilian E-commerce Data Pipeline

## 1. Visão geral

Este documento descreve a estrutura das tabelas das camadas RAW, STAGING, DW e AUDIT do projeto Brazilian E-commerce Data Pipeline, desenvolvido com o dataset público da Olist.

O dicionário apresenta as principais características das tabelas, os nomes das colunas, os tipos de dados, as transformações realizadas entre as camadas e as estruturas utilizadas para monitoramento e auditoria.

O banco de dados utilizado é o SQL Server, na base `ProjetoEcommerce`.

## 2. Camada RAW

A camada RAW armazena os dados provenientes dos arquivos CSV originais, preservando o histórico de todas as cargas realizadas.

### Características

- Os campos provenientes dos arquivos CSV são carregados como `VARCHAR`.
- As colunas originais permitem valores nulos.
- Os nomes originais das colunas são preservados.
- São adicionadas colunas técnicas para identificação e rastreabilidade de cada carga.
- Cada nova ingestão é armazenada sem substituir os registros das cargas anteriores.
- A tipagem e a padronização dos dados são realizadas posteriormente na camada STAGING.

### 2.1 Tabelas RAW

| Tabela | Descrição |
|---|---|
| customers | Informações dos clientes e localização. |
| geolocation | Coordenadas geográficas associadas aos CEPs. |
| orders | Informações e datas dos pedidos. |
| order_items | Produtos associados aos pedidos. |
| order_payments | Informações sobre pagamentos. |
| order_reviews | Avaliações e comentários dos pedidos. |
| products | Cadastro e características dos produtos. |
| sellers | Cadastro e localização dos vendedores. |
| product_category_translation | Tradução das categorias dos produtos. |

### 2.2 Colunas técnicas de controle de carga

Todas as tabelas RAW possuem três colunas adicionais para controle e rastreabilidade das ingestões.

| Coluna | Tipo SQL Server | Descrição |
|---|---|---|
| id_carga | UNIQUEIDENTIFIER | Identificador único da execução de carga RAW. |
| data_carga | DATETIME2(7) | Data e horário associados à execução da carga. |
| arquivo_origem | VARCHAR(255) | Identificação do arquivo CSV de origem do registro. |

O identificador `id_carga` permite relacionar os registros inseridos nas tabelas RAW à respectiva execução registrada em `audit.log_carga_raw`.

## 3. Camada STAGING

A camada STAGING recebe os dados da RAW e realiza os tratamentos necessários por meio do Apache Hop.

Diferentemente da RAW, que mantém o histórico das ingestões, a STAGING mantém os dados correspondentes à carga mais recente.

### Características

- Conversão dos tipos de dados.
- Padronização de identificadores e campos textuais.
- Tratamento de datas e valores numéricos.
- Aplicação de restrições de nulidade conforme a estrutura definida para cada tabela.
- Padronização de nomes de colunas.
- Geração de tabelas auxiliares para suporte à modelagem analítica.
- Preparação dos dados para transformação e modelagem no dbt Core.

### 3.1 customers

Descrição: informações cadastrais dos clientes.

| Coluna | Tipo SQL Server | Nulo? |
|---|---|---|
| customer_id | VARCHAR(32) | Não |
| customer_unique_id | VARCHAR(32) | Não |
| customer_zip_code_prefix | VARCHAR(5) | Não |
| customer_city | VARCHAR(150) | Não |
| customer_state | CHAR(2) | Não |

### 3.2 geolocation

Descrição: informações geográficas associadas aos códigos postais.

| Coluna | Tipo SQL Server | Nulo? |
|---|---|---|
| geolocation_zip_code_prefix | VARCHAR(5) | Não |
| geolocation_lat | DECIMAL(38,20) | Não |
| geolocation_lng | DECIMAL(38,20) | Não |
| geolocation_city | VARCHAR(150) | Não |
| geolocation_state | CHAR(2) | Não |

### 3.3 orders

Descrição: informações dos pedidos e seus respectivos eventos temporais.

| Coluna | Tipo SQL Server | Nulo? |
|---|---|---|
| order_id | VARCHAR(32) | Não |
| customer_id | VARCHAR(32) | Não |
| order_status | VARCHAR(20) | Sim |
| order_purchase_timestamp | DATETIME2 | Sim |
| order_approved_at | DATETIME2 | Sim |
| order_delivered_carrier_date | DATETIME2 | Sim |
| order_delivered_customer_date | DATETIME2 | Sim |
| order_estimated_delivery_date | DATETIME2 | Sim |

### 3.4 order_items

Descrição: itens comercializados em cada pedido.

| Coluna | Tipo SQL Server | Nulo? |
|---|---|---|
| order_id | VARCHAR(32) | Não |
| order_item_id | INT | Não |
| product_id | VARCHAR(32) | Não |
| seller_id | VARCHAR(32) | Não |
| shipping_limit_date | DATETIME2 | Não |
| price | DECIMAL(18,2) | Não |
| freight_value | DECIMAL(18,2) | Não |

### 3.5 order_payments

Descrição: informações financeiras e modalidades de pagamento dos pedidos.

| Coluna | Tipo SQL Server | Nulo? |
|---|---|---|
| order_id | VARCHAR(32) | Não |
| payment_sequential | INT | Não |
| payment_type | VARCHAR(20) | Não |
| payment_installments | INT | Não |
| payment_value | DECIMAL(18,2) | Não |

### 3.6 order_reviews

Descrição: avaliações e comentários realizados pelos clientes.

| Coluna | Tipo SQL Server | Nulo? |
|---|---|---|
| review_sk | INT | Não |
| review_id | VARCHAR(32) | Não |
| order_id | VARCHAR(32) | Não |
| score | TINYINT | Não |
| creation_date | DATETIME2 | Não |
| answer_timestamp | DATETIME2 | Não |
| title | VARCHAR(255) | Sim |
| message | VARCHAR(MAX) | Sim |

Observações:

- `review_sk` é um identificador técnico adicionado na camada STAGING.
- `review_score` foi padronizado para `score`.
- Os campos `review_creation_date` e `review_answer_timestamp` foram padronizados para `creation_date` e `answer_timestamp`, respectivamente.

### 3.7 products

Descrição: cadastro e características físicas dos produtos.

| Coluna | Tipo SQL Server | Nulo? |
|---|---|---|
| product_id | VARCHAR(32) | Não |
| product_category_name | VARCHAR(100) | Sim |
| product_name_lenght | INT | Sim |
| product_description_lenght | INT | Sim |
| product_photos_qty | INT | Sim |
| product_weight_g | INT | Sim |
| product_length_cm | INT | Sim |
| product_height_cm | INT | Sim |
| product_width_cm | INT | Sim |

Observação: os nomes `product_name_lenght` e `product_description_lenght` foram preservados conforme a estrutura original do dataset.

### 3.8 sellers

Descrição: informações cadastrais e localização dos vendedores.

| Coluna | Tipo SQL Server | Nulo? |
|---|---|---|
| seller_id | VARCHAR(32) | Não |
| seller_zip_code_prefix | VARCHAR(5) | Não |
| seller_city | VARCHAR(100) | Não |
| seller_state | CHAR(2) | Não |

### 3.9 product_category_translation

Descrição: relacionamento entre os nomes originais das categorias e suas traduções em inglês.

| Coluna | Tipo SQL Server | Nulo? |
|---|---|---|
| product_category_name | VARCHAR(100) | Não |
| product_category_name_english | VARCHAR(100) | Não |

### 3.10 calendario

Descrição: tabela auxiliar de referência temporal gerada pelo Apache Hop, utilizada como suporte à modelagem dimensional e às análises temporais.

| Coluna | Tipo SQL Server | Nulo? |
|---|---|---|
| data | DATE | Não |
| anomes | INT | Sim |
| ano | INT | Sim |
| mes | INT | Sim |
| dia | INT | Sim |
| diasemana | INT | Sim |
| diautil | INT | Sim |

A tabela é gerada a partir de um intervalo de datas parametrizado, contemplando o período de referência definido para o projeto.

## 4. Camada DW

A camada DW contém o modelo dimensional desenvolvido com dbt Core, organizado em dimensões e tabelas fato.

Os modelos são materializados como tabelas no schema `dw`, utilizando o processo `dbt build` para executar as transformações e os testes de qualidade definidos no projeto.

### 4.1 Modelos dimensionais

| Tabela | Descrição | Chave primária |
|---|---|---|
| dim_calendario | Dimensão de referência temporal. | date_key |
| dim_customers | Dimensão de clientes. | customer_id |
| dim_products | Dimensão de produtos. | product_id |
| dim_sellers | Dimensão de vendedores. | seller_id |

A dimensão `dim_calendario` utiliza a coluna `date_key`, uma chave numérica no formato `AAAAMMDD`, derivada da data de referência.

### 4.2 Tabelas fato

| Tabela | Descrição | Chave primária |
|---|---|---|
| fact_orders | Fatos relacionados aos pedidos. | order_id |
| fact_order_items | Fatos relacionados aos itens dos pedidos. | order_id + order_item_id |
| fact_payments | Fatos relacionados aos pagamentos dos pedidos. | order_id + payment_sequential |
| fact_reviews | Fatos relacionados às avaliações dos pedidos. | order_id + review_id |

### 4.3 Integridade e relacionamentos

O Data Warehouse possui restrições físicas de Primary Key (PK) e Foreign Key (FK), implementadas diretamente no SQL Server.

As chaves primárias são definidas conforme a granularidade de cada tabela, incluindo chaves simples e compostas.

As principais relações físicas entre as tabelas são:

| Tabela de origem | Coluna | Tabela referenciada | Coluna |
|---|---|---|---|
| fact_order_items | date_key | dim_calendario | date_key |
| fact_order_items | customer_id | dim_customers | customer_id |
| fact_order_items | product_id | dim_products | product_id |
| fact_order_items | seller_id | dim_sellers | seller_id |
| fact_order_items | order_id | fact_orders | order_id |
| fact_orders | customer_id | dim_customers | customer_id |
| fact_payments | order_id | fact_orders | order_id |
| fact_reviews | order_id | fact_orders | order_id |

Além das restrições físicas, o dbt possui testes de unicidade (`unique`), nulidade (`not_null`) e integridade referencial (`relationships`), utilizados para validar os modelos e seus relacionamentos.

Também existe uma validação lógica entre `fact_orders.order_purchase_date` e `dim_calendario.data`, implementada por teste do dbt.

## 5. Camada AUDIT

A camada AUDIT concentra as estruturas de monitoramento e rastreabilidade das execuções do pipeline.

Ela atua de forma transversal às demais camadas, registrando informações sobre as cargas RAW e as execuções dos workflows e pipelines do Apache Hop.

### 5.1 log_carga_raw

Tabela: `audit.log_carga_raw`

Responsável por registrar o histórico das cargas realizadas pelo Python na camada RAW.

| Coluna | Descrição |
|---|---|
| id_carga | Identificador único da execução de carga. |
| data_inicio | Data e horário de início da carga. |
| data_fim | Data e horário de término da carga. |
| status | Estado da execução, como Running, Success ou Falha. |
| registros_gravados | Quantidade de registros gravados na execução. |
| mensagem | Mensagem associada à execução. |

### 5.2 log_execucao

Tabela: `audit.log_execucao`

Responsável por registrar as execuções dos workflows e pipelines do Apache Hop.

A estrutura contempla informações de identificação dos processos, períodos de execução, status, quantidades de registros processados e mensagens de acompanhamento.

Entre os principais campos registrados estão:

| Coluna | Descrição |
|---|---|
| id_execucao | Identificação da execução. |
| nome_workflow | Nome do Workflow. |
| Nome_pipeline | Nome do pipeline. |
| data_inicio | Data e horário de início da carga. |
| data_fim | Data e horário de término da carga. |
| status | Estado da execução, como Running, Success ou Falha. |
| registros_lidos | Quantidade de registros lidos na execução. |
| registros_gravados | Quantidade de registros gravados na execução. |
| mensagem | Mensagens de execução. |
| workflow_log_channel_id |  Identificadores de canais de logging do Apache Hop. |


## 6. Resumo das transformações RAW → STAGING

| Transformação | Exemplo |
|---|---|
| Conversão de texto para inteiro | `payment_installments` |
| Conversão de texto para decimal | `price`, `freight_value` |
| Conversão de texto para data | `order_purchase_timestamp` |
| Conversão de coordenadas | `geolocation_lat`, `geolocation_lng` |
| Padronização de identificadores | IDs convertidos para `VARCHAR(32)` |
| Padronização de estados | Estados convertidos para `CHAR(2)` |
| Padronização de colunas | `review_score` → `score` |
| Padronização de datas de avaliação | `review_creation_date` → `creation_date` |
| Padronização de datas de resposta | `review_answer_timestamp` → `answer_timestamp` |
| Criação de identificador técnico | `review_sk` |
| Geração de calendário | Criação da tabela `calendario` com datas de referência para análises temporais |

## 7. Observações técnicas

- A camada RAW preserva os dados originais e mantém o histórico das cargas realizadas.
- As colunas técnicas da RAW permitem rastrear a origem e a execução de cada ingestão.
- A camada STAGING mantém os dados da carga mais recente, aplicando tipagem e padronização.
- Campos opcionais, como datas de entrega e campos de título e mensagem das avaliações, podem permanecer nulos.
- A camada DW contém oito modelos dimensionais e fatos materializados pelo dbt Core.
- As validações do dbt complementam as restrições físicas de integridade implementadas no SQL Server.
- A camada AUDIT registra o histórico das cargas RAW e o monitoramento das execuções do Apache Hop.
- Os tipos e restrições descritos representam a estrutura implementada no SQL Server.

## 8. Próximas etapas

- Desenvolver e documentar os indicadores e métricas analíticas.
- Implementar a camada de visualização com Power BI.
- Ampliar a documentação das regras de negócio e dos indicadores utilizados nas análises.