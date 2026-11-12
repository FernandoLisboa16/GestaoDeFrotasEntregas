#!/bin/bash

export FROTAS_API_URL="http://localhost:3012/api"

# ==========================================
# FUNÇÕES DO CRUD
# ==========================================

buscar() {
    local rota=$1
    echo ">> GET ${FROTAS_API_URL}${rota}"
    curl -s -X GET "${FROTAS_API_URL}${rota}" | jq
    echo -e "\n"
}

cadastrar() {
    local rota=$1
    local payload=$2
    echo ">> POST ${FROTAS_API_URL}${rota}"
    curl -s -X POST "${FROTAS_API_URL}${rota}" \
         -H "Content-Type: application/json" \
         -d "$payload" | jq
    echo -e "\n"
}

substituir() {
    local rota=$1
    local payload=$2
    echo ">> PUT ${FROTAS_API_URL}${rota}"
    curl -s -X PUT "${FROTAS_API_URL}${rota}" \
         -H "Content-Type: application/json" \
         -d "$payload" | jq
    echo -e "\n"
}

remover() {
    local rota=$1
    echo ">> DELETE ${FROTAS_API_URL}${rota}"
    curl -s -X DELETE "${FROTAS_API_URL}${rota}" | jq
    echo -e "\n"
}

# ==========================================
# EXECUÇÃO DOS TESTES
# ==========================================
clear

echo "=== TESTES DE VEÍCULOS ==="
cadastrar "/veiculos" '{"marca": "Ford", "placa": "ABC1234", "modelo": "Transit", "status": "ATIVO"}'
cadastrar "/veiculos" '{"marca": "Fiat", "placa": "XYZ9876", "modelo": "Fiorino", "status": "MANUTENCAO"}'

buscar "/veiculos"
buscar "/veiculos?status=ATIVO"
buscar "/veiculos/1"

substituir "/veiculos/2" '{"status": "ATIVO"}'

remover "/veiculos/1"
buscar "/veiculos"

echo "=== TESTES DE MOTORISTAS ==="
cadastrar "/motorista" '{"nome": "Carlos Silva", "cnh": "12345678901", "classe": "D"}'
cadastrar "/motorista" '{"nome": "Ana Souza", "cnh": "98765432109", "classe": "B"}'

buscar "/motorista"
buscar "/motorista?classe=D"
buscar "/motorista/2"

substituir "/motorista/2" '{"classe": "C"}'

remover "/motorista/1"
buscar "/motorista"
