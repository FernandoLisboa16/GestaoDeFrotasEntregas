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

# AVISO!: O código acima deve ser aplicado dentro do arquivo ".bashrc"
# e logo em seguida executar o arquivo com "source ~/.bashrc"

# ==========================================
# EXECUÇÃO DOS TESTES
# ==========================================
 clear
 echo "=========================="
 echo "=== TESTES DE VEÍCULOS ==="
 echo "=========================="
 echo -e "\n"
 echo "=============================="
 echo "== TESTE DE CADASTRO (POST) =="
 echo "=============================="
 echo -e "\n"
 cadastrar "/veiculos" '{"marca": "Ford", "placa": "ABC1234", "modelo": "Transit", "status": "ATIVO"}'
 cadastrar "/veiculos" '{"marca": "Fiat", "placa": "XYZ9876", "modelo": "Fiorino", "status": "MANUTENCAO"}'
 echo "========================================"
 echo "=== TESTE DE BUSCA DE VEICULOS (GET) ==="
 echo "========================================"
 echo -e "\n"
 buscar "/veiculos"
 buscar "/veiculos?status=ATIVO"
 buscar "/veiculos/1"
 echo "====================================================="
 echo "=== SUBSTITUIÇÂO DE INFORMAÇÔES DE VEICULOS (PUT) ==="
 echo "====================================================="
 echo -e "\n"
 substituir "/veiculos/2" '{"status": "ATIVO"}'
 echo "============================================="
 echo "=== TESTE DE REMOÇÃO DE VEICULOS (DELETE) ==="
 echo "============================================="
 echo -e "\n"
 remover "/veiculos/1"
 buscar "/veiculos"
 echo "============================"
 echo "=== TESTES DE MOTORISTAS ==="
 echo "============================"
 echo -e "\n"
 echo "=============================="
 echo "== TESTE DE CADASTRO (POST) =="
 echo "=============================="
 echo -e "\n"
 cadastrar "/motorista" '{"nome": "Carlos Silva", "cnh": "12345678901", "classe": "D"}'
 cadastrar "/motorista" '{"nome": "Ana Souza", "cnh": "98765432109", "classe": "B"}'
 echo "========================================"
 echo "=== TESTE DE BUSCA DE MOTORISTA (GET) ==="
 echo "========================================"
 echo -e "\n"
 buscar "/motorista"
 buscar "/motorista?classe=D"
 buscar "/motorista/2"
 echo "====================================================="
 echo "=== SUBSTITUIÇÂO DE INFORMAÇÔES DE MOTORISTA (PUT) ==="
 echo "====================================================="
 echo -e "\n"
 substituir "/motorista/2" '{"classe": "C"}'
 echo "============================================="
 echo "=== TESTE DE REMOÇÃO DE MOTORISTA (DELETE) ==="
 echo "============================================="
 echo -e "\n"
 remover "/motorista/1"
 buscar "/motorista"
 echo "===================================="
 echo "=== TESTE CONCLUÍDO COM SUCESSO! ==="
 echo "===================================="
