
from datetime import datetime

from sqlalchemy import text

from config.database import criar_conexao


def iniciar_execucao(id_execucao):
    """Registra o início da execução do dbt."""

    engine = criar_conexao()

    comando = text("""
        INSERT INTO audit.log_execucao (
            id_execucao,
            nome_workflow,
            nome_pipeline,
            data_inicio,
            status,
            mensagem
        )
        VALUES (
            :id_execucao,
            'wf_ecommerce_full_load',
            'dbt_build',
            :data_inicio,
            'Running',
            'Execução do dbt iniciada'
        )
    """)

    with engine.begin() as conexao:
        conexao.execute(
            comando,
            {
                "id_execucao": id_execucao,
                "data_inicio": datetime.now()
            }
        )

    engine.dispose()


def finalizar_execucao(id_execucao, status, mensagem):
    """Atualiza o registro após a execução do dbt."""

    if status not in ("Success", "Falha"):
        raise ValueError("Status de execução inválido.")

    engine = criar_conexao()

    comando = text("""
        UPDATE audit.log_execucao
        SET
            data_fim = :data_fim,
            status = :status,
            mensagem = :mensagem
        WHERE id_execucao = :id_execucao
          AND nome_pipeline = 'dbt_build'
          AND status = 'Running'
          AND data_fim IS NULL
    """)

    with engine.begin() as conexao:
        resultado = conexao.execute(
            comando,
            {
                "id_execucao": id_execucao,
                "data_fim": datetime.now(),
                "status": status,
                "mensagem": mensagem
            }
        )

        if resultado.rowcount != 1:
            raise RuntimeError(
                "Não foi possível atualizar o registro da execução do dbt."
            )

    engine.dispose()
