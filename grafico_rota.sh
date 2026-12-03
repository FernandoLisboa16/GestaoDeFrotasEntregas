
#!/bin/bash

ARQUIVO="dataset_analitico.csv"

if [ ! -f "$ARQUIVO" ]; then
    echo "Arquivo CSV nao encontrado!"
    exit 1
fi

ATIVO=0
INATIVO=0
MANUTENCAO=0

# Le o CSV
while IFS=, read -r id marca placa modelo status; do

    # Ignora o cabecalho
    [[ "$id" == *"ID_VEICULO"* ]] && continue

    # Remove aspas e caracteres de Windows
    status=${status//\"/}
    status=${status//$'\r'/}

    # Conta os veiculos
    case "$status" in
        ATIVO)
            ((ATIVO++))
            ;;
        INATIVO)
            ((INATIVO++))
            ;;
        MANUTENÇÃO|MANUTENCAO)
            ((MANUTENCAO++))
            ;;
    esac

done < "$ARQUIVO"

# Desenha as barras
desenhar_barra() {
    nome=$1
    quantidade=$2
    barra=""

    for ((i=0; i<quantidade; i++)); do
        barra="${barra}█"
    done

    printf "%-15s | %-30s %s\n" "$nome" "$barra" "$quantidade"
}

# Total
total=$((ATIVO + INATIVO + MANUTENCAO))

# Resultado
echo ""
echo "======================================"
echo "       GRAFICO DE VEICULOS"
echo "======================================"
echo ""

desenhar_barra "ATIVO" "$ATIVO"
desenhar_barra "INATIVO" "$INATIVO"
desenhar_barra "MANUTENCAO" "$MANUTENCAO"

echo ""
echo "======================================"
echo "TOTAL DE VEICULOS: $total"
echo "======================================"

