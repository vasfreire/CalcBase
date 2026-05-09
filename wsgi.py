"""Ponto de entrada para servidores WSGI de produção (gunicorn, waitress, etc.).

Execução em produção:
    Linux/macOS:  gunicorn wsgi:app
    Windows:      waitress-serve --listen=0.0.0.0:8000 wsgi:app
"""
from app import app

if __name__ == "__main__":
    app.run()
