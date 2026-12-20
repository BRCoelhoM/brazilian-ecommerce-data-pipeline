
import os
from pathlib import Path
import pandas as pd
from config.database import criar_conexao


# Diretório principal do projeto
ROOT_DIR = Path(__file__).resolve().parents[2]

# Diretório dos arquivos CSV
DATA_DIR_CONFIG = os.getenv("DATA_DIR", "data/raw")

DATA_DIR = Path(DATA_DIR_CONFIG)

# Se o caminho for relativo, considera a raiz do projeto
if not DATA_DIR.is_absolute():
    DATA_DIR = ROOT_DIR / DATA_DIR

DATA_DIR = DATA_DIR.resolve()


# Tabelas permitidas para carga na camada RAW
TABELAS_RAW = {
    "customers",
    "geolocation",
    "order_items",
    "order_payments",
    "order_reviews",
    "orders",
    "products",
    "sellers",
    "product_category_translation",
}


def carregar_csv(
    nome_arquivo: str,
    nome_tabela: str,
    id_carga,
    data_carga
) -> int:
    """
    Insere os registros de um CSV na camada RAW,
    mantendo o histórico de todas as cargas.
    """

    # Valida o nome da tabela
    if nome_tabela not in TABELAS_RAW:
        raise ValueError(
            f"Tabela não permitida para carga RAW: {nome_tabela}"
        )

    # Localiza e valida o arquivo
    caminho_arquivo = DATA_DIR / nome_arquivo

    if not caminho_arquivo.is_file():
        raise FileNotFoundError(
            f"Arquivo não encontrado: {caminho_arquivo}"
        )

    # Lê os dados preservando os valores como texto
    df = pd.read_csv(caminho_arquivo, dtype=str)

    # Acrescenta os metadados da carga
    df["id_carga"] = str(id_carga)
    df["data_carga"] = data_carga
    df["arquivo_origem"] = nome_arquivo

    print(f"Iniciando carga: {nome_arquivo}")
    print(f"Total de registros: {len(df)}")

    engine = criar_conexao()

    try:
        # Insere os dados dentro de uma transação
        with engine.begin() as conexao:

            df.to_sql(
                name=nome_tabela,
                con=conexao,
                schema="raw",
                if_exists="append",
                index=False,
                chunksize=1000,
            )

        print(
            f"Dados carregados com sucesso na tabela "
            f"raw.{nome_tabela}."
        )
        print(f"Total de registros carregados: {len(df)}")

        return len(df)

    except Exception as erro:
        print(f"Erro ao carregar dados em raw.{nome_tabela}: {erro}")
        raise

    finally:
        engine.dispose()
