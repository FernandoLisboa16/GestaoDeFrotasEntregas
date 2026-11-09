#!/bin/bash
# teste-api.sh
clear
echo "#####################################"
echo "===Testando Cadastro de Veículo...==="
echo "#####################################"
curl -X POST http://localhost:3012/api/veiculos \
     -H "Content-Type: application/json" \
     -d '{"marca": "Volkswagen", "placa": "1A2B3C5", "modelo": "Constellation", "status": "ATIVO"}' | jq .
echo -e "\n"

echo "###########################################################"
echo "===Testando Consulta de Veículos (Filtro Query Param)...==="
echo "###########################################################"
curl -X GET "http://localhost:3012/api/veiculos?status=ATIVO" | jq .
echo -e "\n"

echo "###################################"
echo "===Testes concluido com sucesso!==="
echo "###################################"
