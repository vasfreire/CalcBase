from flask import Flask, render_template, request, redirect, url_for
from datetime import datetime
import requests

app = Flask(__name__)

# Mapeamento dos índices para as séries do SGS (Banco Central do Brasil).
# O IGP-M (série 189) é calculado pela FGV e republicado pelo BCB.
# IPCA e INPC são do IBGE; SELIC é do próprio BCB.
INDICES = {
    "IPCA":  {"codigo": 433,  "fonte": "IBGE",
              "descricao": "Índice Nacional de Preços ao Consumidor Amplo"},
    "IGP-M": {"codigo": 189,  "fonte": "FGV",
              "descricao": "Índice Geral de Preços do Mercado"},
    "INPC":  {"codigo": 188,  "fonte": "IBGE",
              "descricao": "Índice Nacional de Preços ao Consumidor"},
    "SELIC": {"codigo": 4189, "fonte": "BCB",
              "descricao": "Taxa Selic acumulada no mês"},
}

BACEN_SGS_URL = (
    "https://api.bcb.gov.br/dados/serie/bcdata.sgs.{codigo}/dados"
    "?formato=json&dataInicial={ini}&dataFinal={fim}"
)


def buscar_variacoes_mensais(codigo: int, dt_ini: datetime, dt_fim: datetime):
    """Consulta o SGS/BCB e devolve a lista de variações mensais (%) no período."""
    url = BACEN_SGS_URL.format(
        codigo=codigo,
        ini=dt_ini.strftime("%d/%m/%Y"),
        fim=dt_fim.strftime("%d/%m/%Y"),
    )
    resp = requests.get(url, timeout=15)
    resp.raise_for_status()
    return resp.json()


def acumular_fator(variacoes):
    """Multiplica (1 + v/100) para cada mês, retornando o fator acumulado."""
    fator = 1.0
    for item in variacoes:
        fator *= 1 + float(item["valor"]) / 100.0
    return fator


@app.route("/")
def index():
    return redirect(url_for("calculadora"))


@app.route("/calculadora", methods=["GET", "POST"])
def calculadora():
    resultado = None
    erro = None

    if request.method == "POST":
        try:
            data_inicial = request.form["data_inicial"]
            data_final = request.form["data_final"]
            indice = request.form["indice"]
            valor_base = float(request.form["valor_base"].replace(".", "").replace(",", ".") or 0)

            dt_ini = datetime.strptime(data_inicial, "%Y-%m-%d")
            dt_fim = datetime.strptime(data_final, "%Y-%m-%d")

            if dt_fim < dt_ini:
                raise ValueError("A data final deve ser maior ou igual à data inicial.")
            if indice not in INDICES:
                raise ValueError("Índice inválido.")

            info = INDICES[indice]
            variacoes = buscar_variacoes_mensais(info["codigo"], dt_ini, dt_fim)

            if not variacoes:
                raise ValueError(
                    "O Banco Central não retornou dados para o período informado. "
                    "Verifique se já há divulgação oficial dessas competências."
                )

            fator = acumular_fator(variacoes)
            valor_corrigido = valor_base * fator
            variacao_pct = (fator - 1) * 100

            dias = (dt_fim - dt_ini).days
            anos = dias / 365.0

            resultado = {
                "dias": dias,
                "anos": anos,
                "indice": indice,
                "fonte": info["fonte"],
                "descricao": info["descricao"],
                "meses": len(variacoes),
                "primeiro_mes": variacoes[0]["data"],
                "ultimo_mes": variacoes[-1]["data"],
                "variacao_pct": variacao_pct,
                "fator": fator,
                "valor_base": valor_base,
                "valor_corrigido": valor_corrigido,
            }
        except requests.RequestException as e:
            erro = f"Falha ao consultar o Banco Central: {e}"
        except (ValueError, KeyError) as e:
            erro = f"Dados inválidos: {e}"

    return render_template(
        "calculadora.html",
        indices=INDICES,
        resultado=resultado,
        erro=erro,
    )


if __name__ == "__main__":
    app.run(debug=True)
