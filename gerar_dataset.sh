
#!/bin/bash

# ==========================================
# MINI-PIPELINE ANALITICA
# Projeto: Gestao de Frotas e Entregas
# ==========================================

API_URL="http://localhost:3012/api/veiculos"
ARQUIVO="dataset_analitico.csv"

echo "======================================"
echo " INICIANDO PIPELINE ANALITICA"
echo "======================================"

# [FLUXO] Extrai os dados da API
echo "[1/3] Extraindo dados dos veiculos..."

JSON=$(curl -fsS "$API_URL") || {
    echo "Erro ao acessar a API."
    exit 1
}

# Verifica se o retorno e uma lista JSON
echo "$JSON" | jq -e 'type == "array"' > /dev/null || {
    echo "Erro: resposta da API nao e uma lista JSON."
    exit 1
}

# [TRANSF] Converte JSON para CSV
echo "[2/3] Transformando JSON em CSV..."

echo "$JSON" | jq -r '
    (["ID_VEICULO", "MARCA", "PLACA", "MODELO", "STATUS"] | @csv),
    (.[] | [
        .idVeiculo,
        .marca,
        .placa,
        .modelo,
        .status
    ] | @csv)
' > "$ARQUIVO"

# [EXPORT] Finaliza a geracao do arquivo
echo "[3/3] Dataset gerado com sucesso!"

echo "======================================"
echo " Arquivo: $ARQUIVO"
echo " Registros: $(($(wc -l < "$ARQUIVO") - 1))"
echo "======================================"

