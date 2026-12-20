# Arquitetura do Projeto

## Brazilian E-commerce Data Pipeline

### 1. Visão geral

O projeto consiste no desenvolvimento de um pipeline de engenharia e análise de dados utilizando o dataset público Brazilian E-Commerce da Olist.

A solução integra diferentes tecnologias para realizar a ingestão, transformação, modelagem dimensional, monitoramento e disponibilização dos dados para análises.

A arquitetura utiliza o Apache Hop como orquestrador central, integrando as etapas de processamento executadas por Python, Apache Hop e dbt Core.

### 2. Arquitetura

O fluxo de dados está organizado nas seguintes camadas:

- **Fonte:** arquivos CSV do dataset Olist.
- **RAW:** armazenamento dos dados originais no SQL Server, com ingestão realizada por Python e preservação do histórico de cargas.
- **STAGING:** dados tratados e estruturados pelo Apache Hop, considerando a última carga RAW concluída com sucesso.
- **DW:** modelos dimensionais desenvolvidos com dbt Core.
- **BI:** camada destinada à disponibilização dos dados por meio de dashboards no Power BI.

Além dessas camadas, o projeto possui uma estrutura de **AUDIT**, responsável pelo controle das cargas e pelo monitoramento e rastreabilidade das execuções do pipeline.

### 3. Tecnologias utilizadas

| Tecnologia | Responsabilidade                                                 |
| ---------- | ---------------------------------------------------------------- |
| Python     | Ingestão dos arquivos CSV e controle das cargas RAW              |
| SQL Server | Armazenamento das camadas de dados e estruturas de auditoria     |
| Apache Hop | Orquestração do pipeline e transformação de RAW para STAGING     |
| dbt Core   | Transformação, testes e modelagem dimensional de STAGING para DW |
| Power BI   | Visualização e análise dos dados                                 |
| Git/GitHub | Versionamento e documentação do projeto                          |

### 4. Fluxo de processamento

O processamento é coordenado pelo workflow principal `wf_ecommerce_full_load.hwf`, seguindo as etapas:

1. O Apache Hop aciona, por meio de uma ação Shell, o script Python responsável pela ingestão dos arquivos CSV na camada RAW.
2. O Python registra o resultado da ingestão em `audit.log_carga_raw`, utilizando um identificador único compartilhado entre os arquivos processados na mesma execução.
3. O Apache Hop executa os pipelines responsáveis por carregar na STAGING os registros pertencentes à última carga RAW concluída com sucesso.
4. O workflow aciona o dbt Core por meio de uma ação Shell, executando o processo `dbt build`.
5. O dbt realiza as transformações, materializa os modelos dimensionais na camada DW e executa os testes definidos no projeto.
6. As execuções dos workflows e pipelines Apache Hop são registradas na tabela `audit.log_execucao`, permitindo o monitoramento e a rastreabilidade das etapas de processamento a partir da RAW.
7. O Power BI utilizará os modelos dimensionais da camada DW para desenvolver dashboards e disponibilizar indicadores e análises de negócio.

### 5. Organização das camadas

#### 5.1 RAW

Armazena os dados originais do dataset Olist, preservando o histórico das cargas realizadas.

A ingestão é executada por scripts Python. Além das colunas originais, as tabelas possuem campos de rastreabilidade:

- `id_carga`: identificador único da execução de ingestão.
- `data_carga`: data e hora da ingestão.
- `arquivo_origem`: nome do arquivo CSV de origem.

Cada execução compartilha o mesmo identificador de carga entre os arquivos processados.

#### 5.2 STAGING

Camada intermediária responsável pelo tratamento e padronização dos dados.

As transformações são realizadas por pipelines Apache Hop, organizados por conjunto de dados. A alimentação considera exclusivamente os registros pertencentes à última carga RAW concluída com sucesso.

As transformações realizadas nessa camada contemplam ajustes na estrutura e na representação dos dados:

- Definição e conversão dos tipos de dados conforme a estrutura da STAGING.
- Conversão e padronização dos campos de data.
- Remoção de espaços em branco nas extremidades e padronização da capitalização de campos textuais selecionados, utilizando a transformação `String Operations` do Apache Hop.
- Substituição do caractere `_` por espaços em valores textuais selecionados, utilizando a transformação `Replace in string` do Apache Hop.
- Geração da tabela `calendario`, utilizada como referência temporal para a modelagem dimensional na DW.

#### 5.3 DW

Camada analítica responsável pela modelagem dimensional, contemplando dimensões e tabelas fato para suportar análises de negócio.

Os modelos são desenvolvidos com dbt Core, utilizando o processo `dbt build` para executar as transformações, materializar os modelos e realizar os testes definidos no projeto.

Durante o processo de modelagem no dbt, foi criada a coluna `date_key` na dimensão calendário, uma chave numérica no formato `AAAAMMDD`, derivada da coluna de data e utilizada como referência para os relacionamentos temporais entre as tabelas fato e a dimensão.

Os testes do dbt são utilizados para validar a qualidade e a consistência dos modelos, contemplando verificações de unicidade, valores nulos, integridade referencial e regras específicas definidas para os dados. Também são utilizadas validações de chaves primárias simples e compostas, além de testes de relacionamento (`relationships`) correspondentes às chaves estrangeiras definidas no Data Warehouse.

Além dos testes de qualidade executados pelo dbt, o Data Warehouse possui constraints físicas de Primary Key (PK) e Foreign Key (FK), implementadas diretamente no SQL Server. Essas restrições representam uma camada adicional de garantia da integridade dos dados, reforçando as validações realizadas durante o processo de transformação e protegendo a estrutura dos relacionamentos entre as tabelas.

