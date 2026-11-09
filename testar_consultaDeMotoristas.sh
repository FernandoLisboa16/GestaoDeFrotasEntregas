#!/bin/bash
# teste-api.sh
clear
echo "#####################################"
echo "===Testando Cadastro de Motorista...==="
echo "#####################################"
curl -X POST http://localhost:3012/api/motorista \
     -H "Content-Type: application/json" \
     -d '{"nome":"Fulano da Silva","cnpj":"102938475613","classe":"A"}' | jq .
echo -e "\n"

echo "###########################################################"
echo "===Testando Consulta de Motoristas (Filtro Query Param)...==="
echo "###########################################################"
curl -X GET "http://localhost:3012/api/motorista?classe=A" | jq .
echo -e "\n"

echo "###################################"
echo "===Testes concluido com sucesso!==="
echo "###################################"
