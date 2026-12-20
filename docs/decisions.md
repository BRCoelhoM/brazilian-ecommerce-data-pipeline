# Decisões Técnicas — Brazilian E-commerce Data Pipeline

## 1. Objetivo

Este documento registra as principais decisões arquiteturais e técnicas adotadas durante o desenvolvimento do projeto.

O objetivo é manter a rastreabilidade das escolhas e documentar os motivos por trás da arquitetura implementada, facilitando sua manutenção e evolução.

## 2. Banco de dados

**Decisão:** Utilizar Microsoft SQL Server como banco de dados do projeto.

**Justificativa:**

- Possibilidade de trabalhar com diferentes camadas de dados.
- Suporte a consultas SQL e transformações.
- Integração com Python, Apache Hop, dbt e Power BI.
- Recursos de integridade e gerenciamento de dados.

## 3. Ingestão com Python

**Decisão:** Utilizar Python para realizar a leitura dos arquivos CSV e a carga inicial na camada RAW.

**Justificativa:**

- Flexibilidade na leitura e manipulação de arquivos.
- Facilidade de integração com SQL Server.
- Possibilidade de automatizar o processo de ingestão.
- Separação da ingestão em relação às transformações posteriores.

## 4. Transformação com Apache Hop

**Decisão:** Utilizar Apache Hop para executar o processamento da camada RAW até a STAGING e orquestrar as etapas do pipeline.

**Justificativa:**

- Desenvolvimento visual de pipelines ETL.
- Organização das transformações em fluxos reutilizáveis.
- Orquestração das cargas por meio de workflows.
- Separação entre ingestão e transformação.
- Recursos de logging para acompanhamento das execuções.

### 4.1. Criação dos schemas RAW e STAGING

**Decisão:** Atribuir ao Apache Hop a responsabilidade pela criação dos schemas `raw` e `staging`, quando ainda não existirem.

**Justificativa:**

- Centralização da preparação das estruturas operacionais.
- Redução da necessidade de configuração manual do banco de dados.
- Separação das responsabilidades entre as ferramentas utilizadas no projeto.

A criação é realizada por meio de verificações no catálogo do SQL Server antes da execução dos comandos `CREATE SCHEMA`.

## 5. Modelagem com dbt Core

**Decisão:** Utilizar dbt Core para desenvolver a camada analítica a partir dos dados disponibilizados na STAGING.

**Justificativa:**

- Transformações baseadas em SQL.
- Organização dos modelos por camadas.
- Testes de qualidade dos dados.
- Documentação dos modelos.
- Controle de dependências entre transformações.
- Facilidade de manutenção e evolução da modelagem analítica.

### 5.1. Implementação de constraints físicas no DW

**Decisão:** Implementar Primary Keys (PKs) e Foreign Keys (FKs) diretamente no SQL Server para as tabelas da camada DW, complementando os testes de qualidade executados pelo dbt Core.

**Justificativa:**

- Reforçar a integridade estrutural e referencial dos dados.
- Garantir a aplicação das restrições diretamente no banco de dados.
- Complementar as validações realizadas pelos testes do dbt.
- Preservar os relacionamentos definidos entre dimensões e tabelas fato.

Como os modelos do dbt são materializados como tabelas, a reconstrução dessas estruturas pode eliminar as constraints físicas existentes. Por esse motivo, o workflow remove as constraints antes da execução do `dbt build` e as recria após a conclusão bem-sucedida do processo.

Essa manutenção é realizada por meio dos scripts `drop_constraints_dw.sql` e `constraints_dw.sql`, respectivamente. A recriação das constraints depende do sucesso do `dbt build`, garantindo que sejam aplicadas após a reconstrução das tabelas analíticas.

### 5.2. Criação automática do schema DW

**Decisão:** Atribuir ao dbt Core a responsabilidade pela criação e materialização dos modelos analíticos no schema `dw`, sem necessidade de criação manual prévia.

**Justificativa:**

- Maior autonomia na construção do Data Warehouse.
- Redução de etapas manuais de configuração.
- Separação das responsabilidades entre Apache Hop e dbt.
- Possibilidade de reconstruir a camada analítica a partir dos dados disponibilizados na STAGING.

A configuração do projeto dbt define o schema de destino das materializações por meio do arquivo `dbt_project.yml` e da macro `generate_schema_name.sql`.

A decisão foi validada por meio de uma execução em que o schema `dw` estava ausente antes do workflow completo e as oito tabelas analíticas foram posteriormente reconstruídas com sucesso.

## 6. Organização das camadas

**Decisão:** Separar os dados nas camadas RAW, STAGING e DW.

**Justificativa:**

