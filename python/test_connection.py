
from sqlalchemy import text

from config.database import criar_conexao


def testar_conexao() -> None:
    """Verifica a conexão com o SQL Server."""

    engine = criar_conexao()

    try:
        with engine.connect() as conexao:
            resultado = conexao.execute(
                text("""
                    SELECT
                        @@SERVERNAME AS servidor,
                        DB_NAME() AS banco,
                        @@VERSION AS versao_sql_server
                """)
            )

            dados = resultado.fetchone()

        print("Conexão estabelecida com sucesso!")
        print(f"Servidor: {dados.servidor}")
        print(f"Banco de dados: {dados.banco}")
        print(f"Versão do SQL Server: {dados.versao_sql_server}")

    except Exception as erro:
        print(f"Falha na conexão com o SQL Server: {erro}")
        raise

    finally:
        engine.dispose()


if __name__ == "__main__":
    testar_conexao()
