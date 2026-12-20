import os
from pathlib import Path

from dotenv import load_dotenv
from sqlalchemy import create_engine, URL


# Localiza o .env na raiz do projeto
ROOT_DIR = Path(__file__).resolve().parents[2]

load_dotenv(ROOT_DIR / ".env")


def criar_conexao():

    servidor = os.getenv("DB_SERVER")
    banco = os.getenv("DB_NAME")
    driver = os.getenv("DB_DRIVER")

    trusted = os.getenv("DB_TRUSTED_CONNECTION", "yes")
    encrypt = os.getenv("DB_ENCRYPT", "yes")
    trust_certificate = os.getenv(
        "DB_TRUST_SERVER_CERTIFICATE", "yes"
    )

    if not all([servidor, banco, driver]):
        raise ValueError(
            "Verifique DB_SERVER, DB_NAME e DB_DRIVER no .env"
        )

    string_conexao = (
        f"DRIVER={{{driver}}};"
        f"SERVER={servidor};"
        f"DATABASE={banco};"
        f"Trusted_Connection={trusted};"
        f"Encrypt={encrypt};"
        f"TrustServerCertificate={trust_certificate};"
    )

    url = URL.create(
        "mssql+pyodbc",
        query={
            "odbc_connect": string_conexao
        }
    )

    engine = create_engine(
        url,
        fast_executemany=True,
        pool_pre_ping=True
    )

    return engine