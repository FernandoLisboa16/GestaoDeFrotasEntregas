#!/bin/bash
source "$(dirname "$0")/_jwt_helper.sh"

CSV_OUT="$HOME/GestaoDeFrotasEntregas/Exportacoes_Dataset/dataset_veiculos.csv"
echo "=========================================================="
echo " GERADOR DE DATASET: VEICULOS (PORTA 3012 + JWT AUTH)"
echo "=========================================================="

TOKEN=$(obter_token_jwt)
if [ -n "$TOKEN" ]; then
  echo "✔ Autenticado via JWT com sucesso!"
else
  echo "⚠ API offline ou sem JWT ativo — gerando apenas CSV local."
fi

echo "placa,modelo,categoria,status,km,capacidade_kg,custo_manutencao" > "$CSV_OUT"

VEICULOS=(
  "ABC-1234|Volvo FH 540|Carreta Pesada|ATIVO|142500|28000|18500"
  "DEF-5678|Scania R450|Carreta Pesada|ATIVO|98400|25000|12300"
  "GHI-9012|Mercedes Actros|Carreta Pesada|MANUTENCAO|210300|27000|34200"
  "JKL-3456|DAF XF 530|Carreta Pesada|INATIVO|76200|26000|8900"
  "MNO-7890|Iveco S-Way|Carreta Pesada|ATIVO|54100|24000|6400"
  "PQR-1122|VW Constellation|Caminhao Toco|INATIVO|188900|16000|19800"
  "STU-3344|Ford Cargo 2429|Caminhao Truck|MANUTENCAO|165000|14000|15400"
  "VWX-5566|Renault Master|Utilitario Van|ATIVO|89000|3500|5200"
  "YZA-7788|Fiat Ducato|Utilitario Van|INATIVO|112000|3200|7100"
  "BCD-9900|Mercedes Sprinter|Utilitario Van|ATIVO|41200|3800|3100"
)

for item in "${VEICULOS[@]}"; do
  IFS="|" read -r placa modelo cat status km cap custo <<< "$item"
  echo "$placa,$modelo,$cat,$status,$km,$cap,$custo" >> "$CSV_OUT"

  if [ -n "$TOKEN" ]; then
    curl -s -o /dev/null -X POST "$API_BASE/veiculos" \
      -H "Content-Type: application/json" \
      -H "Authorization: Bearer $TOKEN" \
      -d "{\"placa\":\"$placa\",\"modelo\":\"$modelo\",\"categoria\":\"$cat\",\"status\":\"$status\",\"km\":$km,\"capacidade\":$cap,\"custoManutencao\":$custo}"
  fi
done

echo "✔ Dataset gerado em: $CSV_OUT (${#VEICULOS[@]} registros)"
