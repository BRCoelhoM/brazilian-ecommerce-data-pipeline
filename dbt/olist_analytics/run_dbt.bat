
@echo off
setlocal

cd /d "%~dp0"

call "..\..\.venv\Scripts\activate.bat"

if errorlevel 1 (
    echo ERRO: Nao foi possivel ativar o ambiente virtual.
    exit /b 1
)

echo ======================================
echo INICIANDO ORQUESTRACAO DO DBT
echo ======================================

python run_dbt.py %1

if errorlevel 1 (
    echo ======================================
    echo ERRO: EXECUCAO DO DBT FALHOU
    echo ======================================
    exit /b 1
)

echo ======================================
echo EXECUCAO DO DBT CONCLUIDA COM SUCESSO
echo ======================================

exit /b 0
