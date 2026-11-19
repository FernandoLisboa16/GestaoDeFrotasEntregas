#!/bin/bash

# Verifica se os atalhos ja foram instalados no ~/.bashrc para evitar duplicacao
if ! grep -q "FROTAS_API_URL" ~/.bashrc; then
    cat << 'EOF' >> ~/.bashrc

# ==========================================
# ATALHOS DA API - GESTAO DE FROTAS
# ==========================================
export FROTAS_API_URL="http://localhost:3012/api"

buscar() {
    local rota=$1
    echo ">> GET ${FROTAS_API_URL}${rota}"
    curl -s -X GET "${FROTAS_API_URL}${rota}" | jq .
    echo -e "\n"
}

cadastrar() {
    local rota=$1
    local payload=$2
    echo ">> POST ${FROTAS_API_URL}${rota}"
    curl -s -X POST "${FROTAS_API_URL}${rota}" \
         -H "Content-Type: application/json" \
         -d "$payload" | jq .
    echo -e "\n"
}

atualizar() {
    local rota=$1
    local payload=$2
    echo ">> PATCH ${FROTAS_API_URL}${rota}"
    curl -s -X PATCH "${FROTAS_API_URL}${rota}" \
         -H "Content-Type: application/json" \
         -d "$payload" | jq .
    echo -e "\n"
}

substituir() {
    local rota=$1
    local payload=$2
    echo ">> PUT ${FROTAS_API_URL}${rota}"
    curl -s -X PUT "${FROTAS_API_URL}${rota}" \
         -H "Content-Type: application/json" \
         -d "$payload" | jq .
    echo -e "\n"
}

remover() {
    local rota=$1
    echo ">> DELETE ${FROTAS_API_URL}${rota}"
    curl -s -X DELETE "${FROTAS_API_URL}${rota}" | jq .
    echo -e "\n"
}
EOF
    echo "Atalhos adicionados ao ~/.bashrc com sucesso!"
else
    echo "Os atalhos ja estavam configurados no ~/.bashrc."
fi

# Carrega as funcoes na sessao atual do terminal
source ~/.bashrc
echo "Palavras-chave ativadas: buscar, cadastrar, atualizar, substituir e remover!"

