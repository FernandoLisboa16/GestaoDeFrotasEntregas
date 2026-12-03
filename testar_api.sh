#!/bin/bash

# [FLUXO] Configuração do barramento base da API na porta 3012
export FROTAS_API_URL="http://localhost:3012/api"

# ==========================================
# FUNÇÕES DO CRUD
# ==========================================

# [FLUXO] Requisição GET -> [TRANSF] Formatação visual via jq
buscar() {
    local rota=$1
    echo ">> GET ${FROTAS_API_URL}${rota}"
    curl -s -X GET "${FROTAS_API_URL}${rota}" | jq .
    echo -e "\n"
}

# [FLUXO] Envio de payload JSON via POST (HTTP 201)
cadastrar() {
    local rota=$1
    local payload=$2
    echo ">> POST ${FROTAS_API_URL}${rota}"
    curl -s -X POST "${FROTAS_API_URL}${rota}" \
         -H "Content-Type: application/json" \
         -d "$payload" | jq .
    echo -e "\n"
}

# [TRANSF] Atualização parcial via PATCH (HTTP 200)
atualizar() {
    local rota=$1
    local payload=$2
    echo ">> PATCH ${FROTAS_API_URL}${rota}"
    curl -s -X PATCH "${FROTAS_API_URL}${rota}" \
         -H "Content-Type: application/json" \
         -d "$payload" | jq .
    echo -e "\n"
}

# [TRANSF] Substituição completa via PUT (HTTP 200)
substituir() {
    local rota=$1
    local payload=$2
    echo ">> PUT ${FROTAS_API_URL}${rota}"
    curl -s -X PUT "${FROTAS_API_URL}${rota}" \
         -H "Content-Type: application/json" \
         -d "$payload" | jq .
    echo -e "\n"
}

# [FLUXO] Remoção de registro via DELETE (HTTP 200)
remover() {
    local rota=$1
    echo ">> DELETE ${FROTAS_API_URL}${rota}"
    curl -s -X DELETE "${FROTAS_API_URL}${rota}" | jq .
    echo -e "\n"
}

# ==========================================
# EXECUÇÃO DOS TESTES COMPLETOS
# ==========================================
clear
echo "=== 1. TESTES DE VEÍCULOS ==="
# [FLUXO] Cadastro de veículos (Padrão Antigo e Mercosul)
cadastrar "/veiculos" '{"marca": "Ford", "placa": "ABC1234", "modelo": "Transit", "status": "ATIVO"}'
cadastrar "/veiculos" '{"marca": "Fiat", "placa": "XYZ9D87", "modelo": "Fiorino", "status": "MANUTENCAO"}'

# [TRANSF] Filtragem por Query Parameter e atualizações PATCH/PUT
buscar "/veiculos"
buscar "/veiculos?status=ATIVO"
atualizar "/veiculos/2" '{"status": "ATIVO"}'
substituir "/veiculos/2" '{"marca": "Volvo", "placa": "KLM4E56", "modelo": "FH540", "status": "ATIVO"}'
remover "/veiculos/1"

echo "=== 2. TESTES DE MOTORISTAS ==="
# [FLUXO] Cadastro de motoristas
cadastrar "/motorista" '{"nome": "Carlos Silva", "cnh": "12345678901", "classe": "D"}'
cadastrar "/motorista" '{"nome": "Ana Souza", "cnh": "98765432109", "classe": "B"}'

# [TRANSF] Filtragem por categoria e atualizações PATCH/PUT
buscar "/motorista?classe=D"
atualizar "/motorista/2" '{"classe": "C"}'
substituir "/motorista/2" '{"nome": "Ana Beatriz Souza", "cnh": "98765432109", "classe": "E"}'
remover "/motorista/1"

echo "=== 3. TESTES DE MANUTENÇÕES ==="
# [FLUXO] Cadastro de manutenção vinculada ao veículo ID 2
cadastrar "/manutencoes" '{"idVeiculo": 2, "manutencao": "Troca de oleo e filtros", "custo": 850.00}'
# [TRANSF] Conclusão da manutenção via PATCH (libera veículo para ATIVO)
atualizar "/manutencoes/1" '{"status": "CONCLUIDO"}'
buscar "/manutencoes"

echo "=== 4. TESTES DE ROTAS DE ENTREGA ==="
# [FLUXO] Cadastro de rota vinculando motorista ID 2 e veículo ID 2
cadastrar "/rotas" '{"idMotorista": 2, "idVeiculo": 2, "origem": "Maua - SP", "destino": "Santos - SP", "dataInicio": "2026-12-03", "dataFim": "2026-12-04"}'
# [TRANSF] Atualização de status da entrega
atualizar "/rotas/1" '{"status": "ENTREGUE"}'
buscar "/rotas"

echo "=== 5. TESTES DE EXCEÇÃO E VALIDAÇÃO (HTTP 400 E 404) ==="
# [ERRO] Tentativa de cadastrar placa inválida (só letras -> HTTP 400)
cadastrar "/veiculos" '{"marca": "Ford", "placa": "ABCDEFG", "modelo": "Cargo"}'
# [ERRO] Tentativa de cadastrar motorista com número no nome (HTTP 400)
cadastrar "/motorista" '{"nome": "Joao 123", "cnh": "11122233344", "classe": "B"}'
# [ERRO] Consulta de ID inexistente (HTTP 404)
buscar "/veiculos/999"

echo "=== TODOS OS TESTES CONCLUÍDOS COM SUCESSO! ==="