- **RAW:** preservar os dados provenientes da origem.
- **STAGING:** aplicar tipagem, padronização e preparação dos dados.
- **DW:** disponibilizar modelos organizados para análises e consumo.

Essa separação facilita a manutenção, a rastreabilidade e a evolução do pipeline.

## 7. Monitoramento e logging

**Decisão:** Implementar uma estrutura centralizada de monitoramento e rastreabilidade das execuções, utilizando Apache Hop, Python e SQL Server.

**Justificativa:**

- Acompanhar a execução dos workflows e pipelines individuais.
- Registrar datas de início e término.
- Identificar execuções concluídas com sucesso ou falha.
- Registrar volumes de dados lidos e gravados.
- Facilitar a identificação e investigação de falhas.
- Manter um histórico das operações realizadas.

### 7.1. Estrutura de logging

O projeto utiliza duas estruturas de auditoria no SQL Server para garantir o monitoramento e a rastreabilidade do processamento.

**Histórico de cargas RAW — `audit.log_carga_raw`**

Registra as execuções de ingestão realizadas pelo Python, armazenando o identificador da carga, as datas de início e término, o status, a quantidade de registros gravados e a mensagem da execução.

Cada execução de ingestão possui um identificador único (`id_carga`), utilizado também nos registros das tabelas RAW para permitir a identificação e a rastreabilidade dos dados carregados.

**Logging de execução — `audit.log_execucao`**

Centraliza os registros de execução dos workflows e pipelines Apache Hop.

Os registros permitem acompanhar tanto a execução geral do workflow quanto os processos individuais de transformação RAW → STAGING e a execução das etapas relacionadas ao dbt, incluindo status, datas, quantidade de registros lidos e gravados e mensagens de execução.

### 7.2. Preparação inicial do logging

**Decisão:** Executar o pipeline `pl_create_estrutura_log` separadamente antes da primeira execução do workflow completo.

**Justificativa:**

- Garantir que as estruturas de monitoramento do Apache Hop estejam disponíveis.
- Evitar falhas de logging decorrentes da ausência das tabelas necessárias.
- Separar a preparação inicial da infraestrutura da execução operacional do pipeline.

Após a preparação inicial, o workflow principal pode ser executado normalmente, desde que as estruturas de logging permaneçam disponíveis no banco de dados.

## 8. Orquestração do pipeline

**Decisão:** Utilizar o workflow `wf_ecommerce_full_load` como ponto central de orquestração do processamento completo.

**Justificativa:**

- Centralizar a execução das etapas do pipeline.
- Organizar a sequência de ingestão, transformação e modelagem.
- Integrar os processos Python, Apache Hop e dbt Core.
- Facilitar o acompanhamento das execuções.
- Reduzir a necessidade de execução manual de cada etapa operacional.

O fluxo contempla:

1. Criação dos schemas RAW e STAGING, quando necessário.
2. Ingestão dos dados com Python.
3. Transformação dos dados de RAW para STAGING com Apache Hop.
4. Remoção das constraints físicas existentes no DW.
5. Construção e validação do Data Warehouse por meio do dbt build.
6. Recriação das Primary Keys (PKs) e Foreign Keys (FKs) após a conclusão bem-sucedida do dbt.
7. Registro e acompanhamento das execuções por meio da estrutura de logging.

A preparação inicial das estruturas de logging por meio de `pl_create_estrutura_log` permanece como uma etapa separada, anterior à primeira execução do workflow principal.

## 9. Ferramenta de visualização

**Decisão:** Utilizar Power BI como ferramenta planejada para visualização dos dados.

**Justificativa:**

- Integração com SQL Server.
- Construção de dashboards interativos.
- Criação de indicadores e análises de negócio.

**Status:** ainda não implementado.

## 10. Versionamento

**Decisão:** Utilizar Git e GitHub para versionamento e publicação do projeto.

**Justificativa:**

- Histórico de alterações.
- Organização do código-fonte.
- Compartilhamento do projeto.
- Demonstração prática das competências técnicas.
- Rastreabilidade da evolução do desenvolvimento.

**Status:** implementado.

## 11. Evolução da arquitetura

As decisões poderão ser revisadas conforme o projeto evoluir, especialmente durante:

- Desenvolvimento de novas dimensões e fatos.
- Implementação de testes adicionais de qualidade.
- Evolução dos mecanismos de monitoramento.
- Automação da execução do pipeline.
- Construção dos dashboards.
- Melhorias de desempenho e manutenção.
- Avaliação de novas ferramentas de orquestração.

Novas tecnologias poderão ser incorporadas desde que agreguem valor à arquitetura e mantenham a separação de responsabilidades entre as etapas do processamento.