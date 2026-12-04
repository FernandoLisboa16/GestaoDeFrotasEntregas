#!/bin/bash
# testar_consultaDeManutencoes.sh
clear

BASE_URL="http://localhost:3012/api"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "=== 0. Pré-requisito: Cadastrando Veículo...           ==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
RESP_VEICULO=$(curl -s -X POST "$BASE_URL/veiculos" \
     -H "Content-Type: application/json" \
     -d '{"marca": "Volkswagen", "placa": "ABC1D23", "modelo": "Constellation", "status": "ATIVO"}')

echo "$RESP_VEICULO" | jq .
ID_VEICULO=$(echo "$RESP_VEICULO" | jq -r '.idVeiculo')
echo "-> ID do Veículo capturado: $ID_VEICULO"
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "=== 1. POST - Cadastrando Nova Manutenção...         ==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
RESP_MANUTENCAO=$(curl -s -X POST "$BASE_URL/manutencoes" \
     -H "Content-Type: application/json" \
     -d "{
           \"idVeiculo\": $ID_VEICULO,
           \"manutencao\": \"Troca de óleo e filtros\",
           \"custo\": 450.50,
           \"status\": \"EM ESPERA\"
         }")

echo "$RESP_MANUTENCAO" | jq .
ID_MANUTENCAO=$(echo "$RESP_MANUTENCAO" | jq -r '.idManutencao')
echo "-> ID da Manutenção capturado: $ID_MANUTENCAO"
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "=== 1.1. Verificando Status do Veículo (MANUTENÇÃO)...=="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
curl -s -X GET "$BASE_URL/veiculos/$ID_VEICULO" | jq .
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "=== 2. GET - Listando Manutenções (Filtro Status)... ==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
curl -s -G "$BASE_URL/manutencoes" \
     --data-urlencode "status=EM ESPERA" | jq .
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "=== 3. GET/:id - Buscando Manutenção por ID...       ==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
curl -s -X GET "$BASE_URL/manutencoes/$ID_MANUTENCAO" | jq .
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "=== 4. PATCH - Atualizando Status para EM PROCESSO...==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
curl -s -X PATCH "$BASE_URL/manutencoes/$ID_MANUTENCAO" \
     -H "Content-Type: application/json" \
     -d '{"status": "EM PROCESSO"}' | jq .
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "=== 5. PUT - Substituindo Manutenção (CONCLUIDO)...  ==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
curl -s -X PUT "$BASE_URL/manutencoes/$ID_MANUTENCAO" \
     -H "Content-Type: application/json" \
     -d "{
           \"idVeiculo\": $ID_VEICULO,
           \"manutencao\": \"Troca de óleo, filtros e pastilhas de freio\",
           \"custo\": 980.00,
           \"status\": \"CONCLUIDO\"
         }" | jq .
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "=== 5.1. Verificando Status do Veículo (ATIVO)...    ==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
curl -s -X GET "$BASE_URL/veiculos/$ID_VEICULO" | jq .
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "=== 6. DELETE - Removendo Manutenção...              ==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
curl -s -X DELETE "$BASE_URL/manutencoes/$ID_MANUTENCAO" | jq .
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "=== Testes de Manutenções concluídos com sucesso!    ==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
