#!/bin/bash
# teste-api.sh
clear
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "===Testando Cadastro de Motorista...==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
# [FLUXO] Envia JSON via POST para cadastrar motorista
curl -s -X POST http://localhost:3012/api/motorista \
     -H "Content-Type: application/json" \
     -d '{"nome":"Fulano da Silva","cnh":"10293847563","classe":"A"}' | jq .
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "===Testando Consulta de Motoristas (Filtro Query Param)...==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
# [FLUXO] Consulta motoristas filtrando pela classe A
curl -s -X GET "http://localhost:3012/api/motorista?classe=A" | jq .
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "===Testes concluido com sucesso!==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"

