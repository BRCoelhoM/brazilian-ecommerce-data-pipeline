# Brazilian E-commerce Data Pipeline

Pipeline de Engenharia de Dados desenvolvido com o **Brazilian E-Commerce Public Dataset by Olist**, com o objetivo de construir um fluxo completo de ingestão, transformação, armazenamento e modelagem dimensional para análise de dados.

O projeto integra **Python, SQL Server, Apache Hop e dbt Core**, aplicando conceitos de ETL/ELT, arquitetura em camadas, orquestração, qualidade de dados e monitoramento.



## Sobre a Olist e o Dataset

A **Olist** é uma empresa brasileira que atua como integradora de marketplaces, permitindo que pequenos e médios lojistas comercializem seus produtos em diferentes plataformas de e-commerce por meio de uma única operação.

O **Brazilian E-Commerce Public Dataset by Olist**, disponibilizado no Kaggle, reúne dados reais e anonimizados de aproximadamente 100 mil pedidos realizados entre 2016 e 2018. O conjunto contempla diferentes etapas da operação de comércio eletrônico, incluindo pedidos, pagamentos, logística, produtos, vendedores, clientes, localização geográfica e avaliações dos consumidores.

Essas informações permitem explorar diferentes aspectos do negócio e desenvolver soluções de Engenharia de Dados voltadas à análise do comércio eletrônico.

**Fonte e download:** [Brazilian E-Commerce Public Dataset by Olist — Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).

Após o download, os arquivos CSV devem ser extraídos e armazenados no diretório `data/raw/` para execução do pipeline.

## Arquitetura

O fluxo de processamento foi organizado nas seguintes etapas:


![Diagrama da arquitetura do projeto](docs/imagens/architecture.png)


O monitoramento e a auditoria são implementados de forma transversal, com registros armazenados no schema `audit`.

## Tecnologias

| Tecnologia | Aplicação |
|---|---|
| Python | Leitura dos CSVs, ingestão na RAW e controle das cargas. |
| Microsoft SQL Server | Armazenamento das camadas e implementação das restrições de integridade. |
| Apache Hop | Pipelines ETL, transformação RAW → STAGING e orquestração do fluxo. |
| dbt Core | Transformações SQL, modelagem dimensional e testes de qualidade. |
| dbt-utils | Testes adicionais, incluindo unicidade de chaves compostas. |
| Git / GitHub | Versionamento e documentação do projeto. |
| Power BI | Visualização e dashboards — planejado. |

## Implementação

### Ingestão e transformação

- Ingestão dos arquivos CSV utilizando Python.
- Armazenamento histórico na camada RAW, com identificação de cada carga.
- Transformações ETL com Apache Hop, mantendo na STAGING apenas os dados da carga mais recente.
- Orquestração das etapas por meio do workflow `wf_ecommerce_full_load.hwf`.
- Integração da execução dos scripts Python e dbt ao workflow por meio de ações Shell.

### Modelagem dimensional

O Data Warehouse possui **8 modelos implementados**, organizados em quatro dimensões e quatro tabelas fato.

| Modelo | Registros |
|---|---:|
| `dim_calendario` | 12.784 |
| `dim_customers` | 99.441 |
| `dim_products` | 32.951 |
| `dim_sellers` | 3.095 |
| `fact_orders` | 99.441 |
| `fact_order_items` | 112.650 |
| `fact_payments` | 103.886 |
| `fact_reviews` | 99.224 |

A modelagem contempla chaves primárias simples e compostas, relacionamentos entre dimensões e fatos e uma dimensão calendário com datas de 2016 a 2050.

**Modelo Entidade-Relacionamento**

![Diagrama Entidade-Relacionamento do Data Warehouse](docs/imagens/modeling/ecommerce_der.png)

### Qualidade e integridade dos dados

Foram implementados **32 testes de dados no dbt**, contemplando:

- Unicidade de chaves simples e compostas.
- Validação de campos obrigatórios (`not_null`).
- Integridade referencial (`relationships`).
- Validação dos relacionamentos entre tabelas fato e dimensões.

O SQL Server também possui constraints físicas de Primary Key (PK) e Foreign Key (FK), complementando as validações realizadas pelo dbt.

### Monitoramento e auditoria

Foram implementadas duas estruturas de auditoria no SQL Server:

- `audit.log_carga_raw`: registra o histórico das cargas realizadas pelo Python, incluindo identificador, datas, status, quantidade de registros e mensagem.
- `audit.log_execucao`: registra as execuções dos workflows e pipelines do Apache Hop, permitindo acompanhar status e volumes processados.

Os registros de execução contemplam os status em andamento (Running), concluído com sucesso (Success) e com falha (Falha).

## Evoluções planejadas

### Business Intelligence (Power BI)

A etapa de Business Intelligence está planejada para apresentar os dados do Data Warehouse por meio de dashboards interativos no Power BI, permitindo analisar o desempenho comercial, financeiro, logístico e a satisfação dos clientes.

Entre as métricas e análises previstas estão:

