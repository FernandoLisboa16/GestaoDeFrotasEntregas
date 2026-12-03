
#!/bin/bash

API_URL="http://localhost:3012/api/veiculos"

# Busca os veículos na API
JSON=$(curl -s "$API_URL")

if [ -z "$JSON" ]; then
    echo "Erro ao acessar a API."
    exit 1
fi

# Percorre os veículos
echo "$JSON" | while read -r linha; do
    echo "$linha"
done

# Gera uma representação visual das placas
echo "$JSON" | grep -o '"placa":"[^"]*"' | while read -r linha; do

    PLACA=$(echo "$linha" | cut -d '"' -f 4)

    echo ""
    echo "Veículo: $PLACA"
    echo "|||| ||| |||||| || |||| |||"
    echo "        $PLACA"
    echo "|||| ||| |||||| || |||| |||"

done

