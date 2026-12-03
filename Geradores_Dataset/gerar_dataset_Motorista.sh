#!/bin/bash
source "$(dirname "$0")/_jwt_helper.sh"

CSV_OUT="$HOME/GestaoDeFrotasEntregas/Exportacoes_Dataset/dataset_motoristas.csv"
echo "=========================================================="
echo " GERADOR DE DATASET: MOTORISTAS (PORTA 3012 + JWT AUTH)"
echo "=========================================================="

TOKEN=$(obter_token_jwt)
if [ -n "$TOKEN" ]; then
  echo "✔ Autenticado via JWT com sucesso!"
else
  echo "⚠ API offline ou sem JWT ativo — gerando apenas CSV local."
fi

echo "nome,cnh,categoria_cnh,status,viagens,avaliacao" > "$CSV_OUT"

MOTORISTAS=(
  "Carlos Silva|12345678901|E|ATIVO|48|4.9"
  "Marcos Souza|23456789012|E|ATIVO|42|4.8"
  "Roberto Lima|34567890123|E|ATIVO|39|4.7"
  "Andre Santos|45678901234|D|ATIVO|35|4.9"
  "Fernando Costa|56789012345|E|FERIAS|31|4.6"
  "Juliano Mendes|67890123456|C|ATIVO|27|4.8"
  "Ricardo Almeida|78901234567|E|AFASTADO|19|4.5"
  "Thiago Oliveira|89012345678|D|ATIVO|33|4.9"
)

for item in "${MOTORISTAS[@]}"; do
  IFS="|" read -r nome cnh cat status viagens aval <<< "$item"
  echo "$nome,$cnh,$cat,$status,$viagens,$aval" >> "$CSV_OUT"

  if [ -n "$TOKEN" ]; then
    curl -s -o /dev/null -X POST "$API_BASE/motoristas" \
      -H "Content-Type: application/json" \
      -H "Authorization: Bearer $TOKEN" \
      -d "{\"nome\":\"$nome\",\"cnh\":\"$cnh\",\"categoriaCnh\":\"$cat\",\"status\":\"$status\",\"viagens\":$viagens,\"avaliacao\":$aval}"
  fi
done

echo "✔ Dataset gerado em: $CSV_OUT (${#MOTORISTAS[@]} registros)"
