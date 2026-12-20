IF OBJECT_ID('audit.log_carga_raw', 'U') IS NULL

    CREATE TABLE audit.log_carga_raw
    (
        id_carga UNIQUEIDENTIFIER NOT NULL,

        data_inicio DATETIME2(7) NOT NULL,

        data_fim DATETIME2(7) NULL,

        status VARCHAR(20) NOT NULL,

        registros_gravados BIGINT NOT NULL
            CONSTRAINT DF_log_carga_raw_registros_gravados DEFAULT 0,

        mensagem VARCHAR(MAX) NULL,

        CONSTRAINT PK_log_carga_raw
            PRIMARY KEY (id_carga),

        CONSTRAINT CK_log_carga_raw_status
            CHECK (status IN ('Running', 'Success', 'Falha'))
    );


