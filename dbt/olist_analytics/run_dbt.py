
import subprocess
import sys
from pathlib import Path

# Diretórios do projeto
PROJECT_DIR = Path(__file__).resolve().parent
ROOT_DIR = PROJECT_DIR.parents[1]
PYTHON_DIR = ROOT_DIR / "python"

# Permite importar os módulos do projeto
sys.path.insert(0, str(PYTHON_DIR))

from monitoring.execution_logger import (
    iniciar_execucao,
    finalizar_execucao
)

# Executável do dbt no ambiente virtual
DBT_EXE = ROOT_DIR / ".venv" / "Scripts" / "dbt.exe"

# GUID recebido do Apache Hop
id_execucao = sys.argv[1] if len(sys.argv) > 1 else None


def executar_dbt():

    if not id_execucao:
        print("ERRO: ID da execução não informado.")
        return 1

    # Registra o início antes de executar o dbt
    try:
        iniciar_execucao(id_execucao)
    except Exception as erro:
        print(f"ERRO AO REGISTRAR INICIO: {erro}", file=sys.stderr)
        return 1

    try:
        print("=" * 50)
        print("INICIANDO BUILD DO DATA WAREHOUSE")
        print("=" * 50)

        resultado = subprocess.run(
            [ str(DBT_EXE), "build" ],
            cwd=PROJECT_DIR,
            capture_output=True,
            text=True
        )

        print(resultado.stdout)

        if resultado.stderr:
            print(resultado.stderr, file=sys.stderr)

        if resultado.returncode == 0:
            status = "Success"
            mensagem = "dbt build executado com sucesso."
        else:
            status = "Falha"
            mensagem = (
                resultado.stderr or resultado.stdout or
                "dbt build retornou código de erro."
            )[-4000:]

        finalizar_execucao(id_execucao, status, mensagem)

        if resultado.returncode == 0:
            print("BUILD CONCLUIDO COM SUCESSO")
        else:
            print("ERRO: dbt build falhou.")

        return resultado.returncode

    except Exception as erro:
        print(f"ERRO NA EXECUCAO: {erro}", file=sys.stderr)

        try:
            finalizar_execucao(
                id_execucao,
                "Falha",
                str(erro)[:4000]
            )
        except Exception as erro_log:
            print(
                f"ERRO AO REGISTRAR FALHA: {erro_log}",
                file=sys.stderr
            )

        return 1


if __name__ == "__main__":
    sys.exit(executar_dbt())
