#!/bin/bash
# testar_consultaDeRotas.sh
clear

BASE_URL="http://localhost:3012/api"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "=== 0. Pré-requisito: Cadastrando Motorista e Veículo ==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
# [FLUXO] Cadastra motorista e veículo para vincular à rota
RESP_MOT=$(curl -s -X POST "$BASE_URL/motorista" \
     -H "Content-Type: application/json" \
     -d '{"nome": "Carlos Silva", "cnh": "12345678901", "classe": "D"}')
ID_MOTORISTA=$(echo "$RESP_MOT" | jq -r '.idMotorista')

RESP_VEI=$(curl -s -X POST "$BASE_URL/veiculos" \
     -H "Content-Type: application/json" \
     -d '{"marca": "Volvo", "placa": "ROT9A99", "modelo": "FH540", "status": "ATIVO"}')
ID_VEICULO=$(echo "$RESP_VEI" | jq -r '.idVeiculo')

echo "-> ID Motorista: $ID_MOTORISTA | ID Veículo: $ID_VEICULO"
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "=== 1. POST - Cadastrando Nova Rota de Entrega...      ==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
# [FLUXO] Envia payload JSON via POST para /api/rotas
RESP_ROTA=$(curl -s -X POST "$BASE_URL/rotas" \
     -H "Content-Type: application/json" \
     -d "{
           \"idMotorista\": $ID_MOTORISTA,
           \"idVeiculo\": $ID_VEICULO,
           \"origem\": \"Maua - SP\",
           \"destino\": \"Santos - SP\",
           \"dataInicio\": \"2026-12-10\",
           \"dataFim\": \"2026-12-11\",
           \"status\": \"PENDENTE\"
         }")

echo "$RESP_ROTA" | jq .
ID_ROTA=$(echo "$RESP_ROTA" | jq -r '.idRota')
echo "-> ID da Rota capturado: $ID_ROTA"
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "=== 2. GET - Listando Rotas (Filtro Status)...         ==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
# [TRANSF] Consulta filtrando por Query Param (?status=PENDENTE)
curl -s -G "$BASE_URL/rotas" \
     --data-urlencode "status=PENDENTE" | jq .
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "=== 3. GET/:id - Buscando Rota por ID...               ==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
curl -s -X GET "$BASE_URL/rotas/$ID_ROTA" | jq .
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "=== 4. PATCH - Atualizando Status para EM ROTA...      ==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
# [TRANSF] Atualização parcial via PATCH
curl -s -X PATCH "$BASE_URL/rotas/$ID_ROTA" \
     -H "Content-Type: application/json" \
     -d '{"status": "EM ROTA"}' | jq .
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "=== 5. PUT - Substituindo Rota (ENTREGUE)...           ==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
curl -s -X PUT "$BASE_URL/rotas/$ID_ROTA" \
     -H "Content-Type: application/json" \
     -d "{
           \"idMotorista\": $ID_MOTORISTA,
           \"idVeiculo\": $ID_VEICULO,
           \"origem\": \"Maua - SP\",
           \"destino\": \"Porto de Santos - SP\",
           \"dataInicio\": \"2026-12-10\",
           \"dataFim\": \"2026-12-11\",
           \"status\": \"ENTREGUE\"
         }" | jq .
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "=== 6. DELETE - Removendo Rota...                      ==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
curl -s -X DELETE "$BASE_URL/rotas/$ID_ROTA" | jq .
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "=== Testes de Rotas concluídos com sucesso!            ==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"