Para validar o comportamento dos testes de integridade referencial do dbt, as constraints físicas de PK e FK foram temporariamente removidas, permitindo a simulação controlada de inconsistências nos dados e a verificação da identificação dessas violações pelos testes `dbt test`. Após os testes, as restrições foram restabelecidas.

**Modelo Entidade-Relacionamento (DER)**

A figura a seguir apresenta a estrutura física do Data Warehouse, contemplando as dimensões, tabelas fato, chaves primárias (PKs) e chaves estrangeiras (FKs), bem como os relacionamentos definidos entre as tabelas.

![Diagrama Entidade-Relacionamento do DW](imagens/modeling/ecommerce_der.png)


**Evidências dos testes de integridade**

A seguir, são apresentados registros das execuções dos testes de qualidade do dbt, demonstrando a execução bem-sucedida do processo de materialização dos modelos (`dbt build`) e a identificação de inconsistências simuladas nos testes de unicidade (`unique`) e integridade referencial (`relationships`).

![Execução bem-sucedida do dbt build](imagens/tests/dbt_build_success.png)

Teste de integridade referencial (relationships).

![Falha controlada no teste de integridade referencial (relationships)](imagens/tests/dbt_test_relationships_fail.png)

Teste de unicidade (unique)

![Falha controlada no teste de unicidade (unique)](imagens/tests/dbt_test_unique_fail.png)


#### 5.4 BI

Camada de consumo analítico destinada à disponibilização dos dados por meio de dashboards desenvolvidos no Power BI, utilizando os modelos da camada DW.

### 6. Orquestração e monitoramento

O Apache Hop centraliza a orquestração do pipeline por meio do workflow `wf_ecommerce_full_load.hwf`, coordenando a execução das etapas de processamento e a integração com as ferramentas externas por meio de ações Shell.

O monitoramento contempla dois mecanismos complementares:

**Histórico de cargas RAW — `audit.log_carga_raw`**

Registra as execuções de ingestão realizadas pelo Python, incluindo identificador da carga, datas de início e término, status, quantidade de registros gravados e mensagem da execução.

**Logging de execução — `audit.log_execucao`**

Registra as execuções dos workflows e pipelines Apache Hop, incluindo identificação da execução, nomes dos processos, datas, status, quantidade de registros lidos e gravados e mensagens de execução.

A estrutura de logging do Apache Hop é preparada inicialmente pelo pipeline `Pipelines/setup/pl_create_estrutura_log.hpl`. Após essa preparação, o workflow principal pode ser executado normalmente, desde que as estruturas de logging permaneçam disponíveis no banco de dados.

**Evidências do monitoramento e auditoria**

A seguir, são apresentados registros das tabelas de auditoria do projeto, demonstrando o acompanhamento das cargas de dados na camada RAW e o monitoramento das execuções dos workflows e pipelines orquestrados pelo Apache Hop, contemplando diferentes estados de execução.

**Histórico de cargas RAW — Python**

A imagem apresenta o registro de uma carga RAW concluída com sucesso, incluindo o identificador da carga, período de execução, quantidade de registros gravados e mensagem de conclusão.

![Carga RAW concluída com sucesso](imagens/monitoring/log_carga_raw_success.png)

A imagem apresenta o registro de uma carga RAW que apresentou falha durante a execução, permitindo acompanhar seu status e a mensagem associada à ocorrência.

![Carga RAW com falha](imagens/monitoring/log_carga_raw_falha.png)

**Logging de execução — Apache Hop**

A imagem demonstra o registro de uma execução em andamento (`Running`), permitindo acompanhar o início e o estado do processamento.

![Execução com status Running](imagens/monitoring/log_execucao_running.png)

A imagem apresenta o registro de uma execução concluída com sucesso (`Success`), demonstrando a finalização do processo e as informações registradas pelo mecanismo de logging.

![Execução concluída com sucesso](imagens/monitoring/log_execucao_success.png)

A imagem apresenta o registro de uma execução com falha (`Falha`), demonstrando a identificação de ocorrências durante o processamento e seu registro na tabela de auditoria.

![Execução com falha](imagens/monitoring/log_execucao_falha.png)

**Gerenciamento das constraints do Data Warehouse**

Durante a etapa de processamento do Data Warehouse, o workflow também controla a manutenção das constraints físicas.

Antes da execução do `dbt build`, as constraints existentes são removidas por meio do script `drop_constraints_dw.sql`, pois a materialização dos modelos como tabelas pode substituir as estruturas anteriores e eliminar suas restrições.

Após a conclusão bem-sucedida do `dbt build`, o workflow executa o script `constraints_dw.sql`, responsável por recriar as Primary Keys (PKs) e Foreign Keys (FKs) definidas para as tabelas do DW.

Caso a execução do dbt apresente falha, a etapa de recriação das constraints não é executada, evitando que sejam aplicadas sobre tabelas cujo processo de materialização não foi concluído com sucesso".

### 7. Status do projeto

- [x] Ingestão de dados com Python.
- [x] Histórico e rastreabilidade das cargas RAW.
- [x] Criação das estruturas RAW e STAGING.
- [x] Transformações com Apache Hop.
- [x] Orquestração do fluxo com Apache Hop.
- [x] Desenvolvimento das dimensões e fatos com dbt Core.
- [x] Testes de validação dos modelos dbt.
- [x] Monitoramento e rastreabilidade das execuções.
- [ ] Versionamento do projeto com Git/GitHub.
- [ ] Construção dos dashboards Power BI.


