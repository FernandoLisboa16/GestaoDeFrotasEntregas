#!/bin/bash

# Define a URL base para não precisar repeti-la
URL_BASE="http://localhost:3012/api"

# Declaração da função
buscar() {
    local rota=$1 # O $1 captura o que você digitar logo após a palavra 'buscar'
    curl -s -X GET "${URL_BASE}${rota}" | jq . # O 'jq' formata o JSON bonitinho na tela (opcional)
}

# Utilização no script:
clear
echo "Buscando veículos ativos:"
buscar "/veiculos?status=ATIVO"
