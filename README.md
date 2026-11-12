# Gest-oDeFrotasEntregas
Software feito com foco principal no controle e gerenciamento de frotas de caminhões e entregas

Recomenda-se a aplicação desse código em ".bashsrc" e em seguida executar "source ~/.bashrc"
para automatizar:

export FROTAS_API_URL="http://localhost:3012/api"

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
    echo ">> PUT ${FROTAS_API_URL}${rota}"
    curl -s -X PUT "${FROTAS_API_URL}${rota}" \
    echo -e "\n"
}
