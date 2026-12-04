#!/bin/bash
# teste-api.sh
clear
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "===Testando Cadastro de Veículo...==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
# [FLUXO] Envia JSON via POST para cadastrar veículo
curl -s -X POST http://localhost:3012/api/veiculos \
     -H "Content-Type: application/json" \
     -d '{"marca": "Volkswagen", "placa": "ABC1D23", "modelo": "Constellation", "status": "ATIVO"}' | jq .
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "===Testando Consulta de Veículos (Filtro Query Param)...==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
# [FLUXO] Consulta veículos filtrando pelo status ATIVO
curl -s -X GET "http://localhost:3012/api/veiculos?status=ATIVO" | jq .
echo -e "\n"

echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
echo "===Testes concluido com sucesso!==="
echo "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"

