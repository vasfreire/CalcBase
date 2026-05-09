# 📊 CalcBase — Calculadora de Reajuste por Índice

Aplicação web simples em **Flask** que corrige valores monetários aplicando os índices econômicos oficiais brasileiros, consultados em tempo real na **API pública do Banco Central do Brasil (SGS/BCB)**.

| Índice | Descrição | Fonte |
| --- | --- | --- |
| **IPCA** | Índice Nacional de Preços ao Consumidor Amplo | IBGE |
| **IGP-M** | Índice Geral de Preços do Mercado | FGV |
| **INPC** | Índice Nacional de Preços ao Consumidor | IBGE |
| **SELIC** | Taxa Selic acumulada no mês | BCB |

O cálculo usa a **variação mensal real** divulgada pelos órgãos oficiais, capitalizada mês a mês — não é uma taxa anual estimada.

---

## ⚡ Instalação rápida (recomendada)

### Pré-requisito único
- [**Python 3.10+**](https://www.python.org/downloads/) instalado e acessível pelo terminal.
  Durante a instalação no Windows, marque a opção *"Add Python to PATH"*.

### Windows

1. Faça o download do projeto (`Code → Download ZIP`) ou clone:

   ```bash
   git clone https://github.com/<seu-usuario>/CalcBase.git
   ```

2. Dê **duplo clique em `run.bat`**.

   O script faz tudo sozinho: cria o ambiente virtual, instala as dependências, abre o navegador em `http://127.0.0.1:5000` e inicia o servidor.

### Linux / macOS

```bash
git clone https://github.com/<seu-usuario>/CalcBase.git
cd CalcBase
chmod +x run.sh
./run.sh
```

Para encerrar o servidor a qualquer momento, pressione **Ctrl + C** no terminal.

---

## 🛠️ Instalação manual (avançada)

Se preferir controlar cada etapa:

```bash
# 1. Criar ambiente virtual
python -m venv .venv

# 2. Ativar o ambiente
.venv\Scripts\activate         # Windows (PowerShell/CMD)
source .venv/bin/activate      # Linux/macOS

# 3. Instalar dependências
pip install -r requirements.txt

# 4a. Modo desenvolvimento (com auto-reload)
python app.py

# 4b. Modo produção (Linux/macOS)
gunicorn wsgi:app

# 4c. Modo produção (Windows)
waitress-serve --listen=127.0.0.1:5000 wsgi:app
```

---

## 🧱 Estrutura do projeto

```
CalcBase/
├── app.py                 # Aplicação Flask (rotas + lógica)
├── wsgi.py                # Ponto de entrada para servidores WSGI
├── templates/
│   └── calculadora.html   # Interface (Bootstrap 5)
├── requirements.txt       # Dependências Python
├── run.bat                # Inicializador automático Windows
├── run.sh                 # Inicializador automático Linux/macOS
├── .gitignore
├── LICENSE
└── README.md
```

---

## 🔍 Como funciona o cálculo

1. O usuário informa **data inicial**, **data final**, **índice** e **valor base**.
2. A aplicação consulta a API do SGS/BCB:
   `https://api.bcb.gov.br/dados/serie/bcdata.sgs.<código>/dados`
3. Recebe a lista de variações mensais (% a.m.) publicadas no período.
4. Acumula o fator de correção: `fator = ∏ (1 + variaçãoᵢ / 100)`
5. Retorna o valor corrigido: `valor_corrigido = valor_base × fator`

Códigos das séries SGS utilizadas: IPCA `433`, IGP-M `189`, INPC `188`, SELIC `4189`.

---

## 📜 Licença

Este projeto é distribuído sob a licença **MIT** — veja [LICENSE](LICENSE).
