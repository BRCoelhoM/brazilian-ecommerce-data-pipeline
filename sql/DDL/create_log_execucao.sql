
IF NOT EXISTS (
    SELECT name
    FROM sys.schemas
    WHERE name = 'audit'
)
    EXEC('CREATE SCHEMA audit');


-- 1. Criar tabela

IF OBJECT_ID('audit.log_execucao', 'U') IS NULL
    CREATE TABLE audit.log_execucao
    (
        id_log BIGINT IDENTITY(1,1) NOT NULL,

        id_execucao UNIQUEIDENTIFIER NOT NULL,

        nome_workflow VARCHAR(150) NOT NULL,

        nome_pipeline VARCHAR(150) NULL,

        data_inicio DATETIME2(7) NOT NULL,

        data_fim DATETIME2(7) NULL,

        status VARCHAR(20) NOT NULL,

        registros_lidos BIGINT NULL,

        registros_gravados BIGINT NULL,

        mensagem VARCHAR(MAX) NULL,

        workflow_log_channel_id UNIQUEIDENTIFIER NULL,

        CONSTRAINT PK_audit_log_execucao
            PRIMARY KEY CLUSTERED (id_log)
    );


-- 2. Constraint de status

IF NOT EXISTS (
    SELECT 1
    FROM sys.check_constraints
    WHERE name = 'CK_audit_log_execucao_status'
      AND parent_object_id = OBJECT_ID('audit.log_execucao')
)

    ALTER TABLE audit.log_execucao
    ADD CONSTRAINT CK_audit_log_execucao_status
    CHECK (status IN ('Running', 'Success', 'Falha'));


-- 3. Índice para o workflow

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'UX_log_execucao_workflow'
      AND object_id = OBJECT_ID('audit.log_execucao')
)

CREATE UNIQUE NONCLUSTERED INDEX UX_log_execucao_workflow
ON audit.log_execucao (id_execucao, data_fim)
WHERE nome_pipeline IS NULL
  AND id_execucao IS NOT NULL;


-- 4. Índice único para os pipelines

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'UX_log_execucao_workflow_pipeline'
      AND object_id = OBJECT_ID('audit.log_execucao')
)

CREATE UNIQUE NONCLUSTERED INDEX UX_log_execucao_workflow_pipeline
ON audit.log_execucao (
    workflow_log_channel_id,
    nome_pipeline
)
WHERE workflow_log_channel_id IS NOT NULL
  AND nome_pipeline IS NOT NULL;

