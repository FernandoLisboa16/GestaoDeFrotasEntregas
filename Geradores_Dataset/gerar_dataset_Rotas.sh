#!/bin/bash
source "$(dirname "$0")/_jwt_helper.sh"

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$BASE_DIR/Exportacoes_Dataset"
CSV_OUT="$BASE_DIR/Exportacoes_Dataset/dataset_rotas.csv"
echo "=========================================================="
echo " GERADOR DE DATASET: ROTAS & ENTREGAS (PORTA 3012)"
echo "=========================================================="

TOKEN=$(obter_token_jwt)
if [ -n "$TOKEN" ]; then
  echo "Autenticado via JWT com sucesso!"
else
  echo "Gerando dataset local de rotas."
fi

echo "id_motorista,id_veiculo,origem,destino,data_inicio,data_fim,status" > "$CSV_OUT"

ROTAS=(
  "1|1|Maua - SP|Santos - SP|2026-12-10|2026-12-11|ENTREGUE"
  "2|2|Sao Paulo - SP|Campinas - SP|2026-12-10|2026-12-10|EM ROTA"
  "3|3|Guarulhos - SP|Curitiba - PR|2026-12-11|2026-12-12|PENDENTE"
  "4|4|Santo Andre - SP|Rio de Janeiro - RJ|2026-12-11|2026-12-12|EM ROTA"
  "5|5|Ribeirao Preto - SP|Belo Horizonte - MG|2026-12-12|2026-12-13|PENDENTE"
)

for item in "${ROTAS[@]}"; do
  IFS="|" read -r idMot idVei orig dest dIni dFim status <<< "$item"
  echo "$idMot,$idVei,$orig,$dest,$dIni,$dFim,$status" >> "$CSV_OUT"

  if [ -n "$TOKEN" ]; then
    curl -s -o /dev/null -X POST "$API_BASE/api/rotas" \
      -H "Content-Type: application/json" \
      -H "Authorization: Bearer $TOKEN" \
      -d "{\"idMotorista\":$idMot,\"idVeiculo\":$idVei,\"origem\":\"$orig\",\"destino\":\"$dest\",\"dataInicio\":\"$dIni\",\"dataFim\":\"$dFim\",\"status\":\"$status\"}"
  fi
done

echo "Dataset gerado em: $CSV_OUT (${#ROTAS[@]} registros)"