- **Vendas:** faturamento, quantidade de pedidos, ticket médio e evolução mensal.
- **Pagamentos:** valores transacionados e distribuição por método de pagamento.
- **Produtos:** produtos mais vendidos e desempenho por categoria.
- **Clientes:** distribuição geográfica e comportamento de compra.
- **Logística:** prazo médio de entrega e percentual de entregas atrasadas.
- **Avaliações:** nota média e relação entre prazo de entrega e satisfação dos clientes.

A proposta é transformar os dados modelados no Data Warehouse em indicadores que facilitem a identificação de tendências e apoiem análises de negócio.


## Como executar

### Pré-requisitos

- Python 3.11 ou compatível com as dependências do projeto.
- Microsoft SQL Server.
- Apache Hop 2.20.0.
- Java compatível com o Apache Hop.
- dbt Core e adaptador para SQL Server.
- Driver ODBC compatível com o SQL Server.

### 1. Clonar o repositório

```bash
git clone https://github.com/BRCoelhoM/brazilian-ecommerce-data-pipeline.git
cd brazilian-ecommerce-data-pipelines
```

### 2. Configurar o ambiente Python

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
```

Configure as dependências, as variáveis de ambiente e a conexão com o SQL Server conforme os arquivos do projeto.

### 3. Disponibilizar os dados

Baixe o dataset da Olist e disponibilize os arquivos CSV no diretório `data/raw`.

### 4. Executar o pipeline

Abra o projeto no Apache Hop e configure a conexão com o SQL Server.

Antes da primeira execução do workflow principal, execute uma vez o pipeline de preparação do logging:

`Pipelines/setup/pl_create_estrutura_log.hpl`

Em seguida, execute o workflow:

`Workflows/wf_ecommerce_full_load.hwf`

O workflow coordena a ingestão RAW, as transformações para STAGING, a execução do `dbt build` e as etapas de gerenciamento das constraints do Data Warehouse.

Para executar o dbt individualmente, acesse `dbt/olist_analytics` e utilize:


### Execução individual do dbt

**1. Na raiz do projeto**, ative o ambiente virtual Python:

```powershell
.\.venv\Scripts\Activate.ps1
```

**2. Ainda na raiz do projeto**, adicione o diretório de executáveis do ambiente virtual ao `PATH` da sessão atual do PowerShell:

```powershell
$env:Path = "$((Resolve-Path .\.venv\Scripts).Path);$env:Path"
```

**3. Acesse o diretório do projeto dbt:**

```powershell
cd .\dbt\olist_analytics
```

**4. Execute os comandos conforme a necessidade:**

```powershell
dbt deps
dbt debug
dbt build
```

- `dbt deps`: instala as dependências declaradas no projeto.
- `dbt debug`: verifica a configuração e a conexão com o banco de dados.
- `dbt build`: executa os modelos e testes do projeto.

**Observação:** os passos 1 e 2 devem ser executados na raiz do repositório. Os comandos dbt devem ser executados dentro de `dbt/olist_analytics`. A configuração do `PATH` é válida apenas para a sessão atual do PowerShell.

A execução individual do `dbt build` requer que as restrições físicas de chave estrangeira (FKs) do DW estejam temporariamente removidas, pois o dbt precisa substituir as tabelas durante a execução. No fluxo completo, essa preparação é realizada pelo Apache Hop antes do `dbt build`, e as restrições são recriadas após a execução bem-sucedida.

**Observação:** os passos 1 e 2 devem ser executados na raiz do repositório. Os comandos dbt devem ser executados dentro de `dbt/olist_analytics`. A configuração do `PATH` é válida apenas para a sessão atual do PowerShell.

A execução depende da configuração correta do ambiente, das conexões e das estruturas necessárias no SQL Server.

## Explore a documentação e as evidências

Quer conhecer melhor as decisões técnicas e acompanhar os resultados na prática?

Consulte a documentação do projeto para explorar a arquitetura, o dicionário de dados e as decisões arquiteturais. Os documentos também incluem **diagramas, capturas de tela e evidências visuais dos testes de qualidade do dbt**, incluindo simulações controladas de falhas de unicidade e integridade referencial, além de registros de monitoramento das execuções.

## Documentação

| Documento | Conteúdo |
|---|---|
| [Arquitetura](docs/architecture.md) | Fluxo de dados, camadas, orquestração, monitoramento e evidências de execução. |
| [Dicionário de Dados](docs/data_dictionary.md) | Estrutura das tabelas, colunas, tipos e transformações. |
| [Decisões Arquiteturais](docs/decisions.md) | Tecnologias escolhidas e justificativas técnicas. |

## Status do projeto

- [x] Ingestão de dados com Python.
- [x] Histórico de cargas na camada RAW.
- [x] Transformações ETL com Apache Hop.
- [x] Orquestração do pipeline.
- [x] Monitoramento e auditoria das execuções.
- [x] Modelagem dimensional com dbt Core.
- [x] Testes de qualidade e integridade dos dados.
- [ ] Integração com Power BI.
- [ ] Desenvolvimento de dashboards e indicadores.

---

Projeto desenvolvido para fins de estudo e demonstração prática de conhecimentos em Engenharia de Dados.
