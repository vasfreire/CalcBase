#!/usr/bin/env bash
# CalcBase - Inicializador automático para Linux / macOS
set -e

cd "$(dirname "$0")"

echo "============================================================"
echo "  CalcBase - Calculadora de Reajuste por Índice"
echo "============================================================"
echo

# 1) Localiza um Python 3.10+ disponível
PYTHON=""
for candidate in python3 python; do
    if command -v "$candidate" >/dev/null 2>&1; then
        if "$candidate" -c "import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)" 2>/dev/null; then
            PYTHON="$candidate"
            break
        fi
    fi
done

if [ -z "$PYTHON" ]; then
    echo "[ERRO] Python 3.10 ou superior não foi encontrado."
    echo "       Instale a partir de https://www.python.org/downloads/"
    exit 1
fi

# 2) Cria a venv se não existir
if [ ! -f ".venv/bin/python" ]; then
    echo "[1/3] Criando ambiente virtual em .venv ..."
    "$PYTHON" -m venv .venv
else
    echo "[1/3] Ambiente virtual já existe."
fi

# 3) Instala dependências
echo "[2/3] Instalando dependências (pode demorar na primeira vez) ..."
.venv/bin/python -m pip install --upgrade pip --quiet
.venv/bin/python -m pip install -r requirements.txt --quiet

# 4) Abre o navegador automaticamente (best-effort, em background)
URL="http://127.0.0.1:5000/"
(
    sleep 2
    if command -v xdg-open >/dev/null 2>&1; then
        xdg-open "$URL" >/dev/null 2>&1 || true
    elif command -v open >/dev/null 2>&1; then
        open "$URL" >/dev/null 2>&1 || true
    fi
) &

echo "[3/3] Abrindo navegador em $URL ..."
echo
echo "============================================================"
echo "  Servidor rodando em $URL"
echo "  Pressione CTRL+C para encerrar."
echo "============================================================"
echo

# 5) Sobe o servidor — gunicorn se disponível (Linux/Mac), senão waitress
if .venv/bin/python -c "import gunicorn" >/dev/null 2>&1; then
    exec .venv/bin/gunicorn --bind 127.0.0.1:5000 wsgi:app
else
    exec .venv/bin/waitress-serve --listen=127.0.0.1:5000 wsgi:app
fi
