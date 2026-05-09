@echo off
setlocal EnableExtensions
chcp 65001 >nul

echo ============================================================
echo   CalcBase - Calculadora de Reajuste por Indice
echo ============================================================
echo.

cd /d "%~dp0"

REM --- 1) Verifica se o Python esta instalado ---
where python >nul 2>nul
if errorlevel 1 (
    echo [ERRO] Python nao foi encontrado no PATH.
    echo        Instale o Python 3.10 ou superior em:
    echo        https://www.python.org/downloads/
    echo        ^(marque "Add Python to PATH" durante a instalacao^)
    echo.
    pause
    exit /b 1
)

REM --- 2) Cria a venv se ela nao existir ou estiver corrompida ---
if not exist ".venv\Scripts\python.exe" (
    echo [1/3] Criando ambiente virtual em .venv ...
    python -m venv .venv
    if errorlevel 1 (
        echo [ERRO] Falha ao criar o ambiente virtual.
        pause
        exit /b 1
    )
) else (
    echo [1/3] Ambiente virtual ja existe.
)

REM --- 3) Instala/atualiza dependencias ---
echo [2/3] Instalando dependencias ^(pode demorar na primeira vez^) ...
".venv\Scripts\python.exe" -m pip install --upgrade pip --quiet
".venv\Scripts\python.exe" -m pip install -r requirements.txt --quiet
if errorlevel 1 (
    echo [ERRO] Falha ao instalar dependencias. Veja a mensagem acima.
    pause
    exit /b 1
)

REM --- 4) Abre o navegador (com pequeno atraso para o servidor subir) ---
echo [3/3] Abrindo navegador em http://127.0.0.1:5000/ ...
start "" /b cmd /c "timeout /t 2 /nobreak >nul && start http://127.0.0.1:5000/"

echo.
echo ============================================================
echo   Servidor rodando em http://127.0.0.1:5000/
echo   Pressione CTRL+C para encerrar.
echo ============================================================
echo.

REM --- 5) Sobe o servidor de producao (waitress) ---
".venv\Scripts\waitress-serve.exe" --listen=127.0.0.1:5000 wsgi:app

endlocal
