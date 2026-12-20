
from datetime import datetime
from uuid import uuid4

from sqlalchemy import text

from config.database import criar_conexao


def iniciar_carga_raw():
    """Gera o identificador e registra o início da carga RAW."""

    id_carga = uuid4()
    data_carga = datetime.now()

    engine = criar_conexao()

    comando = text("""
        INSERT INTO audit.log_carga_raw (
            id_carga,
            data_inicio,
            status,
            registros_gravados,
            mensagem
        )
        VALUES (
            :id_carga,
            :data_inicio,
            'Running',
            0,
            'Carga RAW iniciada'
        )
    """)

    try:
        with engine.begin() as conexao:
            conexao.execute(
                comando,
                {
                    "id_carga": id_carga,
                    "data_inicio": data_carga
                }
            )
    finally:
        engine.dispose()

    return id_carga, data_carga


def finalizar_carga_raw(
    id_carga,
    status,
    registros_gravados,
    mensagem
):
    """Atualiza o resultado da execução da carga RAW."""

    if status not in ("Success", "Falha"):
        raise ValueError("Status de carga inválido.")

    engine = criar_conexao()

    comando = text("""
        UPDATE audit.log_carga_raw
        SET
            data_fim = :data_fim,
            status = :status,
            registros_gravados = :registros_gravados,
            mensagem = :mensagem
        WHERE id_carga = :id_carga
          AND status = 'Running'
          AND data_fim IS NULL
    """)

    try:
        with engine.begin() as conexao:
            resultado = conexao.execute(
                comando,
                {
                    "id_carga": id_carga,
                    "data_fim": datetime.now(),
                    "status": status,
                    "registros_gravados": registros_gravados,
                    "mensagem": mensagem
                }
            )

            if resultado.rowcount != 1:
                raise RuntimeError(
                    "Não foi possível atualizar o registro da carga RAW."
                )
    finally:
        engine.dispose()
