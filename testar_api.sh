#!/bin/bash

[TRANSF] export FROTAS_API_URL="http://localhost:3012/api"

# ==========================================
# FUNÇÕES DO CRUD
# ==========================================

[FLUXO] buscar() {
[FLUXO]     local rota=$1
[FLUXO]     echo ">> GET ${FROTAS_API_URL}${rota}"
[FLUXO]     curl -s -X GET "${FROTAS_API_URL}${rota}" | jq
[FLUXO]     echo -e "\n"
[FLUXO] }

[FLUXO] cadastrar() {
[FLUXO]     local rota=$1
[FLUXO]     local payload=$2
[FLUXO]     echo ">> POST ${FROTAS_API_URL}${rota}"
[FLUXO]     curl -s -X POST "${FROTAS_API_URL}${rota}" \
[FLUXO]          -H "Content-Type: application/json" \
[FLUXO]          -d "$payload" | jq
[FLUXO]     echo -e "\n"
[FLUXO] }

[FLUXO] substituir() {
[FLUXO]     local rota=$1
[FLUXO]     local payload=$2
[FLUXO]     echo ">> PUT ${FROTAS_API_URL}${rota}"
[FLUXO]     curl -s -X PUT "${FROTAS_API_URL}${rota}" \
[FLUXO]          -H "Content-Type: application/json" \
[FLUXO]          -d "$payload" | jq
[FLUXO]     echo -e "\n"
[FLUXO] }

[FLUXO] remover() {
[FLUXO]     local rota=$1
[FLUXO]     echo ">> DELETE ${FROTAS_API_URL}${rota}"
[FLUXO]     curl -s -X DELETE "${FROTAS_API_URL}${rota}" | jq
[FLUXO]     echo -e "\n"
[FLUXO] }

# AVISO!: O código acima deve ser aplicado dentro do arquivo ".bashrc"
# e logo em seguida executar o arquivo com "source ~/.bashrc"

# ==========================================
# EXECUÇÃO DOS TESTES
# ==========================================
[FLUXO] clear
[FLUXO] echo "=========================="
[FLUXO] echo "=== TESTES DE VEÍCULOS ==="
[FLUXO] echo "=========================="
[FLUXO] echo -e "\n"
[FLUXO] echo "=============================="
[FLUXO] echo "== TESTE DE CADASTRO (POST) =="
[FLUXO] echo "=============================="
[FLUXO] echo -e "\n"
[FLUXO] cadastrar "/veiculos" '{"marca": "Ford", "placa": "ABC1234", "modelo": "Transit", "status": "ATIVO"}'
[FLUXO] cadastrar "/veiculos" '{"marca": "Fiat", "placa": "XYZ9876", "modelo": "Fiorino", "status": "MANUTENCAO"}'
[FLUXO] echo "========================================"
[FLUXO] echo "=== TESTE DE BUSCA DE VEICULOS (GET) ==="
[FLUXO] echo "========================================"
[FLUXO] echo -e "\n"
[FLUXO] buscar "/veiculos"
[FLUXO] buscar "/veiculos?status=ATIVO"
[FLUXO] buscar "/veiculos/1"
[FLUXO] echo "====================================================="
[FLUXO] echo "=== SUBSTITUIÇÂO DE INFORMAÇÔES DE VEICULOS (PUT) ==="
[FLUXO] echo "====================================================="
[FLUXO] echo -e "\n"
[FLUXO] substituir "/veiculos/2" '{"status": "ATIVO"}'
[FLUXO] echo "============================================="
[FLUXO] echo "=== TESTE DE REMOÇÃO DE VEICULOS (DELETE) ==="
[FLUXO] echo "============================================="
[FLUXO] echo -e "\n"
[FLUXO] remover "/veiculos/1"
[FLUXO] buscar "/veiculos"
[FLUXO] echo "============================"
[FLUXO] echo "=== TESTES DE MOTORISTAS ==="
[FLUXO] echo "============================"
[FLUXO] echo -e "\n"
[FLUXO] echo "=============================="
[FLUXO] echo "== TESTE DE CADASTRO (POST) =="
[FLUXO] echo "=============================="
[FLUXO] echo -e "\n"
[FLUXO] cadastrar "/motorista" '{"nome": "Carlos Silva", "cnh": "12345678901", "classe": "D"}'
[FLUXO] cadastrar "/motorista" '{"nome": "Ana Souza", "cnh": "98765432109", "classe": "B"}'
[FLUXO] echo "========================================"
[FLUXO] echo "=== TESTE DE BUSCA DE MOTORISTA (GET) ==="
[FLUXO] echo "========================================"
[FLUXO] echo -e "\n"
[FLUXO] buscar "/motorista"
[FLUXO] buscar "/motorista?classe=D"
[FLUXO] buscar "/motorista/2"
[FLUXO] echo "====================================================="
[FLUXO] echo "=== SUBSTITUIÇÂO DE INFORMAÇÔES DE MOTORISTA (PUT) ==="
[FLUXO] echo "====================================================="
[FLUXO] echo -e "\n"
[FLUXO] substituir "/motorista/2" '{"classe": "C"}'
[FLUXO] echo "============================================="
[FLUXO] echo "=== TESTE DE REMOÇÃO DE MOTORISTA (DELETE) ==="
[FLUXO] echo "============================================="
[FLUXO] echo -e "\n"
[FLUXO] remover "/motorista/1"
[FLUXO] buscar "/motorista"
[FLUXO] echo "===================================="
[FLUXO] echo "=== TESTE CONCLUÍDO COM SUCESSO! ==="
[FLUXO] echo "===================================="
